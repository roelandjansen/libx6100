#!/usr/bin/env bash
set -euo pipefail

#
# Cross-compile libx6100 and tools on openSUSE Tumbleweed
#
# Target: Allwinner R16 (Cortex-A7, ARMv7 hard-float).
# Uses zig as C compiler driver with its bundled musl: fully static binaries,
# independent of the radio's glibc. Install: zypper install zig
#

readonly C_TARGET="arm-linux-musleabihf"
readonly C_TARGET_GLIBC="arm-linux-gnueabihf.2.23"
readonly C_CPU="cortex_a7"
readonly C_OUT="out"
readonly C_TOOLS=(x6100_audio x6100_info x6100_input x6100_iqcal x6100_lcdtest x6100_mixer x6100_rodump x6100_spk x6100_trx x6100_tune x6100_tx)

G_ZIG="${ZIG:-zig}"
G_CFLAGS=(-std=c11 -D_GNU_SOURCE -Wall -Wextra -O2 -Iinclude)
G_CFLAGS+=("-DX6100_REV=\"$(git -C "$(dirname -- "${BASH_SOURCE[0]}")" rev-parse --short HEAD 2>/dev/null || printf '%s' dev)\"")	# shown on the GEN status page

#
# Check that zig is available
#

check_zig() {
	if ! command -v -- "${G_ZIG}" >/dev/null 2>&1; then
		printf 'error: %s not found; install with: zypper install zig\n' "${G_ZIG}" >&2
		exit 1
	fi
}

#
# Compile wrapper for the ARM target
#

zcc() {
	"${G_ZIG}" cc -target "${C_TARGET}" -mcpu="${C_CPU}" "${G_CFLAGS[@]}" "$@"
}

#
# Build static library
#

build_lib() {
	zcc -c -o "${C_OUT}/x6100.o" src/x6100.c
	zcc -c -o "${C_OUT}/x6100_lcd.o" src/x6100_lcd.c
	zcc -c -o "${C_OUT}/x6100_font_freq.o" src/x6100_font_freq.c
	zcc -c -o "${C_OUT}/x6100_pcm.o" src/x6100_pcm.c
	zcc -c -o "${C_OUT}/x6100_civ.o" src/x6100_civ.c
	"${G_ZIG}" ar rcs "${C_OUT}/libx6100.a" "${C_OUT}/x6100.o" "${C_OUT}/x6100_lcd.o" "${C_OUT}/x6100_font_freq.o" \
		"${C_OUT}/x6100_pcm.o" "${C_OUT}/x6100_civ.o"
	printf 'built %s\n' "${C_OUT}/libx6100.a"
}

#
# Build tools, statically linked and stripped
#

#
# Build the LD_PRELOAD register sniffer against the radio's glibc (not musl)
#

build_sniff() {
	"${G_ZIG}" cc -target "${C_TARGET_GLIBC}" -mcpu="${C_CPU}" "${G_CFLAGS[@]}" -shared -fPIC -s \
		-o "${C_OUT}/x6100_i2csniff.so" tools/x6100_i2csniff.c -ldl -lpthread
	printf 'built %s\n' "${C_OUT}/x6100_i2csniff.so"
}

#
# Build the network client core of libx6100_app (third_party/libx6100_app, git
# submodule): core/, model/ and its vendored Opus and ADPCM, as out/libx6100_core.a.
# Only x6100_trx links it (--remote); the library stays baseband control only.
# The Opus source list comes from libx6100_app's own make fragment, so a new
# pin of the submodule brings its list along.
#

build_core() {
	local L_APP="third_party/libx6100_app"
	local L_OBJ="${C_OUT}/core-obj"
	local L_SRC
	local L_O
	local L_OPUS_SRCS
	local L_CORE_SRCS
	local L_OBJS=()

	if [[ ! -f "${L_APP}/core/session.h" ]]; then
		git submodule update --init -- "${L_APP}"
	fi

	if ! L_OPUS_SRCS="$(make -s -C "${L_APP}" -f mk/third_party.mk \
		--eval='print-tp: ; @printf "%s\n" $(SRC_THIRD_PARTY)' print-tp)"; then
		printf '%s\n' 'error: cannot read the source list from libx6100_app mk/third_party.mk' >&2
		exit 1
	fi

	L_CORE_SRCS="$(cd -- "${L_APP}" && find core model -maxdepth 1 -name '*.c' | sort)"
	mkdir -p -- "${L_OBJ}"

	while IFS= read -r L_SRC; do
		L_O="${L_OBJ}/${L_SRC//\//_}.o"
		zcc_core -c -o "${L_O}" "${L_APP}/${L_SRC}"
		L_OBJS+=("${L_O}")
	done <<< "${L_CORE_SRCS}"

	while IFS= read -r L_SRC; do
		L_O="${L_OBJ}/${L_SRC//\//_}.o"
		zcc_tp -c -o "${L_O}" "${L_APP}/${L_SRC}"
		L_OBJS+=("${L_O}")
	done <<< "${L_OPUS_SRCS}"

	rm -f -- "${C_OUT}/libx6100_core.a"
	"${G_ZIG}" ar rcs "${C_OUT}/libx6100_core.a" "${L_OBJS[@]}"
	printf 'built %s (libx6100_app %s)\n' "${C_OUT}/libx6100_core.a" \
		"$(git -C "${L_APP}" rev-parse --short HEAD 2>/dev/null || printf '%s' '?')"
}

#
# Compile wrappers for libx6100_app: its own code with its own flags, the vendored
# third-party code (Opus, ADPCM) unmodified and without warnings, as its make does
#

zcc_core() {
	"${G_ZIG}" cc -target "${C_TARGET}" -mcpu="${C_CPU}" -std=c11 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -O2 \
		-DNDEBUG -Ithird_party/libx6100_app "$@"
}

zcc_tp() {
	local L_OPUS="third_party/libx6100_app/third_party/opus"

	"${G_ZIG}" cc -target "${C_TARGET}" -mcpu="${C_CPU}" -std=gnu11 -w -O2 -DNDEBUG -DOPUS_BUILD -DUSE_ALLOCA \
		-DHAVE_LRINTF -DHAVE_LRINT '-DPACKAGE_VERSION="1.5.2"' -I"${L_OPUS}/include" -I"${L_OPUS}/celt" \
		-I"${L_OPUS}/silk" -I"${L_OPUS}/silk/float" "$@"
}

build_tools() {
	local L_TOOL

	for L_TOOL in "${C_TOOLS[@]}"; do
		if [[ "${L_TOOL}" == x6100_trx ]]; then
			continue	# below, with the remote head
		fi

		zcc -static -s -o "${C_OUT}/${L_TOOL}" "tools/${L_TOOL}.c" "${C_OUT}/libx6100.a"
		printf 'built %s\n' "${C_OUT}/${L_TOOL}"
	done

	#
	# x6100_trx with --remote (control head for a remote Icom): tools/x6100_remote.c
	# and the libx6100_app core
	#

	zcc -static -s -DX6100_REMOTE -Ithird_party/libx6100_app -o "${C_OUT}/x6100_trx" tools/x6100_trx.c \
		tools/x6100_remote.c "${C_OUT}/libx6100.a" "${C_OUT}/libx6100_core.a" -lpthread
	printf 'built %s\n' "${C_OUT}/x6100_trx"

	#
	# x6100_rx: the x6100_trx source built receive-only
	#

	zcc -static -s -DX6100_RX_ONLY -o "${C_OUT}/x6100_rx" tools/x6100_trx.c "${C_OUT}/libx6100.a"
	printf 'built %s\n' "${C_OUT}/x6100_rx"
}

#
# Build liquid-dsp (third_party/liquid-dsp, git submodule, MIT) as a static library
# for the radio with its own CMake, zig as the compiler: portable C, no SIMD probes
# (they would try to run ARM code here), no FFTW; out/liquid/lib/libliquid.a and
# out/liquid/include/liquid/liquid.h. Needs cmake (zypper install cmake); without
# it this step is skipped with a warning, the rest of the build does not use it yet.
# -Wno-format (last on the compiler line, after its -Wall): liquid-dsp prints time_t
# with %ld (64-bit time_t on 32-bit musl);
# harmless there, and we do not patch its source.
#

build_liquid() {
	local L_SRC="third_party/liquid-dsp"
	local L_WRAP="${PWD}/${C_OUT}/zig-wrap"
	local L_BUILD="${C_OUT}/liquid-build"
	local L_TOOL

	if ! command -v cmake >/dev/null 2>&1; then
		printf '%s\n' 'warning: cmake not found, liquid-dsp skipped (zypper install cmake)' >&2
		return 0
	fi

	if [[ ! -f "${L_SRC}/include/liquid.h" ]]; then
		git submodule update --init --depth 1 -- "${L_SRC}"
	fi

	#
	# cmake wants one program per tool: small wrappers around zig
	#

	mkdir -p -- "${L_WRAP}"

	for L_TOOL in cc ar ranlib; do
		if [[ "${L_TOOL}" == cc ]]; then
			printf '#!/usr/bin/env bash\nexec "%s" cc -target %s -mcpu=%s "$@" -Wno-format\n' "${G_ZIG}" "${C_TARGET}" "${C_CPU}" \
				> "${L_WRAP}/zig-${L_TOOL}"
		else
			printf '#!/usr/bin/env bash\nexec "%s" %s "$@"\n' "${G_ZIG}" "${L_TOOL}" > "${L_WRAP}/zig-${L_TOOL}"
		fi

		chmod +x -- "${L_WRAP}/zig-${L_TOOL}"
	done

	cmake -S "${L_SRC}" -B "${L_BUILD}" -DCMAKE_SYSTEM_NAME=Linux -DCMAKE_SYSTEM_PROCESSOR=arm \
		-DCMAKE_C_COMPILER="${L_WRAP}/zig-cc" -DCMAKE_CXX_COMPILER="${L_WRAP}/zig-cc" \
		-DCMAKE_AR="${L_WRAP}/zig-ar" -DCMAKE_RANLIB="${L_WRAP}/zig-ranlib" -DCMAKE_BUILD_TYPE=Release \
		-DBUILD_SHARED_LIBS=OFF -DBUILD_STATIC_LIBS=ON -DBUILD_EXAMPLES=OFF -DBUILD_AUTOTESTS=OFF \
		-DBUILD_BENCHMARKS=OFF -DENABLE_SIMD=OFF -DFIND_SIMD=OFF -DFIND_FFTW=OFF -DENABLE_COLOR=OFF \
		-DENABLE_TIMESTAMPS=OFF > "${C_OUT}/liquid-cmake.log"
	cmake --build "${L_BUILD}" -j "$(nproc)" >> "${C_OUT}/liquid-cmake.log"

	mkdir -p -- "${C_OUT}/liquid/lib" "${C_OUT}/liquid/include/liquid"
	cp -- "${L_BUILD}/libliquid.a" "${C_OUT}/liquid/lib/"
	cp -- "${L_SRC}/include/liquid.h" "${C_OUT}/liquid/include/liquid/"
	printf 'built %s (liquid-dsp %s)\n' "${C_OUT}/liquid/lib/libliquid.a" "$(git -C "${L_SRC}" describe --tags 2>/dev/null || printf '%s' '?')"

	#
	# Link check: a tiny tool against it (also runs on the radio)
	#

	zcc -static -s -I"${C_OUT}/liquid/include" -o "${C_OUT}/x6100_liquid" tools/x6100_liquid.c \
		"${C_OUT}/liquid/lib/libliquid.a" -lm
	printf 'built %s\n' "${C_OUT}/x6100_liquid"
}

#
# Print a fingerprint of everything that goes into the build: the tracked (and
# edited) sources, this script and the zig version
#

src_fingerprint() {
	{
		git ls-files -z -- src include tools build.sh | xargs -0 sha256sum
		git submodule status 2>/dev/null || true	# none yet: nothing to add
		"${G_ZIG}" version
	} | sha256sum | cut -d ' ' -f 1
}

#
# Fast-forward to the remote branch; refuse to merge or rebase on our own
#

update_tree() {
	if ! git -C . rev-parse --git-dir >/dev/null 2>&1; then
		printf '%s\n' 'not a git checkout: no pull'
		return 0
	fi

	local L_BEFORE

	L_BEFORE="$(sha256sum -- build.sh)"

	if ! git pull --ff-only; then
		printf '%s\n' 'error: git pull --ff-only failed (local commits or conflicts?)' >&2
		exit 1
	fi

	# Submodules (third_party/liquid-dsp) follow the commit recorded here
	git submodule update --init --depth 1

	# The pull changed this script: bash has read the old one (tool list, deploy), so run
	# the new one with the same arguments; no second pull
	if [[ "$(sha256sum -- build.sh)" != "${L_BEFORE}" ]]; then
		printf '%s\n' 'build.sh changed with the pull: starting the new one'
		exec bash ./build.sh --no-pull "${G_ARGV[@]}"
	fi
}

#
# Copy the binaries and the quick reference to the radio
#

deploy() {
	local L_FILE

	for L_FILE in "${C_DEPLOY[@]}"; do
		if [[ ! -f "${L_FILE}" ]]; then
			printf 'error: %s missing\n' "${L_FILE}" >&2
			exit 1
		fi
	done

	scp -- "${C_DEPLOY[@]}" "${G_HOST}:/root/"
	printf 'deployed to %s:/root: %s\n' "${G_HOST}" "${C_DEPLOY[*]}"

	# The boot script (OpenX6X00): x6100_trx at boot when /etc/x6100/boot.trx exists
	# (x6100_ui.sh boot trx | gui); without that file it does nothing
	scp -q -- scripts/S96x6100_trx "${G_HOST}:/etc/init.d/S96x6100_trx"
	ssh -- "${G_HOST}" "chmod 755 /etc/init.d/S96x6100_trx"
	printf '%s\n' 'deployed /etc/init.d/S96x6100_trx (boot: x6100_ui.sh boot trx|gui)'

	# wfserver's own copy of the rig file: wfserver turns wfview's requests into CI-V with
	# it, so an old copy loses what the new one adds (2026-11-07: WLAN sent as MIC)
	if ssh -- "${G_HOST}" "test -d /opt/wfserver/share/wfview/rigs"; then
		scp -q -- contrib/wfview/X6100.rig contrib/wfview/X6200.rig "${G_HOST}:/opt/wfserver/share/wfview/rigs/"
		printf '%s\n' 'deployed X6100.rig and X6200.rig (reserved) to /opt/wfserver/share/wfview/rigs (wfserver reads them at its start)'
	fi

	# x6100_trx's own rig files for --remote (2026-12-13): libx6100_app's, which carry the
	# core's additions (DV RX ..., memory write ...); wfserver's plain wfview set lacked
	# them, so D-STAR receive never polled. wfserver keeps its own set
	ssh -- "${G_HOST}" "mkdir -p ${C_TRX_RIGS}"
	scp -q -- third_party/libx6100_app/rigs/*.rig "${G_HOST}:${C_TRX_RIGS}/"
	printf 'deployed the rig files of libx6100_app to %s (x6100_trx --remote)\n' "${C_TRX_RIGS}"

	# Built only with cmake present: copied when there
	if [[ -f "${C_OUT}/x6100_liquid" ]]; then
		scp -q -- "${C_OUT}/x6100_liquid" "${G_HOST}:/root/"
		printf 'deployed %s\n' "${C_OUT}/x6100_liquid"
	fi

	settings_seed
	deploy_wfserver
	deploy_rade
}

#
# The RADE benchmark (contrib/rade/build.sh), when built: copied only when it changed
# (the model makes it tens of MB: a long wait over WiFi every deploy). A checksum over
# the files is kept on the radio in /root/rade/.sum
#

deploy_rade() {
	local L_SUM
	local L_HAVE

	if [[ ! -x "${C_OUT}/rade/rade_tx_wav" ]]; then
		return 0
	fi

	L_SUM="$(cd -- "${C_OUT}/rade" && sha256sum -- * | sha256sum | cut -d ' ' -f 1)"
	L_HAVE="$(ssh -- "${G_HOST}" "cat /root/rade/.sum 2>/dev/null" || true)"	# not there: empty

	if [[ "${L_SUM}" == "${L_HAVE}" ]]; then
		printf '%s\n' "rade: /root/rade up to date"
		return 0
	fi

	printf '%s\n' "rade: sending ${C_OUT}/rade to ${G_HOST}"
	ssh -- "${G_HOST}" "mkdir -p /root/rade && rm -f /root/rade/.sum"
	scp -q -C -- "${C_OUT}"/rade/* "${G_HOST}:/root/rade/"
	ssh -- "${G_HOST}" "printf '%s\n' ${L_SUM} > /root/rade/.sum"
	printf 'deployed %s to %s:/root/rade (run /root/rade/rade_bench.sh)\n' "${C_OUT}/rade" "${G_HOST}"
}

#
# The wfserver bundle (contrib/wfserver/build.sh), when there: installed as /opt/wfserver,
# only when it differs from the one on the radio (about 33 MB); after the settings, so a
# backed-up wfserver.ini wins over the example
#

#
# Pass stdin to stdout with a progress line on stderr: pv when there, else dd
#

progress() {
	if command -v pv > /dev/null 2>&1; then
		pv -s "${1}"
	else
		dd bs=1M iflag=fullblock status=progress	# GNU dd: one line, redrawn
	fi
}

deploy_wfserver() {
	local L_SUM
	local L_HAVE
	local L_SIZE

	if [[ ! -f "${G_WFSERVER}" ]]; then
		return 0
	fi

	L_SUM="$(sha256sum -- "${G_WFSERVER}" | cut -d ' ' -f 1)"
	L_HAVE="$(ssh -- "${G_HOST}" "cat ${C_WFS_DIR}/.bundle 2>/dev/null" || true)"	# not installed: empty

	if [[ "${L_SUM}" == "${L_HAVE}" ]]; then
		printf '%s\n' "wfserver: ${C_WFS_DIR} up to date"
		return 0
	fi

	# The image's busybox tar has no gzip: unpack the gzip here and stream the tar, with
	# ssh compression for the WiFi. Unpacked beside the old bundle, then swapped: a running
	# wfserver keeps its files until restarted
	L_SIZE="$(gzip -l -- "${G_WFSERVER}" | awk 'NR == 2 { print $2 }')"
	printf 'wfserver: sending the bundle to %s (%d MB as tar)\n' "${G_HOST}" "$((L_SIZE / 1048576))"

	if ! gzip -dc -- "${G_WFSERVER}" | progress "${L_SIZE}" | ssh -C -- "${G_HOST}" "set -e
		rm -rf ${C_WFS_DIR}.new ${C_WFS_DIR}.old
		trap 'rm -rf ${C_WFS_DIR}.new' EXIT
		mkdir -p ${C_WFS_DIR}.new
		cd ${C_WFS_DIR}.new
		tar -x
		mv ${C_WFS_DIR}.new/wfserver-armhf/* ${C_WFS_DIR}.new/
		rmdir ${C_WFS_DIR}.new/wfserver-armhf
		printf '%s\n' ${L_SUM} > ${C_WFS_DIR}.new/.bundle
		if [ -d ${C_WFS_DIR} ]; then mv ${C_WFS_DIR} ${C_WFS_DIR}.old; fi
		mv ${C_WFS_DIR}.new ${C_WFS_DIR}
		rm -rf ${C_WFS_DIR}.old
		mkdir -p ${C_RADIO_SETTINGS}
		if [ ! -f ${C_RADIO_SETTINGS}/wfserver.ini ]; then
			cp ${C_WFS_DIR}/wfserver.ini.example ${C_RADIO_SETTINGS}/wfserver.ini
			printf '%s\n' 'wfserver: installed wfserver.ini from the example (users: wfserver.sh --setup)'
		fi"; then
		printf '%s\n' "error: wfserver install on ${G_HOST} failed; ${C_WFS_DIR} left as it was" >&2
		return 1
	fi

	printf 'deployed %s to %s:%s (restart a running wfserver)\n' "${G_WFSERVER}" "${G_HOST}" "${C_WFS_DIR}"
}

#
# Settings on the radio (/etc/x6100) and their local copy ($X6100_CONFIG): a new SD
# card image wipes the radio, so backup keeps them here and deploy puts them back
#

settings_on_radio() {
	ssh -- "${G_HOST}" "cd ${C_RADIO_SETTINGS} 2>/dev/null && ls -1 ${C_SETTINGS[*]} 2>/dev/null" || true	# none yet: empty
}

settings_seed() {
	local L_HAVE
	local L_FILE

	L_HAVE="$(settings_on_radio)"
	ssh -- "${G_HOST}" "mkdir -p ${C_RADIO_SETTINGS}"

	for L_FILE in "${C_SETTINGS[@]}"; do
		if grep -qx -- "${L_FILE}" <<< "${L_HAVE}"; then
			continue
		fi

		if [[ -f "${G_CONFIG}/${L_FILE}" ]]; then
			scp -q -- "${G_CONFIG}/${L_FILE}" "${G_HOST}:${C_RADIO_SETTINGS}/${L_FILE}"
			printf 'restored %s from %s\n' "${L_FILE}" "${G_CONFIG}"
		elif [[ "${L_FILE}" == messages.conf ]]; then
			scp -q -- docs/x6100_messages.conf.example "${G_HOST}:${C_RADIO_SETTINGS}/${L_FILE}"
			printf 'installed %s from the example\n' "${L_FILE}"
		elif [[ "${L_FILE}" == memories.conf ]]; then
			scp -q -- docs/x6100_memories.conf.example "${G_HOST}:${C_RADIO_SETTINGS}/${L_FILE}"
			printf 'installed %s from the example\n' "${L_FILE}"
		elif [[ "${L_FILE}" == x6100_trx.conf ]]; then
			scp -q -- docs/x6100_trx.conf.example "${G_HOST}:${C_RADIO_SETTINGS}/${L_FILE}"
			printf 'installed %s from the example\n' "${L_FILE}"
		fi
	done

	remote_conf_restore seed	# no example installed: it would list rigs that are not there
}

#
# The remote rigs (remote.conf) from the local copy to the radio, mode 600 there (else
# x6100_trx leaves the file unused); with "seed" only when the radio has none
#

remote_conf_restore() {
	if [[ ! -f "${G_CONFIG}/${C_REMOTE_CONF}" ]]; then
		return 0
	fi

	if [[ "${1:-}" == seed ]] && ssh -- "${G_HOST}" "test -f ${C_RADIO_SETTINGS}/${C_REMOTE_CONF}"; then
		return 0
	fi

	scp -q -- "${G_CONFIG}/${C_REMOTE_CONF}" "${G_HOST}:${C_RADIO_SETTINGS}/${C_REMOTE_CONF}"
	ssh -- "${G_HOST}" "chmod 600 ${C_RADIO_SETTINGS}/${C_REMOTE_CONF}"
	printf 'restored %s (mode 600)\n' "${C_REMOTE_CONF}"
}

settings_backup() {
	local L_FILE

	mkdir -p -- "${G_CONFIG}"

	for L_FILE in $(settings_on_radio); do
		scp -q -- "${G_HOST}:${C_RADIO_SETTINGS}/${L_FILE}" "${G_CONFIG}/${L_FILE}"
		printf 'saved %s\n' "${G_CONFIG}/${L_FILE}"
	done

	# Saved WiFi profiles (NetworkManager keyfiles, with their passwords: kept 0600)
	mkdir -p -- "${G_CONFIG}/${C_NM_DIR##*/}"
	chmod 700 -- "${G_CONFIG}/${C_NM_DIR##*/}"

	if scp -q -p -- "${G_HOST}:${C_NM_DIR}/*.nmconnection" "${G_CONFIG}/${C_NM_DIR##*/}/"; then
		printf 'saved WiFi profiles in %s\n' "${G_CONFIG}/${C_NM_DIR##*/}"
	else
		printf '%s\n' 'no WiFi profiles on the radio'
	fi

	# Remote rigs (passwords in plain text): kept 0600 here, as on the radio
	if scp -q -p -- "${G_HOST}:${C_RADIO_SETTINGS}/${C_REMOTE_CONF}" "${G_CONFIG}/${C_REMOTE_CONF}" 2> /dev/null; then
		chmod 600 -- "${G_CONFIG}/${C_REMOTE_CONF}"
		printf 'saved %s (mode 600)\n' "${G_CONFIG}/${C_REMOTE_CONF}"
	else
		printf 'no %s on the radio\n' "${C_REMOTE_CONF}"
	fi

	# Voice messages (MSG): the WAV files
	mkdir -p -- "${G_CONFIG}/voice"

	if scp -q -- "${G_HOST}:${C_RADIO_SETTINGS}/voice/*.wav" "${G_CONFIG}/voice/" 2> /dev/null; then
		printf 'saved voice messages in %s\n' "${G_CONFIG}/voice"
	else
		printf '%s\n' 'no voice messages on the radio'
	fi
}

settings_restore() {
	local L_FILE

	ssh -- "${G_HOST}" "mkdir -p ${C_RADIO_SETTINGS}"

	for L_FILE in "${C_SETTINGS[@]}"; do
		if [[ -f "${G_CONFIG}/${L_FILE}" ]]; then
			scp -q -- "${G_CONFIG}/${L_FILE}" "${G_HOST}:${C_RADIO_SETTINGS}/${L_FILE}"
			printf 'restored %s\n' "${L_FILE}"
		fi
	done

	# WiFi profiles: NetworkManager reads keyfiles at start, so restart it
	if compgen -G "${G_CONFIG}/${C_NM_DIR##*/}/*.nmconnection" > /dev/null; then
		scp -q -- "${G_CONFIG}/${C_NM_DIR##*/}/"*.nmconnection "${G_HOST}:${C_NM_DIR}/"
		ssh -- "${G_HOST}" "chmod 600 ${C_NM_DIR}/*.nmconnection && /etc/init.d/S45network-manager restart"
		printf '%s\n' 'restored WiFi profiles, NetworkManager restarted'
	fi

	remote_conf_restore

	# Voice messages (MSG)
	if compgen -G "${G_CONFIG}/voice/*.wav" > /dev/null; then
		ssh -- "${G_HOST}" "mkdir -p ${C_RADIO_SETTINGS}/voice"
		scp -q -- "${G_CONFIG}/voice/"*.wav "${G_HOST}:${C_RADIO_SETTINGS}/voice/"
		printf '%s\n' 'restored voice messages'
	fi
}

#
# Distribution archive for OpenX6X00 images: out/x6100_trx-<rev>.tar.gz with the files
# at their places on the radio (payload/), install.sh (run on the PC: one tar over ssh,
# one password) and README.md. The wfserver bundle and its rig files go in when built
# (out/wfserver-armhf.tar.gz). Settings, a remote.conf or the boot choice: never
#

#
# dist: wfserver belongs in it; stop, before the build, when it is not built
#

dist_check() {
	if [[ ! -f "${G_WFSERVER}" && "${G_DIST_NOWFS}" -eq 0 ]]; then
		printf '%s\n' "error: dist without wfserver: ${G_WFSERVER} is not built" \
			'  build it first (contrib/wfserver/README.md), as a normal user:' \
			'    git clone https://github.com/wf-group/wfview.git' \
			'    contrib/wfserver/container.sh <the wfview clone>' \
			'  or build.sh dist --no-wfserver for an archive without it' >&2
		exit 1
	fi
}

make_dist() {
	local L_REV
	local L_NAME
	local L_DIR
	local L_PAY

	dist_check
	L_REV="$(git rev-parse --short HEAD 2>/dev/null || printf '%s' dev)"	# not a checkout: dev
	L_NAME="x6100_trx-${L_REV}"
	L_DIR="${C_OUT}/dist/${L_NAME}"
	L_PAY="${L_DIR}/payload"

	rm -rf -- "${C_OUT}/dist"
	mkdir -p -- "${L_PAY}/root/x6100_dist" "${L_PAY}/etc/init.d"

	install -m 755 -- "${C_OUT}/x6100_trx" scripts/x6100_ui.sh scripts/x6100_giveaway.sh "${L_PAY}/root/"
	install -d -m 755 -- "${L_PAY}${C_TRX_RIGS}"
	install -m 644 -- third_party/libx6100_app/rigs/*.rig "${L_PAY}${C_TRX_RIGS}/"	# x6100_trx --remote (2026-12-13)
	install -m 644 -- docs/x6100_trx_quickref.md "${L_PAY}/root/"
	install -m 755 -- scripts/S96x6100_trx "${L_PAY}/etc/init.d/"
	install -m 755 -- scripts/dist/post_install.sh "${L_PAY}/root/x6100_dist/"
	install -m 644 -- docs/x6100_trx.conf.example docs/x6100_memories.conf.example docs/x6100_messages.conf.example \
		docs/x6100_remote.conf.example "${L_PAY}/root/x6100_dist/"
	install -m 755 -- scripts/dist/install.sh "${L_DIR}/"
	install -m 644 -- scripts/dist/README.md "${L_DIR}/"

	if [[ -f "${G_WFSERVER}" ]]; then
		mkdir -p -- "${L_PAY}/opt"
		tar -xzf "${G_WFSERVER}" -C "${L_PAY}/opt"
		mv -- "${L_PAY}/opt/wfserver-armhf" "${L_PAY}/opt/wfserver"
		install -m 644 -- contrib/wfview/X6100.rig contrib/wfview/X6200.rig "${L_PAY}/opt/wfserver/share/wfview/rigs/"
		printf 'dist: with wfserver (%s)\n' "${G_WFSERVER}"
	else
		printf 'dist: without wfserver (%s not built)\n' "${G_WFSERVER}"
	fi

	tar -C "${C_OUT}/dist" --owner=0 --group=0 --numeric-owner -czf "${C_OUT}/${L_NAME}.tar.gz" -- "${L_NAME}"
	printf 'dist: %s (%s); install: tar -xzf, cd %s, ./install.sh <address of the radio>\n' \
		"${C_OUT}/${L_NAME}.tar.gz" "$(du -h -- "${C_OUT}/${L_NAME}.tar.gz" | cut -f 1)" "${L_NAME}"
}

#
# Usage
#

usage() {
	printf '%s\n' \
		'usage: build.sh [options] [deploy] [dist]' \
		'       build.sh backup | restore' \
		'' \
		'  (none)       git pull, then build only if a source changed' \
		'  deploy       the same, then scp x6100_trx, x6100_ui.sh, the quick reference and' \
		'               x6100_liquid (when built)' \
		'               to $X6100_HOST:/root (default root@x6100)' \
		'               and settings missing on the radio from $X6100_CONFIG (or the example);' \
		'               the wfserver bundle $X6100_WFSERVER (default out/wfserver-armhf.tar.gz,' \
		'               from contrib/wfserver/build.sh) to /opt/wfserver when there and changed' \
		'  dist         the same build, then out/x6100_trx-<rev>.tar.gz for OpenX6X00 images:' \
		'               the files at their places on the radio, install.sh (run on the PC:' \
		'               ./install.sh <address>, one ssh connection with your key) and README.md;' \
		'               with the wfserver bundle (stops when it is not built:' \
		'               contrib/wfserver; --no-wfserver: without); no settings or passwords' \
		'  backup       copy the radio settings (/etc/x6100) to $X6100_CONFIG' \
		'               (default ~/.config/x6100); no build' \
		'  restore      copy $X6100_CONFIG to the radio, overwriting; no build' \
		'  -f, --force  build even when nothing changed' \
		'  --no-pull    skip git pull' \
		'  -h, --help   this text'
}

readonly C_STAMP="${C_OUT}/.fingerprint"
readonly C_DEPLOY=("${C_OUT}/x6100_trx" scripts/x6100_ui.sh docs/x6100_trx_quickref.md)
readonly C_RADIO_SETTINGS="/etc/x6100"
readonly C_SETTINGS=(x6100_trx.conf x6100_trx.state filters.conf memories.conf birdies.conf messages.conf wfserver.ini)
readonly C_REMOTE_CONF="remote.conf"	# remote rigs with passwords: copied apart, mode 600 (remote_conf_restore)
readonly C_NM_DIR="/etc/NetworkManager/system-connections"
readonly C_WFS_DIR="/opt/wfserver"
readonly C_TRX_RIGS="/root/x6100_rigs"	# x6100_trx's rig files (libx6100_app's), for --remote (2026-12-13)

G_ARGV=("$@")	# the arguments as given, for the restart after a pull that changed build.sh
G_HOST="${X6100_HOST:-root@x6100}"
G_CONFIG="${X6100_CONFIG:-${HOME}/.config/x6100}"
G_WFSERVER="${X6100_WFSERVER:-${C_OUT}/wfserver-armhf.tar.gz}"
G_SETTINGS=""
G_FORCE=0
G_PULL=1
G_DEPLOY=0
G_DIST=0
G_DIST_NOWFS=0	# dist --no-wfserver: an archive without wfserver on purpose

while [[ $# -gt 0 ]]; do
	case "$1" in
		-f|--force)
			G_FORCE=1
			;;
		--no-pull)
			G_PULL=0
			;;
		backup|restore)
			G_SETTINGS="$1"
			;;
		deploy)
			G_DEPLOY=1
			;;
		dist)
			G_DIST=1
			;;
		--no-wfserver)
			G_DIST_NOWFS=1
			;;
		-h|--help)
			usage
			exit 0
			;;
		*)
			usage >&2
			exit 1
			;;
	esac

	shift
done

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if [[ "${G_SETTINGS}" == backup ]]; then
	settings_backup
	exit 0
elif [[ "${G_SETTINGS}" == restore ]]; then
	settings_restore
	exit 0
fi

if [[ "${G_DIST}" -eq 1 ]]; then
	dist_check	# before the build: no waiting for an archive that cannot be made
fi

check_zig

if [[ "${G_PULL}" -eq 1 ]]; then
	update_tree
fi

mkdir -p -- "${C_OUT}"

#
# Private zig caches inside the build dir: avoids stale or foreign global cache state
#

export ZIG_GLOBAL_CACHE_DIR="${PWD}/${C_OUT}/zig-cache-global"
export ZIG_LOCAL_CACHE_DIR="${PWD}/${C_OUT}/zig-cache"

G_PRINT="$(src_fingerprint)"

if [[ "${G_FORCE}" -eq 0 && -f "${C_STAMP}" && "$(cat -- "${C_STAMP}")" == "${G_PRINT}" ]]; then
	printf '%s\n' 'sources unchanged: no build (use -f to force)'
else
	printf 'zig %s\n' "$("${G_ZIG}" version)"
	build_lib
	build_core
	build_tools
	build_sniff
	build_liquid
	printf '%s\n' "${G_PRINT}" > "${C_STAMP}"
fi

if [[ "${G_DEPLOY}" -eq 1 ]]; then
	deploy
fi

if [[ "${G_DIST}" -eq 1 ]]; then
	make_dist
fi
