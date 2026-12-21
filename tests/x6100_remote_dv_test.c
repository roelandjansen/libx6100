/*
 * x6100_remote_dv_test.c - x6100_remote's D-STAR mode against fakerig, on the host
 *
 * Built and run by tests/remote_dv_test.sh: x6100_remote.c and the libx6100_app core
 * with gcc, the X6100 audio (ALSA ioctls on the radio) stubbed here. fakerig (wfba2,
 * tools/fakerig) plays the rig; its console is fed from the fifo given as argv[3].
 *
 *   x6100_remote_dv_test <rig dir> <dv|nodv> <fakerig console fifo>
 *
 * dv:   an IC-9700: has_dv 1; DV set on the rig shows as X6100_MODE_DV; the head's DV
 *       goes to the rig as its DV mode (fakerig status: mode 17)
 * nodv: an IC-785x: has_dv 0
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#include "x6100_pcm.h"
#include "../tools/x6100_remote.h"
#include "core/dv.h"

static int G_FAIL;

#define CHECK(c) do { if (!(c)) { fprintf(stderr, "%s:%d: CHECK failed: %s\n", __FILE__, __LINE__, #c); G_FAIL++; } } while (0)

//
// The X6100 audio, stubbed: playback swallowed at its pace
//

int x6100_mixer_tx_setup(int card)
{
	(void) card;
	return 0;
}

int x6100_pcm_open(x6100_pcm_t *pcm, int card, int device, bool capture, unsigned rate, unsigned channels,
	unsigned period, unsigned periods)
{
	(void) card;
	(void) device;
	memset(pcm, 0, sizeof(*pcm));
	pcm->fd = -1;
	pcm->capture = capture;
	pcm->rate = rate;
	pcm->channels = channels;
	pcm->period = period;
	pcm->periods = periods;
	return 0;
}

ssize_t x6100_pcm_write(x6100_pcm_t *pcm, const int16_t *buf, unsigned frames)
{
	(void) buf;
	usleep((useconds_t) (1000000ull * frames / (pcm->rate != 0 ? pcm->rate : 48000)));
	return frames;
}

void x6100_pcm_close(x6100_pcm_t *pcm)
{
	(void) pcm;
}

//
// Helpers
//

static long now_ms(void)
{
	struct timespec ts;

	clock_gettime(CLOCK_MONOTONIC, &ts);
	return ts.tv_sec * 1000L + ts.tv_nsec / 1000000L;
}

// A line to fakerig's console
static void say(const char *fifo, const char *line)
{
	FILE *fp = fopen(fifo, "w");

	if (fp == NULL) {
		fprintf(stderr, "cannot open %s\n", fifo);
		G_FAIL++;
		return;
	}
	fprintf(fp, "%s\n", line);
	fclose(fp);
}

// Poll for ms, the UI's push every pass as x6100_trx does; true as soon as done() says so
static bool run(x6100_remote_t *r, const x6100_remote_rx_t *rx, long ms, x6100_remote_status_t *st,
	bool (*done)(const x6100_remote_status_t *))
{
	const long until = now_ms() + ms;

	while (now_ms() < until) {
		x6100_remote_apply(r, rx);
		memset(st, 0, sizeof(*st));
		x6100_remote_poll(r, st);
		if (done != NULL && done(st))
			return true;
		usleep(20000);
	}
	return false;
}

static bool ready(const x6100_remote_status_t *st)
{
	return st->rig_ready;
}

static bool to_dv(const x6100_remote_status_t *st)
{
	return st->mode_changed && st->mode == X6100_MODE_DV;
}

// Phase 3: the UR / R2 the rig holds, as wanted (fakerig stores what is set)
static const char *G_WANT_UR;
static const char *G_WANT_R2;

static bool tx_is(const x6100_remote_status_t *st)
{
	return st->dv_tx_valid && strcmp(st->dv_tx_ur, G_WANT_UR) == 0 && strcmp(st->dv_tx_r2, G_WANT_R2) == 0
		&& strcmp(st->dv_tx_r1, "PI1FAK B") == 0;
}

static bool route(x6100_remote_t *r, const x6100_remote_rx_t *rx, x6100_remote_status_t *st, int kind,
	const char *target, const char *ur, const char *r2)
{
	G_WANT_UR = ur;
	G_WANT_R2 = r2;
	if (x6100_remote_dv_route(r, kind, target) != 0) {
		fprintf(stderr, "route %d %s: not sent\n", kind, target != NULL ? target : "");
		return false;
	}
	if (!run(r, rx, 6000, st, tx_is)) {
		fprintf(stderr, "route %d %s: rig has UR [%s] R1 [%s] R2 [%s]\n", kind, target != NULL ? target : "",
			st->dv_tx_ur, st->dv_tx_r1, st->dv_tx_r2);
		return false;
	}
	return true;
}

static bool tx_known(const x6100_remote_status_t *st)
{
	return st->dv_tx_valid;
}

// fakerig's heard caller (PA3XYZ /9700 to CQCQCQ via PI1FAK G) with its D-PRS position
static bool heard(const x6100_remote_status_t *st)
{
	return st->dv_heard && strcmp(st->dv_call, "PA3XYZ") == 0 && st->dv_dist_valid;
}

// The rig's antennas (2026-12-14, the APP key while remote): known, then the one asked
static int G_WANT_ANT;
static int G_WANT_IO;

static bool ant_known(const x6100_remote_status_t *st)
{
	return st->ant >= 0 && st->rx_io >= 0;
}

static bool ant_is(const x6100_remote_status_t *st)
{
	return st->ant == G_WANT_ANT && st->rx_io == G_WANT_IO;
}

// The RX lamp (2026-12-20): the rig's squelch open, then shut
static bool busy(const x6100_remote_status_t *st)
{
	return st->rx_busy;
}

static bool idle(const x6100_remote_status_t *st)
{
	return !st->rx_busy;
}

int main(int argc, char **argv)
{
	x6100_remote_cfg_t cfg = { .host = "127.0.0.1", .port = 50001, .user = "u", .pass = "p", .tx_dummy = false };
	x6100_remote_rx_t rx = { .freq_hz = 145500000, .mode = X6100_MODE_NFM, .filter = 0, .agc = X6100_AGC_FAST };
	x6100_remote_status_t st;
	x6100_remote_t *r = NULL;
	bool dv;

	if (argc != 4 || (strcmp(argv[2], "dv") != 0 && strcmp(argv[2], "nodv") != 0)) {
		fprintf(stderr, "usage: %s <rig dir> <dv|nodv> <fakerig console fifo>\n", argv[0]);
		return 2;
	}
	cfg.rig_dir = argv[1];
	dv = strcmp(argv[2], "dv") == 0;

	if (x6100_remote_open(&r, &cfg) != 0) {
		fprintf(stderr, "x6100_remote_open failed\n");
		return 1;
	}

	CHECK(run(r, &rx, 15000, &st, ready));
	run(r, &rx, 3000, &st, NULL);	/* the start-up reads; our first push answered */

	// The rig's supply (2026-12-14), polled by the core (addition 74): fakerig's Vd and Id
	// through the rig file's tables
	CHECK(st.rig_vd_valid && st.rig_vd > 5.0 && st.rig_vd < 60.0);
	CHECK(st.rig_id_valid && st.rig_id >= 0.0 && st.rig_id < 40.0);
	fprintf(stderr, "rig supply: %.1f V %.1f A\n", st.rig_vd, st.rig_id);

	if (!dv) {
		CHECK(x6100_remote_has_dv(r) == 0);

		// The antennas (2026-12-14): ANT1-4 and ANT-RX I/O OFF / A / B on the 785x; the
		// APP key's next antenna and next I/O, read back from the rig
		CHECK(x6100_remote_has_ant(r));
		CHECK(run(r, &rx, 15000, &st, ant_known));
		fprintf(stderr, "ant: ANT%d  rx-ant %d  rx-io %d\n", st.ant + 1, st.ant_rx, st.rx_io);
		G_WANT_ANT = st.ant < 3 ? st.ant + 1 : 0;
		G_WANT_IO = st.rx_io;
		CHECK(x6100_remote_ant_next(r) == 0);
		CHECK(run(r, &rx, 8000, &st, ant_is));
		G_WANT_IO = st.rx_io < 2 ? st.rx_io + 1 : 0;
		CHECK(x6100_remote_ant_rx_next(r) == 0);
		CHECK(run(r, &rx, 8000, &st, ant_is));
		fprintf(stderr, "ant: ANT%d  rx-ant %d  rx-io %d\n", st.ant + 1, st.ant_rx, st.rx_io);

		// The RX lamp (2026-12-20): MAIN's squelch (15 01) shut on the fakerig, then open
		CHECK(run(r, &rx, 8000, &st, idle));
		say(argv[3], "sql main open");
		CHECK(run(r, &rx, 8000, &st, busy));
		say(argv[3], "sql main shut");
		CHECK(run(r, &rx, 8000, &st, idle));
	} else {
		CHECK(!x6100_remote_has_ant(r));	/* IC-9700: no Antenna command */
		CHECK(x6100_remote_ant_next(r) == -1);

		CHECK(x6100_remote_has_dv(r) == 1);

		// DV set on the rig: the head takes it over as X6100_MODE_DV (by name)
		say(argv[3], "mode main 17");
		CHECK(run(r, &rx, 8000, &st, to_dv));
		rx.mode = X6100_MODE_DV;

		// The head to FM and back to DV: fakerig's status shows the mode it has
		run(r, &rx, 1500, &st, NULL);
		rx.mode = X6100_MODE_NFM;
		run(r, &rx, 2000, &st, NULL);
		say(argv[3], "status");
		rx.mode = X6100_MODE_DV;
		run(r, &rx, 2000, &st, NULL);
		say(argv[3], "status");
		run(r, &rx, 500, &st, NULL);

		// Phase 2: a caller heard in DV, in the status as the head shows it; fakerig's
		// position for it (Utrecht) and the rig's own (Amsterdam): some 35 km
		say(argv[3], "heard PA3XYZ");
		CHECK(run(r, &rx, 15000, &st, heard));
		CHECK(strcmp(st.dv_note, "9700") == 0);
		CHECK(strcmp(st.dv_ur, "CQCQCQ") == 0);
		CHECK(strcmp(st.dv_r1, "PI1FAK G") == 0);
		CHECK(strcmp(st.dv_msg, "fakerig heard you") == 0);
		CHECK(st.dv_receiving && st.dv_seen && st.dv_seq >= 1);
		CHECK(st.dv_locator[0] != '\0' && st.dv_km > 20.0 && st.dv_km < 60.0);
		fprintf(stderr, "dv: %s /%s > %s  R1 %s  %s %.0f km %03d deg  %s\n", st.dv_call, st.dv_note, st.dv_ur,
			st.dv_r1, st.dv_locator, st.dv_km, st.dv_bearing, st.dv_msg);

		// The DETAILS (2026-12-14): MY call, TX message, the position as sent, the GPS message
		CHECK(strcmp(st.dv_my, "PA0FAK") == 0);
		CHECK(st.dv_tx_msg[0] != '\0');
		CHECK(st.dv_gps_valid && strcmp(st.dv_gps_call, "PA3XYZ-7") == 0);
		CHECK(st.dv_gps_lat > 52.0 && st.dv_gps_lat < 52.2 && st.dv_gps_lon > 5.0 && st.dv_gps_lon < 5.2);
		CHECK(st.dv_gps_msg[0] != '\0');
		fprintf(stderr, "details: MY %s /%s  TX MSG %s  GPS %s %.4f %.4f  %s\n", st.dv_my, st.dv_my_note,
			st.dv_tx_msg, st.dv_gps_call, st.dv_gps_lat, st.dv_gps_lon, st.dv_gps_msg);

		// Phase 3: routes from the repeater in R1 (fakerig: PI1FAK B), read back from the rig
		CHECK(run(r, &rx, 6000, &st, tx_known));
		CHECK(strcmp(st.dv_tx_r1, "PI1FAK B") == 0);
		CHECK(route(r, &rx, &st, DV_GATEWAY, NULL, "CQCQCQ  ", "PI1FAK G"));
		CHECK(route(r, &rx, &st, DV_ECHO, NULL, "       E", "PI1FAK G"));
		CHECK(route(r, &rx, &st, DV_LINK, "REF030 C", "REF030CL", "PI1FAK G"));
		CHECK(route(r, &rx, &st, DV_CALL, "PA3XYZ", "PA3XYZ  ", "PI1FAK G"));
		CHECK(route(r, &rx, &st, DV_LOCAL, NULL, "CQCQCQ  ", "        "));
	}

	x6100_remote_close(r);
	printf("x6100_remote_dv_test %s: %s\n", argv[2], G_FAIL == 0 ? "ok" : "FAILED");
	return G_FAIL == 0 ? 0 : 1;
}
