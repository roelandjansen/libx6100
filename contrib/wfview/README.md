# wfview rig file for the X6100 (x6100_trx)

`X6100.rig` (rig file format 2.10) lets wfview talk to x6100_trx as an **X6100** instead of an
IC-705. It is made from wfview's own `rigs/IC-705.rig` by `mkrig.sh` (bash + awk), so
it follows the IC-705 file when wfview changes it.

Made from: wfview `v3-initial`, commit 00c62ce (2026-06-02), `rigs/IC-705.rig`
(wfview, GPL-3.0; the rig file stays under its licence).

## Use

1. Copy `X6100.rig` into wfview's rig directory (next to `IC-705.rig`), or load it as a
   user rig file.
2. On the radio: GEN, row CI-V ADDRESS, turn to X6100 61 (at once, kept), or `civaddr 61` in
   `/etc/x6100/x6100_trx.conf` (then the GEN row is fixed).
3. In wfview: CI-V address 61 (hex, decimal 97), or auto: x6100_trx answers the 19 00
   broadcast with its address and wfview picks the rig file that has it.

With `civaddr a4` (the default) x6100_trx stays an IC-705 and wfview uses its IC-705 file.

## What differs from the IC-705 file

The X6100 works the Icom way: the IC-705 commands and polls stay in the file, except for
the 23 functions the X6100 does not have (2026-11-02; before, they stayed and x6100_trx
answered NG): tones / CTCSS / DTCS (16 42 43 5D, 1B 00 01 02 07), APF and twin peak
(14 05, 16 32 4F), DIGI-SEL, drive gain, the COMP and Id meters, RX antenna, filter
shape, SSB TX bandwidth, REF adjust, USB / LAN mod level, XFC, CI-V Output, scope RBW.
Scan (0E) and power control (18) were dropped too until 2026-11-20: x6100_trx has a
scan now and answers 18 01 (18 00, power off, NG by choice), and the stock firmware
switches on / off from CAT. wfview
polled some of them every few seconds for an FA (16 5D, the FM tones) and showed the
others as controls that did nothing. Every command left is answered by x6100_trx (a
read without its parameter, as 1A 00, answers NG).
The commands, the 1A 00 memory layout (A and B side and name, but no group bytes) and the scope
data are the IC-705's. Only the identity and what the radio can do differ:

| Item | IC-705 file | X6100.rig |
|---|---|---|
| Model, CI-V address | IC-705, A4 | X6100, 61 (odd: never a real Icom; the Xiegu ID 1D 19 is 61 00) |
| rigctld model | 3085 | 3087 (hamlib `RIG_MODEL_X6100`) |
| LAN, WiFi | yes | no (network: wfserver on the radio over `cat pty`) |
| Commands | 124 | 101 of them (the 23 the X6100 lacks dropped), plus Notch Filter (14 0D, notch position) |
| CI-V transceive | 1A 05 0112 | 1A 05 0131 (the IC-705 item, as hamlib has it; 0112 is the IC-7610's) |
| Tuning step | codes 0-8 | 0-13 (as the IC-705's step list in the same file) |
| Scope spans | ±2.5-500 kHz | ±1.5, 3, 6.25, 12.5, 25, 50 kHz (the 100 kHz IQ, as the stock FFT SPAN 100k-12.5k; ±48 kHz and down until 2026-11-29); Scope Span max 5 |
| Bands | HF, 6 m, 2 m, 70 cm, air, WFM, LF | HF, 60 m, 6 m, 4 m (as the IC-7300 / 7100 files: no band stacking register, the button sets the frequency); Gen 0.1485-75 MHz |
| Modes | 10 | LSB, USB, AM, CW, FM, CW-R; AM filter up to 6 kHz |
| Preamp | off, 1, 2 | off, on (Preamp Status max 1) |
| Inputs | MIC, USB, M/U, WLAN | MIC, USB, LAN (the IC-705 WLAN, wfview type 4; x6100_trx LAN: the network audio when wfview keys, the mic for the PTT key; 2026-11-07) |
| Memories | 100 groups, 1A 00 gg gg cc cc | one bank, channels 1-99, 1A 00 cc cc (MemGroups=0, MemFormat without the group: wfview then sends no group, as for an IC-7300; with the group field it timed out, 2026-11-02) |
| Memory Contents string | `\\x1a\\00` (the x missing: wfview sends 1A 5C 30 30, answered FA; an upstream bug, 2026-11-02; fix for wfview: `patches/0001-IC-705.rig-fix-Memory-Contents-command-string.patch`, `git am` in a wfview checkout; in wfview v3 (main) upstream, so only for 2.x) | `\\x1a\\x00` |
| AGC (16 12) | as AGC Time Constant (that is 1A 04, 0-13) | as AGC Status, as wfview's IC-7300 file (01 fast, 02 mid, 03 slow; 2026-11-03). The wfview GUI uses neither; its rigctld `AGC` level maps to AGC Time Constant with a x2 scaling that fits neither 16 12 nor hamlib's values: a wfview issue, not one for the rig file |
| Voice TX | 28 (data 0-8) | 28 00 (then 0-8), as the IC-705 CI-V reference: x6100_trx sends message M1-M8, 00 stops (2026-11-03; hamlib `send_voice_mem`; the wfview GUI does not use it) |
| System Date, Time, UTC Offset | 1A 05 0165 / 0166 / 0170 | the same, kept since 2026-11-03: wfview Set Clock / set radio time on connect sets the X6100 clock while NTP does not keep it (x6100_trx `cattime`) |

Fixed edges (27 16 / 27 1E) are kept: wfview counts the band `Range` thresholds to get
the IC-705 range code, which gives the same 12 HF ranges as x6100_trx.

## Make it again

```
bash mkrig.sh <wfview>/rigs/IC-705.rig > X6100.rig	# <wfview>: GitHub wf-group/wfview main (v3; 6d745b7)
bash mkrig.sh <wfview>/rigs/IC-705.rig X6200 > X6200.rig
```

The bands, modes and changes are at the top of the awk program in `mkrig.sh`.

## X6200 (reserved)

`X6200.rig` is reserved for the Xiegu X6200 (2026-11-12): for now the same file as
`X6100.rig`, with model X6200 and its own CI-V address **0x63** (99), so wfview and
wfserver can tell the two radios apart. 0x63 is free among the wfview rig files and odd,
as the X6100's 0x61, so never a real Icom's (first 0x80 was taken, the IC-7410's on real
Icoms; changed the same day). The hamlib model is still the X6100's (3087). Both files are
made by `mkrig.sh`, both go into the wfserver bundle and onto the radio with `build.sh
deploy`. x6100_trx does not answer on 0x63 yet (`X6100_CIV_ADDR_X6200` in
`include/x6100_civ.h` reserves it).

## Status

Built 2026-10-27, not tried with wfview yet. To check: wfview loads it and connects
(auto and 61), scope and fixed edges, memory window (read, write, name, split TX side),
and that the NG answers on the items we lack do not upset it.
