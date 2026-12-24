/*
 * x6100_remote.h - x6100_trx as a control head for a remote Icom (receive only)
 *
 * x6100_trx --remote <host> <port> <user> <password>
 *
 * The UI, the knobs and the keys stay as they are; the rig behind them is an Icom
 * on the RS-BA1 / wfview UDP protocol (libx6100_app core, third_party/libx6100_app),
 * reached through wfserver or the rig's own LAN port.
 *
 * The baseband still runs, as audio output only: the speaker and the headphone
 * hang off it and play the codec only in play mode (register 12 bit 0x8, STATUS.md
 * item 18). In remote mode x6100_trx writes a fixed head state: play mode, RX volume,
 * TX enable off on both VFOs, TX power 0, tuner straight through. PTT, codec TX and
 * the tuner are never set. The mics go to the baseband only: no TX.
 *
 * The UI pushes its whole state every pass (as apply() does); only changes go out
 * as CI-V. What the rig reports (its own VFO knob, another client) comes back
 * through x6100_remote_poll() and is taken over by the UI.
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "x6100_regs.h"

#include "core/dv_access.h"
#include "core/dv_card.h"

typedef struct
{
	//
	// Server
	//
	const char *host;
	uint16_t port;
	const char *user;
	const char *pass;
	const char *rig_dir;		/* wfview .rig files */

	//
	// TX through a dummy load (--remote-tx-dummy): the X6100 keys its own baseband at
	// 0.1 W into a dummy, its monitor (the mic) comes back on the codec capture and goes
	// to the rig as TX audio. false: receive only, PTT refused by the session
	//
	bool tx_dummy;

	//
	// Where the rig's own DATA OFF MOD is kept while the head has it on LAN (2026-12-16;
	// NULL: nowhere): a session that ends without putting it back (crash, kill, power
	// cut) leaves a line, and the next session to the rig puts it back at its close
	//
	const char *lanmod_path;

	//
	// The rig's audio buffer in ms (remote.conf latency=N, 2026-12-19; 0: 150, as wfview):
	// over Wi-Fi an IC-7110 wanted 300, at 150 the audio dropped out
	//
	uint16_t latency_ms;
} x6100_remote_cfg_t;

typedef struct
{
	//
	// Receiver, in x6100_trx terms
	//
	uint32_t freq_hz;
	x6100_mode_t mode;
	int filter;			/* FIL1-3, 0-based */
	x6100_agc_t agc;
	bool att;
	bool pre;
	int rfg;			/* 0-100 */

	//
	// DSP switches
	//
	bool nr;
	bool nb;

	//
	// The rig's tuner on / off (2026-11-14; tune: x6100_remote_tune)
	//
	bool atu;

	//
	// Split on / off (2026-11-20): TX on the rig's other VFO / sub receiver; only a change
	// on the head goes out (at connect the head takes the rig's state)
	//
	bool split;
} x6100_remote_rx_t;

// The controls the rig reports back (bits of x6100_remote_status_t.ctl_changed)
enum { X6100_REMOTE_C_AGC = 1, X6100_REMOTE_C_ATT = 2, X6100_REMOTE_C_PRE = 4, X6100_REMOTE_C_RFG = 8,
	X6100_REMOTE_C_NR = 16, X6100_REMOTE_C_NB = 32, X6100_REMOTE_C_ATU = 64, X6100_REMOTE_C_SPLIT = 128 };

typedef struct
{
	//
	// Link
	//
	bool connected;
	char state[24];			/* session state name, for the status line */
	char radio[33];

	//
	// Changed at the rig (not by us): take over in the UI
	//
	bool freq_changed;
	uint32_t freq_hz;
	bool mode_changed;
	x6100_mode_t mode;
	int filter;

	// The controls, in the same way: X6100_REMOTE_C_* bits for those changed at the rig,
	// the new values in ctl (only those fields)
	unsigned ctl_changed;
	x6100_remote_rx_t ctl;

	//
	// Meter
	//
	bool smeter_valid;
	double smeter_dbm;
	bool rig_tx;			/* the rig is keyed (another client) */
	bool rig_ready;			/* the rig file is loaded (the rig answered its CI-V ID): controls work */
	int cw_pitch;			/* the rig's CW pitch in Hz, 0 not known yet (the decoder listens there) */
	int rf_power;			/* the rig's RF power setting, Icom 0-255, -1 not known yet (the TX box shows it) */
	int filter_hz;			/* the rig's filter width in Hz for its mode and filter (Filter Width), 0 not known */
	bool ovf;			/* the rig's ADC overflow as last read (Overflow Status, 2026-12-24) */
	bool rig_tuning;		/* the rig's tuner is tuning (Tuner/ATU Status 2) */

	//
	// The other VFO (A / B rigs: the unselected one) or the sub receiver (main / sub rigs),
	// where TX goes with split (2026-11-20): the head shows it as its VFO B
	//
	bool other_valid;
	uint32_t other_hz;
	bool other_mode_valid;
	x6100_mode_t other_mode;

	//
	// D-STAR received (2026-12-13, while the rig is in DV): the last caller as the rig
	// reads it, trimmed; dv_seq counts new callers, dv_seen: heard while connected (else
	// from before the connect, its age unknown). Locator, distance and bearing when the
	// caller sends its own D-PRS position (and the rig knows its own)
	//
	bool dv_heard;
	bool dv_receiving;		/* voice or signal now */
	bool dv_bk;
	bool dv_emr;
	bool dv_loss;			/* packet loss */
	bool dv_seen;
	uint32_t dv_seq;
	char dv_call[9];
	char dv_note[5];
	char dv_ur[9];
	char dv_r1[9];
	char dv_r2[9];
	char dv_msg[21];		/* "" none */
	char dv_locator[7];		/* "" no position */
	bool dv_dist_valid;
	double dv_km;
	int dv_bearing;

	//
	// D-STAR to transmit with (2026-12-13, phase 3): UR / R1 / R2 as the rig holds them,
	// 8 characters space padded as the rig sends them (core/dv.h takes them so)
	//
	bool dv_tx_valid;
	char dv_tx_ur[9];
	char dv_tx_r1[9];
	char dv_tx_r2[9];

	//
	// The rig's supply (2026-12-14, libx6100_app addition 74): Vd in volts and Id in amps
	// as its rig file's tables give them; not the X6100's own battery
	//
	bool rig_vd_valid;
	double rig_vd;
	bool rig_id_valid;
	double rig_id;

	//
	// D-STAR details (2026-12-14, the route panel's DETAILS): MY call and note, the TX
	// message, the caller's GPS position as sent (not only the locator), the GPS message
	// (any station's); "" / false when not there
	//
	char dv_my[9];
	char dv_my_note[5];
	char dv_tx_msg[21];
	char dv_rx_r2[9];
	bool dv_gps_valid;
	char dv_gps_call[10];
	double dv_gps_lat;
	double dv_gps_lon;
	bool dv_gps_alt_valid;
	double dv_gps_alt_m;
	int dv_gps_course;		/* degrees, -1 none */
	int dv_gps_speed_tenths;	/* 0.1 km/h, -1 none */
	char dv_gps_time[20];
	char dv_gps_msg[56];		/* "PA3XYZ-7: message" (call 9, ": ", message 43) */

	//
	// The caller card (2026-12-16; core dv_card, as the app and wfba2): its fields, and
	// whether it shows now (dv_card_due on each poll: a receive start or a new caller
	// heard while connected opens it, x6100_remote_dv_card_hold seconds after the
	// transmission it goes; x6100_remote_dv_card_close: closed by a key)
	//
	bool dv_card_valid;
	bool dv_card_due;
	dv_card_t dv_card;

	//
	// The access repeater the rig sits on (core dv_access_from: MAIN in DV, R1 a repeater,
	// DUP- / DUP+ with its offset), for the head's book; not while a pick is on its way
	//
	bool dv_acc_valid;
	struct dv_access dv_acc;

	//
	// The rig's antennas (2026-12-14, the APP key while remote): ant 0 ANT1 ..., -1 not
	// known or no Antenna command; ant_rx RX-ANT of that antenna 0 / 1, -1 where the rig
	// sends no such byte; rx_io ANT-RX I/O 0 OFF, 1 A, 2 B (IC-785x), -1 none
	//
	int ant;
	int ant_rx;
	int rx_io;

	//
	// The RX lamp (2026-12-20, libx6100_app addition 82, rig_rx_busy): a squelch of the rig
	// open, or no squelch status known (busy while receiving, as before)
	//
	bool rx_busy;
} x6100_remote_status_t;

typedef struct x6100_remote x6100_remote_t;

//
// Lifecycle
//

int x6100_remote_open(x6100_remote_t **out, const x6100_remote_cfg_t *cfg);
void x6100_remote_close(x6100_remote_t *r);

//
// UI -> rig: whole state, only changes are sent
//

void x6100_remote_apply(x6100_remote_t *r, const x6100_remote_rx_t *rx);

//
// Rig -> UI
//

void x6100_remote_poll(x6100_remote_t *r, x6100_remote_status_t *st);
bool x6100_remote_smeter(const x6100_remote_t *r, double *dbm);	/* as last polled, no side effects */

//
// Rig scope: one new row since the last call, else false. bins: len values 0-160
// (Icom amplitude), low_hz to high_hz; valid until the next call
//

typedef struct
{
	uint64_t low_hz;
	uint64_t high_hz;
	size_t len;
	const uint8_t *bins;
} x6100_remote_scope_t;

bool x6100_remote_scope(x6100_remote_t *r, x6100_remote_scope_t *out);

// The received audio (left channel, 48 kHz S16) since the last call, at most max
// samples; for the CW decoder (main loop)
size_t x6100_remote_audio_tap(x6100_remote_t *r, int16_t *out, size_t max);

//
// TX (--remote-tx-dummy only; the session refuses PTT otherwise). Main loop:
// x6100_remote_ptt keys or releases the rig, x6100_remote_ptt_alive while keyed (the
// session drops PTT when it stops), x6100_remote_tx_audio the monitor from the capture
// (S16 stereo, 48 kHz)
//

int x6100_remote_ptt(x6100_remote_t *r, bool on);
void x6100_remote_ptt_alive(x6100_remote_t *r);
void x6100_remote_tx_audio(x6100_remote_t *r, const int16_t *stereo, size_t frames);

//
// What the session sent of the TX audio (counters since the start; peak / rms of the
// last block, 0..1), for the log while keyed
//

typedef struct
{
	uint32_t packets;
	uint32_t blocks;
	uint32_t overruns;
	float peak;
	float rms;
	bool available;
	unsigned codec;			/* the TX codec the rig agreed to (0x04 LPCM 16 bit mono) */
	unsigned rate;			/* ... and its sample rate */
} x6100_remote_tx_stats_t;

void x6100_remote_tx_stats(x6100_remote_t *r, x6100_remote_tx_stats_t *out);

// The session's TX gain in % (0-400, 100 unchanged; console txdgain)
void x6100_remote_tx_gain(x6100_remote_t *r, int percent);

// The caller card: seconds it stays after a DV transmission (0-120, 0 off; dvpop, default
// DV_CARD_HOLD_S), and closed by hand till the next transmission
void x6100_remote_dv_card_hold(x6100_remote_t *r, int seconds);
void x6100_remote_dv_card_close(x6100_remote_t *r);

// An access repeater picked (core addition 79, as the app): VFO Mode (07, DR left) now,
// then after 400 ms the frequency, DV, duplex and offset, and R1 / R2 with the route in
// use kept (Local CQ when none); the head takes the frequency and mode over as a change
// at the rig. -1 when the rig file has no DV TX Call, -2 with SUB selected
int x6100_remote_dv_access(x6100_remote_t *r, const struct dv_access *a);

// Every CI-V frame to and from the rig in hex on stderr (console civtrace; 2026-12-13)
void x6100_remote_trace(x6100_remote_t *r, bool on);

// D-STAR route (2026-12-13, phase 3): kind as core/dv.h enum dv_route (DV_LOCAL, DV_GATEWAY,
// DV_CALL, DV_REPEATER, DV_LINK, DV_UNLINK, DV_INFO, DV_ECHO), target the call, repeater
// "PI1ALK B" or reflector "REF030 C" (NULL for the others), from the repeater the rig has
// in R1. 0 sent; -1 no repeater in R1 or the target does not fit; else the session's error
int x6100_remote_dv_route(x6100_remote_t *r, int kind, const char *target);

// The rig's tuner: tune now (TX rigs only; 0 sent, < 0 refused or no tuner)
int x6100_remote_tune(x6100_remote_t *r);

// The rig's antennas (2026-12-14): has_ant true where its rig file has Antenna; ant_next
// the next antenna up to the rig file's Max, then ANT1; ant_rx_next ANT-RX I/O OFF / A / B
// on a rig with RX Antenna up to Max 2 (IC-785x), else RX-ANT on / off where the rig
// sends that byte (IC-7610, 7760). 0 sent; -1 the rig has none or its state is not in
bool x6100_remote_has_ant(const x6100_remote_t *r);
int x6100_remote_ant_next(x6100_remote_t *r);
int x6100_remote_ant_rx_next(x6100_remote_t *r);

// The rig has D-STAR (its rig file has a mode named DV; IC-9700, IC-705, IC-905): 1 yes,
// 0 no, -1 not known yet (the rig file not in); X6100_MODE_DV then works both ways
int x6100_remote_has_dv(const x6100_remote_t *r);

// The rig has a tuner (its rig file has Tuner/ATU Status); false until the rig file is in
bool x6100_remote_has_tuner(const x6100_remote_t *r);

// The rig cannot transmit on its TX frequency (libx6100_app addition 86: WFM, the airband
// 108-137 MHz): "NO TX WFM" / "NO TX AIRBAND", else NULL. PTT and tune are refused there
const char *x6100_remote_tx_inhibited(x6100_remote_t *r);

// The rig file is in and has no tuner (not the same as !has_tuner: unknown until then)
bool x6100_remote_no_tuner(const x6100_remote_t *r);

// The receiver in use on a rig with main and sub: "MAIN" / "SUB"; NULL for a rig without
const char *x6100_remote_vfo_name(const x6100_remote_t *r);

// The rig's filter width for its mode and filter in use, in Hz: 0 sent, < 0 refused
int x6100_remote_filter_width(x6100_remote_t *r, int hz);

// The rig on / off (CI-V 18 01 / 18 00; also in standby, without a rig file): 0 sent
int x6100_remote_power(x6100_remote_t *r, bool on);

// The rig's own VFOs (2026-11-20, with remote split: the head's VFO B is the rig's other
// VFO / sub): swap them (07 B0), or the other takes the one in use (07 A0 / B1); A / B
// or main / sub as the rig file has it. 0 sent, < 0 the rig has neither
int x6100_remote_vfo(x6100_remote_t *r, bool equal);

// The full TX power of the band hz is in, in W, from the rig file's Bands (2026-11-27,
// as the app); 0 when the rig file does not give it
double x6100_remote_band_power(x6100_remote_t *r, uint32_t hz);

//
// Bands
//

typedef struct
{
	uint32_t low;
	uint32_t high;
	char name[16];
} x6100_remote_band_t;

// The rig's bands from its rig file for IARU region 1-3 (and those for all), each name
// once, by frequency; 0 until the rig file is loaded (band keys, 2026-11-14)
size_t x6100_remote_bands(x6100_remote_t *r, int region, x6100_remote_band_t *out, size_t max);
