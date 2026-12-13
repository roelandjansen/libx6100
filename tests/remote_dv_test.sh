#!/usr/bin/env bash
set -euo pipefail

#
# x6100_remote's D-STAR mode on the host, against wfba2's fakerig (2026-12-13).
# Builds the libx6100_app core and tools/x6100_remote.c with the host's gcc (the X6100
# audio stubbed in the test), then runs tests/x6100_remote_dv_test.c twice: an IC-9700
# (DV both ways) and an IC-785x (no DV).
#
#   FAKERIG=/path/to/wfba2/build/release/fakerig tests/remote_dv_test.sh
#

readonly C_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
readonly C_APP="${C_ROOT}/third_party/libx6100_app"
readonly C_FAKERIG="${FAKERIG:-}"

G_TMP="$(mktemp -d)"
G_FAKE_PID=""

#
# Stop fakerig, remove the build directory
#

cleanup() {
	if [[ -n "${G_FAKE_PID}" ]]; then
		kill "${G_FAKE_PID}" 2>/dev/null || true	# may be gone already
	fi
	exec 3>&- 2>/dev/null || true	# the fifo's keep-open descriptor
	rm -rf -- "${G_TMP}"
}
trap cleanup EXIT

#
# The core and its vendored Opus, as build.sh's build_core but with gcc for the host
#

build_core() {
	local L_SRC
	local L_O
	local L_OPUS_SRCS
	local L_CORE_SRCS
	local L_OPUS="${C_APP}/third_party/opus"

	L_OPUS_SRCS="$(make -s -C "${C_APP}" -f mk/third_party.mk \
		--eval='print-tp: ; @printf "%s\n" $(SRC_THIRD_PARTY)' print-tp)"
	L_CORE_SRCS="$(cd -- "${C_APP}" && find core model -maxdepth 1 -name '*.c' | sort)"
	mkdir -p -- "${G_TMP}/obj"

	while IFS= read -r L_SRC; do
		L_O="${G_TMP}/obj/${L_SRC//\//_}.o"
		gcc -std=c11 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -O2 -DNDEBUG -I"${C_APP}" -c -o "${L_O}" \
			"${C_APP}/${L_SRC}"
	done <<< "${L_CORE_SRCS}"

	while IFS= read -r L_SRC; do
		L_O="${G_TMP}/obj/${L_SRC//\//_}.o"
		gcc -std=gnu11 -w -O2 -DNDEBUG -DOPUS_BUILD -DUSE_ALLOCA -DHAVE_LRINTF -DHAVE_LRINT \
			'-DPACKAGE_VERSION="1.5.2"' -I"${L_OPUS}/include" -I"${L_OPUS}/celt" -I"${L_OPUS}/silk" \
			-I"${L_OPUS}/silk/float" -c -o "${L_O}" "${C_APP}/${L_SRC}"
	done <<< "${L_OPUS_SRCS}"

	ar rcs "${G_TMP}/libcore.a" "${G_TMP}"/obj/*.o
}

#
# One run: fakerig as the rig, the test against it; fakerig's console output checked
# for the modes the head set (FM: 5, DV: 17 as the rig files' Reg)
#

run_rig() {
	local L_RIG="$1"
	local L_WHAT="$2"
	local L_FIFO="${G_TMP}/console"
	local L_LOG="${G_TMP}/fakerig-${L_RIG}.log"
	local L_RC=0

	rm -f -- "${L_FIFO}"
	mkfifo -- "${L_FIFO}"
	exec 3<>"${L_FIFO}"	# kept open: each line the test writes does not end fakerig's input
	"${C_FAKERIG}" --rig "${L_RIG}" <"${L_FIFO}" >"${L_LOG}" 2>&1 &
	G_FAKE_PID="$!"
	sleep 1

	"${G_TMP}/x6100_remote_dv_test" "${C_APP}/rigs" "${L_WHAT}" "${L_FIFO}" || L_RC=$?

	kill "${G_FAKE_PID}" 2>/dev/null || true	# may be gone already
	wait "${G_FAKE_PID}" 2>/dev/null || true	# killed: its status is not ours
	G_FAKE_PID=""
	exec 3>&-

	if [[ "${L_WHAT}" == dv ]]; then
		if ! grep -q -- 'MAIN [0-9]* Hz mode 5,' "${L_LOG}" || ! grep -q -- 'MAIN [0-9]* Hz mode 17,' "${L_LOG}"; then
			printf '%s\n' "error: fakerig did not get FM then DV from the head (${L_LOG}):" >&2
			grep -- 'MAIN ' "${L_LOG}" >&2 || true	# nothing to show is a result too
			L_RC=1
		fi
	fi

	return "${L_RC}"
}

if [[ -z "${C_FAKERIG}" || ! -x "${C_FAKERIG}" ]]; then
	printf '%s\n' 'error: set FAKERIG to wfba2'"'"'s build/release/fakerig' >&2
	exit 2
fi

build_core
gcc -std=c11 -D_GNU_SOURCE -Wall -Wextra -O2 -I"${C_ROOT}/include" -I"${C_APP}" -o "${G_TMP}/x6100_remote_dv_test" \
	"${C_ROOT}/tests/x6100_remote_dv_test.c" "${C_ROOT}/tools/x6100_remote.c" "${G_TMP}/libcore.a" -lpthread -lm

G_RC=0
run_rig IC-9700 dv || G_RC=1
run_rig IC-785x nodv || G_RC=1
exit "${G_RC}"
