# libx6100 / x6100_trx — status

Snapshot: 2026-11-14. Last tag: v0.17.17 (2026-11-14; remote rigs: /etc/x6100/remote.conf
(mode 600), LOCAL and the rigs switched while running (RIG panel: GEN held 1.5 s; rig
<name>), the note names the rig (REMOTE TRX IC9700), each rig its own frequencies;
rigs past the X6100's range (IC-9700: 2 m / 70 cm / 23 cm, small Hz digits, band keys
on the rig's bands, VHF / UHF in the band plan); the rig's DATA OFF MOD set to LAN and
restored; the rig's screen no longer taken (core: Scope On/Off not recurring); build.sh
dist (install archive for OpenX6X00, wfserver from v3 in it); verified on IC-7851,
IC-9700, IC-7760), on v0.17.16 (2026-11-14; remote head transmits:
--remote-tx-dummy, voice TX on the rig with the X6100 mic through a dummy load
(REMOTE TRX; the mic audio band-passed 300-2700 Hz and gated, LAN audio at 16 kHz;
mic AUTO acts as HAND; verified on an IC-7851), the rig's RF power under the TX box;
wfserver held off automatically while x6100_trx --remote runs, x6100_ui.sh trx
stop|start|restart; wfview followed on GitHub main (v3); X6200 at CI-V 0x63; the CW
decoder on the remote head too), on v0.17.15 (2026-11-12; CW decoder (scope panel CW
DECODER, decodes on the band); remote head: REMOTE RX note, CW-R, the rig's RF gain /
NR / NB / ATT / PRE back to the head, ID asked at the rig's address, own quick poll,
REMOTE: WAIT FOR RIG; X6200.rig and CI-V 0x63 reserved; baseband hang log; notes not
over panels), on v0.17.14 (2026-11-07; scope markers A / B / T as the
IC-7851 (MARKERS choice, B and T through the waterfall, no T where TX is refused); the
tune line in the waterfall and in 3D; the squelch mutes wfview too, SQL push; bbreset
without a console (MFK push, the command pipe /tmp/x6100_trx.cmd); screenshots (shot,
LOCK long); oob / nooob saved in the state; UK 60 m segments; the portrait frequency at
a fixed width), on v0.17.13 (2026-11-07; panels as a radio menu (MFK turn
selects, push switches or edits); scripts/x6100_giveaway.sh; own S-meter squelch with a
marker on the bar and the arc (verified in NFM); the TX audio source and OOB on the arc
meter in TX; LAN as TX audio input: wfview keys the network audio, the PTT key and the
hand mic the mic (verified, with X6100.rig LAN on PC and wfserver)), on v0.17.12
(2026-11-07; faster VFO tuning when the knob
turns fast (x2 / x5 / x10 on steps up to 1 kHz, GEN row VFO SPEED, verified); the
gimmick: a 3D waterfall, scope panel WATERFALL 3D (works)), on v0.17.11 (2026-11-07;
OpenX6X00 (ON6URE) as the base
image instead of IU1WXY (README: why); x6100_trx at boot via S96x6100_trx and
`x6100_ui.sh boot trx|gui`, quit brings the GUI back, power off does not), on v0.17.10
(2026-11-07; x6100_trx goes on when the ssh
session closes (SIGHUP); the birdie list 1024 entries (256 filled up on 6 m), the scan
threshold 16 dB, `birdiescan [all] [quiet]` (WiFi and Bluetooth off meanwhile); the WiFi
symbol (verified); the birdie comb of 7.58 kHz shown to be the radio's own (display,
supply, USB, WiFi, BT ruled out)), on v0.17.9 (2026-11-06; the start names the IP addresses and the
wfserver UDP ports (control, CI-V, audio, from wfserver.ini), again when an address or
the wfserver state changes), on v0.17.8 (2026-11-05; the VOL knob as VOL / SQL / RFG (VOL
long, back to VOL after 10 s), mute, volume and squelch free under LOCK; the portrait footer in
fixed columns: lock, RFG, SQL, VOL; the auto lock released on the way to landscape;
portrait, auto lock, frame rate and console help verified), on v0.17.7 (2026-11-05;
portrait verified on the radio
(rotation 180, photo in the README); layout portrait | landscape on the command line and
the console (also while locked); --help and console help), on v0.17.6 (2026-11-05; the
portrait layout for handheld use
(GEN LAYOUT, red TX line, arc meter, small scope, auto lock 20 s); baseband watchdog
(BASEBAND NOT RESPONDING) and `bbreset` / `--bbreset` over its GPIO reset line (works on a
healthy baseband); the VFO goes round at the range ends; 9 kHz step on LW / MW in any mode;
the AGC MID row dropped (AUTO is by mode in the baseband); the volume free under LOCK),
on v0.17.5 (2026-11-04; LAN and CAT indicators (verified);
tuning range 148.5 kHz - 75 MHz (`freqmin` / `freqmax`, RX and TX found working to 75
MHz); the 4 m band (band keys, regions nl and uk, X6100.rig 4m button); 10 and 100 kHz
steps; PRE key short = ATT, long = PRE; AGC MID / AUTO; the charging flag dropped
(not on 1.1.9); RADE deployed only when changed), on v0.17.4 (2026-11-03; the scope
frequency scale fixed: the
IQ is 100 kHz wide, not 96 (verified); AGC SLOW / FAST times and HANG, LINE IN / OUT as the
stock UI 1.2.0; CI-V 28 00 voice TX (messages M1-M8) and the clock from CAT (1A 05 0165 /
0166 / 0170, `cattime`); GEN rows saved 2 s after a change; battery 99 shown as 100 %, the
charging flag; Bluetooth state after a reboot verified), on v0.17.3 (2026-11-03; X6100.rig:
16 12 as AGC Status, not
AGC Time Constant; the ATU toast verified; x6100_civ_compare.md updated for memories;
Xiegu APP refactor and baseband protocol expected end of December, in TODO), on v0.17.2
(2026-11-02; band keys with GEN in the band order
at its frequency, ATU on shows the tuner memory in use, the wfview memory window works:
1A 00 group as wfview sends it, X6100.rig without the group and with the Memory Contents
string fixed (the IC-705 file has it wrong: patch for wfview made), CAT memories read only
by default (`catmem`), 60 m channels in the memories example), on v0.17.1 (2026-11-01; a
new README photo, the RADE mic requirement for a clean-room baseband in TODO), on v0.17.0
(memory mode Icom style, SCROLL-F pages, the fixed window painted with the LO near its
centre, edges at most 75 kHz and an edge panel, SCOPE OUT OF RANGE, HOLD from CI-V,
transceive of levels and switches, no freeze on a busy codec, the SWR scan readout, a
more patient start). Before: v0.16.0
(2026-10-31; CI-V on the DEV port and the pty at once, GEN row WFSERVER, clock, Bluetooth
headset autoconnect, no headset mic), v0.15.0 (2026-10-30; baseband IF shift, AM tone
gone, AM raster, VOX N/A), v0.14.0 (2026-10-29, on 030ff5f; wfserver, twin PBT, scope
panel, MSG / APP keys, TOT, RADE studies).
Tags are made by hand: they cannot be pushed from the cloud sessions.
Open work in detail: `TODO.md`. Use: `x6100_trx_quickref.md`. CAT: `x6100_civ.md`.

## Where we are

Radio: X6100 on the OpenX6X00 image (since 2026-11-07; before: the IU1WXY image), stock
baseband BASE 1.1.9. Why the IU1WXY image was left: README, "Why the IU1WXY image was
left" (0.2 has no ssh; the image refuses to start once a file is changed; it is closed).
`x6100_ui.sh stop` stops the GUI (x6100_gui in the x6100_daemon loop); `x6100_trx` then
owns the baseband. `x6100_ui.sh boot trx` starts x6100_trx at boot (S96x6100_trx).

Verified on the radio:

- RX / TX, ATU tune with L / C / S, PTT key, CAT PTT; hand mic PTT keys the baseband
- scope modes, span, audio scope, split RF / AF view, reference levels (F2 long)
- NR / NB / notch, DSP panel, filter panel, S-meter, OVF, meters
- VFO A / B with A=B and notes; split (PTT key and hand mic), RIT / XIT
- settings files (`x6100_trx.conf` yours, `x6100_trx.state` last state), backup / restore
- GEN panel: brightness (inverted backlight, 5-100 %), WiFi / Bluetooth rows built;
  status page; NTP left to the image (S48sntp / S49ntp)
- PWR: display off, quit, power off
- CI-V as IC-705 on the DEV USB-C (ttyS2; 19200 is the port's limit: 9600 / 19200 work,
  38400 and up do not, checked 2026-10-25 with the divisor written), wfview:
  frequency, mode, filters, gains, power, ATU, tune, meters, scope, band buttons (1A 01)
- CAT on a pseudo-terminal: /tmp/x6100-civ (since 2026-10-31 always served next to the DEV
  port, `catpty off` turns it off), served over the LAN with socat
  (TCP 4532, one client) to a virtual port on the PC; wfview works through it (2026-10-26)
- memory channels (V/M), `memr` list; console with own line editing
- liquid-dsp v1.8.3 static build, `x6100_liquid` runs on the radio
- CW keyer (KEY short key type, KEY long panel; registers 33 / 34; CI-V 14 09 / 0C / 0F):
  pitch 300-900 Hz (600 out of the box), sidetone 0-100 % over the full register; key
  types straight / paddle (dot left) / reversed work (polarity fixed 2026-10-25);
  iambic A and B both verified (B out of the box)
- repeater duplex (AGC long panel): AUTO -100 kHz in NFM on 29.620-29.680 MHz, manual
  DUP- / DUP+ (also in SSB), console status line; PTT key and front (hand) mic; no CTCSS
- battery charge / external supply: percentage and CHARGING plausible (info line, status
  page, console)
- TX readings folded into the console status line
- WiFi: connecting to a saved network from the GEN panel
- 60 m channel mode on the MFK (FST: CH)
- band keys with GEN in the band order at its frequency (GEN 5450 kHz: 60m, GEN, 40m;
  2026-11-02)
- wfview memory window with X6100.rig: all channels read, with names and the split TX
  side (2026-11-02, after the 1A 00 group and Memory Contents string fixes)
- ATU key on: the toast with the tuner memory in use (2026-11-02)
- Bluetooth state (GEN row, state `bt`) applied at start: off after a reboot (2026-11-03)
- LAN indicator with wfview over the network; CAT blank with only wfserver; battery
  CHARGING below 100 % (2026-11-04)
- PRE key short = ATT, long = PRE (2026-11-04)
- birdie scans: repeatable from 16 dB, the same with display off, battery, no USB, WiFi
  and BT off (2026-11-06 / 07); the WiFi symbol (2026-11-07)
- bbreset: the baseband resets over its GPIO line and comes back (2026-11-05, on a
  healthy baseband; on a real hang 2026-11-07: BASEBAND NOT RESPONDING, bbreset, back)
- portrait layout (rotation 180, GEN row and command line, auto lock, frame rate) and the
  console help (2026-11-05)
- tuning range: LW 198 kHz received (MW bleeds through at 77.5 kHz), RX and TX at 75 MHz
  (2026-11-04)
- scope frequency scale with the IQ 100 kHz wide: the carrier on the dial line with the IF
  shift at 10, 20 and 40 kHz (2026-11-03)
- TX frequency on the display while keyed with a duplex shift (AUTO, DUP- / DUP+; PTT
  key, mic PTT, tune), with split (TX VFO), without XIT (as Icom; console shows the
  real TX frequency), DUPLEX OFF stays on RX; the scope stays on RX
- tuner memories per frequency (nearest within 0.5 % of the TX frequency): relays click
  when the VFO crosses into another memory with the tuner in, none with it out
- state saved right after every tune: the new atumem is on disk while x6100_trx runs
  (stored at the TX frequency, e.g. 29530000 for a tune on 29.630 with AUTO duplex)
- radio test of 2026-10-27 evening (after v0.13.0):
  - TX timeout: PTT key TX drops; hand mic TX: TX enable off stops it at once, stays off
    with the mic PTT held, a key ends the block; TOT kept over a restart; the note on the
    scope clears after 10 s
  - lost I2C writes: no i2c lines on PTT / CAT / tune / split un-keys, band changes or
    the hand mic (no false stuck-TX watch)
  - TX meter choice (F4) kept over a restart
  - F1 short cycles CENTER -> SCROLL-C -> FIX -> SCROLL-F; GEN band on the band keys
    with its own frequency and mode
  - messages: CW message in CW mode at zero beat on the IC-7851, clean keying, ALC fine
    at -10 dBFS; MSG long repeats every 10 s with the countdown; any key and the PTT key
    stop it
- radio test of 2026-10-31 (after v0.15.0):
  - clock: grey when the time is known, amber when not; console `time` sets it
  - hand mic PTT with split: TX follows the split shown
  - wfserver: about 33 % of the CPU (1.3 of 4 cores), x6100_trx 13 %, 52 % idle at
    1008 MHz; no dropouts, no errors in its log. GEN row WFSERVER: off works; wfview
    sometimes needs up to three connects (a wfview reconnect matter, for the wfview
    project). Screenshot in the README
  - SCROLL-F: pages by the window width, the scope there at start; FIX: SCOPE OUT OF
    RANGE; TX in FIX / SCROLL-F on the dial frequency; edge panel; negative IF shift
  - Bluetooth headset (Sony WH-1000XM2): with WiFi connected the scan finds nothing
    (rtl8723bu coexistence); paired with WiFi briefly off, then A2DP plays the RX audio
    (IU1WXY's btaudio-ctl loopback) with WiFi on. No headset mic: HFP with the native
    pulseaudio backend sets up eSCO and a source, but no samples arrive, neither mSBC
    (16 kHz) nor CVSD (8 kHz) (scripts/x6100_bt_hfp_test.sh): RADE TX stays on the PC
  - Bluetooth headset: connect / disconnect on the GEN row BT DEVICE and autoconnect
    (`btauto`: after Bluetooth off / on, the headset off / on, a restart) work
  - CI-V on the DEV port next to the pty: rigctl (IC-705 model 3085, 19200, civaddr 61)
    on the USB cable sets and reads the frequency while wfview runs over wfserver
  - memory mode (V/M key and wfview's V/M): to M1 and back to the VFO as it was
  - CI-V transceive of levels and switches: wfview follows NR / NB set on the radio
- radio test of 2026-11-01:
  - HOLD from wfview freezes the radio's scope and waterfall, the meters run on
  - audio scope with wfview connected: AUDIO SCOPE: CODEC BUSY, no freeze
  - SWR scan: the frequency readout follows the scan step
  - lost I2C writes: taken care of (no false stuck-TX lines since 2026-10-27; the power
    cut on a TX stuck after a write error stays in the code, it cannot be provoked)
  - long run (2026-11-02): about 24 h untouched with wfserver / wfview connected, no
    crash or hang; five I2C NAKs in that day, each recovered by the resend (once after
    a second round, 0.0 s), no dropped or stuck TX; a tune on 60 m in between
  - start: "calibration invalid" and no start until a reboot (seen once); now retried
    10 times over 5 s, and refused while another program drives the baseband (to see)

Built, not yet tried on the radio (2026-10-25 .. 28):

- TX panel (F4 long): mic select and gains, compressor, VOX, monitor, squelch; state,
  console, CI-V 14 03 / 0B / 0E / 15-17 and 16 44-46
- birdies: scan (GEN BIRDIE SCAN / `birdiescan`), birdies.conf, yellow ticks on the
  scope, automatic notch in USB / LSB / AM (BIRDIE NOTCH, off for now); host simulation
  of 80 m finds the IU1WXY reference list within 3 Hz
- AM receive offset: 100 Hz above the dial (500 until 2026-10-29: a tone at the offset on weak
  stations; lower than 50 distorts) (AGC long row AM OFFSET, `am_offset`), filter:
  upper edge at the FIL width, lower edge 2 x offset inside (2026-10-29; before, opened
  by the offset on both sides let an adjacent carrier 5 kHz up whistle at FIL 4.5 kHz)
  (MW test with RIT: 20 Hz already better, 500 Hz clean); the RF scope
  maps the IQ around the real receive frequency (RIT and the AM offset no longer shift it)
- CI-V scope: SCROLL-C sends its edges (the wfview waterfall froze in SCROLL-C)
- band edges on the RF scope from the region table (red bar outside the allocations,
  dashed line at each edge)
- fixed edges, IC-705 style: 4 per range on the 12 IC-705 ranges, at most 96 kHz; F2 in
  FIX / SCROLL-F picks one, F2 long stores the window round the VFO; state, console
  `edge` / `fixedge`, CI-V 27 16 / 27 1E (host tests pass)
- scope panel (F1 long), IC-7851 style: mode, center type, REF LEVEL, VBW, averaging,
  waveform type, max hold off / decay / 10 s / on, colours of fill / line / max hold
  (R, G, B), waterfall on / off, speed, size and peak level, scope during TX; the audio
  scope with AF rows of its own (AF REF LEVEL, waveform, averaging, max hold, colours;
  copied from the RF rows on the first start); state file, console, CI-V 27 1B / 1C / 1D
- scope trace one FFT bin off (187.5 Hz): the mirrored bin is n - i (host simulation
  with tones on exact bins); fixed 2026-10-27, to see on the radio (zero-beat carrier on
  the VFO line)
- messages, the rest: CI-V 17 (send CW from a logger, text added while sending, 17 FF
  stops), voice WAV messages (48 kHz 16 bit, codec TX in the mode in use)
- SWR scan (APP): the baseband's own scan carrier (register 12 swrscan 0x10, AM, 5 W, no
  PTT, as R1CBU's x6100_gui), 41 points over the band segment, curve on the scope
- wfview rig file for the X6100: `contrib/wfview/X6100.rig` from the IC-705 one by
  `mkrig.sh`; `civaddr 61` makes x6100_trx an X6100 on address 61 (default stays A4 /
  IC-705); 19 00 answered to a broadcast. The Icom way: all IC-705 commands and polls in
  the file, NG where we lack the function; 1A 00 in the full IC-705 layout (A + B side,
  B = split TX side, name at 100) (host tests pass)
- CI-V memories (08 select / tune, 09 write, 0A to VFO, 0B clear, 1A 00 contents) and the
  transceive switch 1A 05 0131; host tests and a pty test pass
- GEN CI-V ADDRESS row (IC-705 A4 / X6100 61, at once, state)
- TX audio input, Icom DATA OFF MOD / DATA MOD (GEN rows, `modin`, CI-V 1A 05 0118 /
  0119): MIC or USB; on USB the PTT key and CAT PTT key with codec TX (the PTT bit stays
  off), so audio played into ALSA card 0 is the modulation; the codec mixer is routed
  once when either is USB. Default MIC / USB as an Icom (host tests pass)
- wfserver for the R16: `contrib/wfserver/build.sh` cross-builds wfview's wfserver (Qt
  5.15 from Ubuntu 24.04 armhf) into a self-contained bundle for /opt/wfserver (own
  libraries and glibc loader, ALSA config, X6100.rig); starts under qemu-user, loads
  the ini and all rig files. Setup in `contrib/wfserver/README.md`

## Open items to check on the radio

1. Tuner memories: SWR when keying on a recalled memory (saved and back after a restart:
   verified).
2. Battery low notes at 20 / 10 % (on battery only).
3. GEN WiFi / Bluetooth rows: WiFi / Bluetooth on / off, pair a headset (may need a
   bluez agent; see S39btpairings), panel stutter from polling.
4. wfview over CAT: keyer levels. VFO A / B, split, RIT / XIT, duplex DUP- / DUP+ and ATT /
   PRE work (with the IC-705 file wfview offered two PRE values, PREAMP 1 / 2: check
   with X6100.rig, which has off / on only, item 11).
5. Repeater duplex, the rest: CAT PTT, mem 22 (AUTO) and a memory with dup- 100, state
   after a restart, split over duplex, MFK hold resets, panel layout. Scope TX line:
   only when in view (by design).
6. TX panel: each row audible / visible on TX (mic gain on ALC, compressor, VOX keys
   and drops with the delay, anti-VOX against the speaker, monitor heard while keyed,
   squelch closes in FM); the gain ranges (0-50, 0-100) against the stock UI.
7. Birdies: 80 m scan against the IU1WXY list (TODO), tick on the scope line, the
   notch on 3837.014 (LSB, dial 3838.000: 986 Hz), PRE / ATT.
8. AM offset: MW station tuned exactly, sound as with RIT +500; AGC long row AM OFFSET
   (20 / 200 / 500 Hz, hold = 500, panel scrolls to row 6); signals on the RF scope
   at the right place in AM and with RIT on; wfview SCROLL-C waterfall runs.
9. wfview with CI-V memories: read works (X6100.rig, 2026-11-02); still write, recall,
   clear with `catmem rw`, NG for both with `catmem ro` (the default), and the IC-705
   file on A4 once the Memory Contents string is fixed there (patch made); and with
   transceive off (mouse-wheel tuning without jumps?).
10. Fixed edges: F2 / F2 long in FIX and SCROLL-F, the label, a new band moves the window,
    the band edge markers on 40 / 20 m, edges after a restart; wfview fixed edge window
    (27 1E set / read), a 200 kHz edge from wfview is cut to 96 kHz.
11. wfview with X6100.rig: `civaddr 61`, the rig file in wfview, connect on 61 and on
    auto; NG answers do not upset it; scope, fixed edges, memories with names and a
    split TX side (also with the IC-705 file on A4), transceive; PRE shows off / on only.
12. TX timeout with CAT PTT (test 4.2).
13. Scope panel: each row on the radio (REF LEVEL in FIX, VBW, averaging, waveform,
    colours, max hold, waterfall off / speed / size / peak level, center type, scope
    during TX off), the AF rows, values back after a restart; a zero-beat carrier on the
    VFO line (bin fix).
14. Messages, the rest: CI-V 17 from a logger (5.5), a voice WAV in USB, LSB, AM and NFM
    (5.6, 5.7), a 44.1 kHz file refused (5.8).
15. SWR scan: on a dummy load (flat 1.0-1.2) and on an antenna, against the stock UI's
    SWR scan; the carrier (AM, 5 W, swrscan flag) and the curve.
16. GEN CI-V ADDRESS row: switch with wfview connected, kept after a restart.
17. wfserver on the radio: install the bundle, `--setup`, wfview over LAN (control,
    scope, RX audio, TX audio with DATA MOD USB in USB-D and DATA OFF MOD USB in USB);
    CPU load, audio dropouts; the audio scope is blocked while wfserver holds the codec.
    Autostart: `x6100_ui.sh stop`, then x6100_trx with cat pty: wfserver comes up;
    restart x6100_trx: wfserver restarts on the new pty; `x6100_ui.sh start` stops it.
    2026-10-28 first run: deploy, `--setup`, wfview over LAN connects; RX audio, VFO A / B,
    meters and (with WaterfallFormat 0) the scope work on address 61. Found on the way:
    SerialPortRadio must be /tmp/x6100-civ (not auto), WaterfallFormat 1 loses the
    scope, `wfserver off` / `on` lost the audio (fixed: stop waits for wfserver). Open:
    TX audio, CPU load, dropouts, the audio after the fix, why combined mode fails.
    2026-10-29: TX audio from wfview works (USB-D, DATA MOD USB: CAT PTT keys codec TX,
    PC audio heard on the IC-7851); tuner in / out and tune cycle from wfview work.
    Band buttons incl. GEN (code 15, added today), split and RIT from wfview work. Twin
    PBT (14 07 / 08) from wfview works in USB (2026-10-29: passband and FIL label width
    follow). AM PBT Icom style built 2026-10-29 (shift = receive offset, symmetric
    narrowing, carrier kept inside): to check; not in FM. Filter panel (F5 long) has a
    PBT box: MFK push to it, turn shifts both 50 Hz, hold = PBT CLR; edges show the
    passband after PBT (host render checked; to check on the radio).
    AM tone off the carrier (v0.13.0 too): the zero-IF DC / LO spike (S3-4 on the scope)
    beating with the carrier. 2026-10-30: AM snaps to the channel raster on the mode
    keys, and AM uses the baseband IF shift (register 35, ifshift 10000; AM offset then
    0): verified (spike 10 kHz left, carrier on the receive line; the scope bridges
    the spike); the tone off the carrier is gone. Shift in all modes, kept in TX: the
    baseband transmits on the dial frequency (CW on 7.030 verified), the TX scope on the
    TX line, CW keying clean, split (VFO B) and hand mic PTT work, also together (the
    hand mic TX follows the split shown, 2026-10-31). VOX: not on BASE
    1.1.9 (IU1WXY neither, same register 22); the TX panel shows VOX N/A.
    Open: CPU load, dropouts, why combined scope mode fails.
18. RADE in x6100_trx: the codec has one input and one output to the baseband, both
    switched by register 12 bit 0x8 (play mode). RX listening locally has no known path
    (decoding needs the RX audio in the capture, 0x8 off; the speaker plays Linux audio
    only with 0x8 on). TX depends on two tests (x6100_trx stopped, dummy load):
    E1 mic into Linux: `x6100_audio 14236000 usb 10 /tmp/e1.wav --play-mode --mic int`
    (then --mic hand, and each again with --micgain 0 as the stock UI records), speak into
    the mic: does the RMS follow the voice (and the WAV hold it)?
    E2 modulation in play mode: `x6100_tx 14236000 codec 5 1 1000 -30 --play-mode`: does
    the tone go out (second receiver, power / ALC), or to the speaker?
    Both yes: RADE TX from the built-in mic works (mic -> capture -> encode -> codec TX).
    Result 2026-10-29: E1 no. With 0x8 the capture stays flat (-37 dBFS at boost +24, -46
    at boost 0) whatever is said into either mic, gains 30 / 20 or 0; RX audio without 0x8
    -22.5. No mic and no speaker path for Linux: RADE inside x6100_trx is not possible with
    the known controls (E2 moot). RADE goes through the PC: wfview / wfserver + FreeDV,
    TX audio via DATA MOD USB (item 17).
    E1b, the other codec inputs (Mic1 carries the baseband RX audio): `x6100_mixer list`
    (which capture switches the codec has), then `x6100_audio 14236000 usb 10
    /tmp/e1b.wav --input mic2|line|mixer|aif2 [--play-mode]`, speaking into the hand mic.
    The list (2026-10-29): 41 controls; Mic2, Line In and the mixer exist; AIF2 (the second
    I2S interface) is muted and unrouted in the image, never listened to.
    E1b result: no input follows the voice (Mic2 -49.8, Line In -61.7 dBFS, steady tones;
    mixer and AIF2 deliver nothing). The mics go to the baseband only.
    E3 (2026-10-29): yes. Keyed with the PTT key (monitor on, level 70), the audio scope
    shows the mic, internal and hand: while keyed, the codec capture carries the monitor.
    E4, keyed but no RF (TX enable off, as the TOT lock): `x6100_tx 14200000 micrec 10
    /tmp/e4.wav` (no RF), `--rf` (with RF, compare), `--monilvl 0` (is it the monitor?).
    If E4 is yes: RADE store-and-forward (PTT: record the mic, no RF; release: send the
    over as RADE via codec TX), receive on the PC.
    E4a (2026-10-29): no. With TX enable off the baseband does not key (tx=0): the capture
    is the RX audio (-21.5 dBFS steady, SSB RX filter edge at 3 kHz), no monitor. The mic
    reaches Linux only while really transmitting. Open: E4b (--rf, the bandwidth of the
    monitor) and E4d (--rf --micgain 0: SSB sends nothing without mic audio; does the
    monitor tap before the gain?).
    E4b / E4d (2026-10-29): keyed with RF the IC-7851 heard the mic, also with both mic
    gains at 0 (checked in x6100_trx, TX panel): gain 0 is a minimum, not a mute. The
    capture while keyed was not RX audio (energy 100-800 Hz, no 3 kHz edge): the monitor.
    Result: the mic reaches Linux only while it is being transmitted. RADE inside the
    radio is not possible (store-and-forward would send each over in analog first); RADE
    runs on the PC (wfview / wfserver + FreeDV, TX audio via DATA MOD USB, item 17).
    x6100_tx micrec: its power / ALC columns read 0.0 W / 100 while transmitting (wrong:
    the flow telemetry is not read in time while the loop waits for audio); see TODO.

19. (done) ATU key on: the toast with the tuner memory in use (kHz, L, C, S), or ATU ON: NO
    MEMORY away from any memory: verified 2026-11-02.

20. CI-V 28 00 (voice TX) from hamlib: `\send_voice_mem 1` in USB, `\stop_voice_mem`.
21. Clock from CAT: wfview Set Clock with the clock amber (no WiFi after a cold start),
    Use UTC on and off; with NTP synced NG. Does the IU1WXY image mark the clock synced
    without network (then `cattime on`)?
22. AGC SLOW / FAST / HANG audible; LINE IN with wfserver TX audio (DATA MOD USB).
23. (done) Battery: flow bit 4 is not a charging flag on BASE 1.1.9; CHARGING below 100 %.
24. Birdie scan again (the old list was found with the 96 kHz scale).
25. Hand mic keys: log the flow `hkey` while pressing F1 / F2 (stock HANDLE F1 / F2).
26. (done) LAN / CAT indicators: LAN with wfview over the network and CAT with a client
    on the DEV port verified 2026-11-04 / 2026-11-06.

27. 4 m: the band key and the X6100.rig 4m button in wfview work (2026-11-04); still
    receive on 70.0-70.5 MHz; TX only after a spectrum
    check (above the 6 m low-pass filters).
28. FST cycle 10 / 100 / 1k / 5k / 10k / 100k. (AGC AUTO: by mode in the baseband, our time
    constants do not change it, 2026-11-04.)
29. Region uk: add the UK 60 m segments (Ofcom licence terms).

30. (done) Portrait: rotation 180, scope and waterfall, the GEN row and the command line,
    the auto lock, the frame rate, and landscape while a panel is open (portrait again
    when it closes or times out) verified 2026-11-05.
31. (done 2026-11-07) A real baseband hang: BASEBAND NOT RESPONDING, `bbreset` brought it
    back. The red box then scrolled down with the new waterfall lines: the waterfall is
    now cleared when the baseband answers again. What ran before the hang: not noted.

32. (done) VOL knob: VOL / SQL / RFG switching, the fall-back to VOL after 10 s, mute (also
    locked) and the portrait footer verified 2026-11-05. Locked, the knob does VOL and
    SQL (VOL long switches between them; RF gain stays locked), verified 2026-11-05.

33. (done) Network line at the start: address and ports right, verified 2026-11-06.

34. OpenX6X00 as the base (2026-11-07): the first start (calibration, CAT, network, the
    ntp line: no S48sntp / S49ntp, x6100_trx syncs itself), the codec next to PulseAudio
    (F3 audio scope, a voice message). Verified: the boot (the GUI first via S95gui, then
    S96x6100_trx switches to x6100_trx), PWR 1.5-4 s (quit) brings the GUI back, PWR held
    4 s powers the radio off without the GUI (the marker /tmp/x6100_trx.poweroff).
35. Faster VFO tuning and the 3D waterfall (2026-11-07). Verified: VFO SPEED (x2 / x5 /
    x10 from 12 / 25 / 45 detents per second, the thresholds right for the knob), the 3D
    waterfall works. Still to check: top for the CPU with 3D at speed FAST, 3D in
    portrait and with F3 long; a photo for the README.
36. Panels as a radio menu (2026-11-07; first test: better for setting things): in GEN, KEY, scope, TX, RIT / AGC, DSP, filter
    and edge MFK turn selects the row, push switches an on / off row or starts editing
    (amber frame, MFK adjusts), push again ends it; hold default as before. To check:
    each panel, a toggle row (WATERFALL 3D, WIFI, RIT), an edit row (WF PEAK LEVEL, CAT,
    RIT offset), the filter in AM / FM (rows skipped), the edge panel, an edit left open
    when the panel closes (next time not editing).
37. Give-away cleanup (2026-11-07): scripts/x6100_giveaway.sh (busybox sh) removes what
    is personal or this radio's own (x6100_trx state / conf / birdies / memories /
    messages / voice, wfserver.ini, WiFi networks, BT pairings, authorized_keys,
    known_hosts, history; -k host keys, -l logs), lists and asks first. Tested on the
    PC (dash and busybox sh, a WiFi file with spaces). -n on the radio: ok (2026-11-07). To check: a run
    after a backup; with -k that ssh comes back with new host keys; the
    OpenX6X00 GUI settings (callsign) still by hand.
38. Squelch (2026-11-07): the baseband's threshold (21 [15:8]) did nothing in NFM; now
    x6100_trx's own S-meter squelch in every mode: SQL = the position on the S bar (40
    about S6, 60 S9), muted below it (opens at once, closes after 0.3 s), a marker on
    the bar and the arc meter (amber closed, green open), CI-V 15 01 reports it.
    Verified 2026-11-07: NFM squelch and the markers. Still to check: SSB, wfview's
    squelch status.
39. TX audio source on the arc meter (2026-11-07; the internal mic was silent: TX panel
    MIC on HAND): while transmitting, top left of the dial MIC INT / AUTO / HAND (red),
    USB, CW, MSG, TUNE, landscape and portrait. To check: PTT key with MIC AUTO and
    HAND, a DATA mode with USB, CW, a message. OOB now also in TX (under the source) and
    in portrait: verified 2026-11-07.
40. LAN as TX audio input (2026-11-07): GEN DATA OFF MOD / DATA MOD MIC / USB / LAN;
    LAN: CAT PTT (wfview over wfserver) sends the codec (network audio), the PTT key and
    the hand mic the mic, so local and remote work without switching. CI-V 1A 05 0118 /
    0119: 03 = LAN (IC-705 WLAN), X6100.rig has LAN as third input (mkrig.sh). The arc
    meter shows LAN or the mic. To check: wfview voice TX in USB with LAN (PC audio out,
    LAN on the meter), then the PTT key (mic); wfview's input menu shows LAN and sets it (Data Off, not Data 1).
    2026-11-07: WLAN came out as 00 (MIC): wfserver on the radio builds the CI-V from its
    own X6100.rig (old, no WLAN); build.sh deploy now updates that copy too. The input
    is now named LAN in X6100.rig. Verified 2026-11-07: wfview Data Off = LAN, voice TX
    from wfview works, LAN on the meter; the hand mic on LAN sends the mic. First come,
    first served: a LAN TX stays LAN while the hand mic PTT is pressed, a hand mic TX
    stays the mic while wfview keys. A wfview reconnect sends 18 03 / 19 03: LAN stays
    (the earlier 18 00 at connect was wfview's MIC choice then). Done.
41. UK 60 m and the tune line (2026-11-07): region uk has the 11 UK 60 m segments (TX
    check, OOB, FST CH through their lower edges; regions now hold up to 24 segments).
    Tune line: the VFO frequency as a red line through the waterfall while tuning, 10 s
    after the last change (pixels under it restored each frame: no trace left, tested on
    the PC). To check: region uk on 60 m (TX in / between segments, CH), the tune line in
    CENTER and SCROLL modes, with split / RIT, in portrait, with F3 long. 2026-11-07: in
    3D it seemed to scroll away: that was the 3D cursor, 3D had no tune line; now the
    tune line runs across the 3D floor too, and on up to the scope (verified, then
    lengthened). Scope markers M / S / T as the IC-7851 (verified); dashed lines in solid
    colour (half transparent was too faint), the gaps show the signal. Squelch from
    wfview: the squelch muted the speaker but not wfview (the codec capture is before
    the RX volume); Mic1 capture off did not do it (wfview still open); now the digital
    AIF1 ADC capture switch goes off while closed: wfview silent, verified. SQL both ways verified:
    wfview's SQ slider moves the radio's marker, the radio's SQL moves wfview's slider
    (2026-11-07).
42. bbreset without a console (2026-11-07; started at boot there is no console): MFK push
    while BASEBAND NOT RESPONDING shows does the bbreset (the box says so), and the
    command pipe /tmp/x6100_trx.cmd takes console lines over ssh (`printf 'bbreset\n' >
    /tmp/x6100_trx.cmd`), replies in /tmp/x6100_trx.log; bbreset also while locked. The
    waterfall is cleared when the baseband answers again. The pipe verified 2026-11-07
    (vol 30) and bbreset by pipe (2026-11-07). MFK push on a real hang verified 2026-11-09:
    the baseband came back, the box went (the waterfall cleared). Done.
43. SQL push (2026-11-07): with the VOL knob on SQL (VOL long) a push sets the squelch just
    above the noise now (the highest bar position of the last second, + 2; toast SQL nn);
    on VOL it still mutes. Verified 2026-11-07.
44. Screenshot (2026-11-07): `shot` (console, command pipe) or LOCK long writes the screen
    as seen as a PNG to /tmp/x6100_shot_<UTC>.png (uncompressed, no zlib; tested on the
    PC: identical to the canvas, landscape and portrait). LOCK short now acts on release.
    Verified 2026-11-07: a real screenshot from the radio (GEN 5.450, A B T markers).
45. Markers as the IC-7851 MARKER key (2026-11-07, from photos of it): scope panel row
    MARKERS A / A B / A T / A B T (default A B T), `markers a|ab|at|abt`; tagged A = VFO A, B =
    VFO B (the IC-7851 M / S; before: the VFO in use and the other), T = TX; B and T dashed through the
    flat waterfall (no trace left, tested on the PC). No legend chips (the scope top is
    full). No T where TX is refused (outside the allocations without oob). To check:
    each MARKERS value, A/B swap (A stays on VFO A), split. Verified 2026-11-07: no T on
    GEN 5.450 without oob; nooob switches the band check on again at runtime. oob / nooob
    now saved in the state (the conf wins, --oob over both): both survive a restart
    (verified 2026-11-07).
46. Baseband hang log (2026-11-09): every hang appends a HANG line to
    /etc/x6100/bb_hangs.log (time, run time, frequency / mode / band, TX, wfview /
    wfserver / CAT, supply and battery, I2C retries) and a BACK line when the flow is back
    (how long, reset by bbreset from console / pipe / MFK push, or by itself). Tested on
    the PC; x6100_giveaway.sh removes it. To check: the lines at the next hang.
47. Remote head (2026-11-11 / 12, another session; handover 2026-11-12): `x6100_trx --remote
    <host> <udp port> <user> <password> [--rigs <dir>]` makes the X6100 a receive-only
    control head for a remote Icom (IC-7851) through wfserver or its LAN port; code in
    tools/x6100_remote.c / .h, libx6100_app core as the submodule third_party/libx6100_app
    (out/libx6100_core.a, -DX6100_REMOTE). The baseband only plays the audio (play mode,
    TX enable off, TX power 0). Verified on the radio 2026-11-11: frequency and VFO both
    ways, mode / filter, S meter, RX audio (16 kHz stream, SCHED_FIFO audio thread: no
    crackle), scope and waterfall from the 7851 (centre +- 50 kHz), the REMOTE RX note.
    UDP in the port names (48bad70). Open points: TODO, Remote TRX.
    Tested 2026-11-12: REMOTE RX stands, VFO / A-B both ways, S meter, audio clean,
    scope the same, PRE (PRE1), ATT (off / 12 dB), RF gain, NR, NB from the head work.
    Fixed then: CW-R from the head gave RTTY-R and the 7851's CW-R was not seen (wfview
    mode Num 6, not the CI-V 7); RF gain, NR, NB, ATT, PRE and AGC changed on the 7851 now
    come back to the head (AGC only once at connect: not in the IC-785x poll list).
    Later that day the scope and controls worked again (the earlier failing run: no CI-V
    ID from the 7851 for 10 s, not seen since). AGC head -> 7851: SLOW slow, FAST fast,
    AUTO mid, OFF stays mid (Icom AGC Status has FAST / MID / SLOW only). REMOTE RX was
    drawn over the status page and panels: no longer while one is open. Short notes over
    REMOTE RX come and go. CW / CW-R both ways verified. From the 7851 RF gain, NR, NB,
    ATT (18 dB seen) and PRE (PRE2 seen) arrive (log lines "remote: rig ..."); NR / NB
    and RF gain now polled by the head about once a second (the rig file: 10 s, NR / NB
    for both receivers into one field, which flips them). The ID is now also asked at the
    login address (0x8e): some runs had CI-V frames but no ID, so no rig file. To check:
    the rig file loads every time, RF gain on the head follows within a second, from
    the 7851.
    Start soon after the last session (2026-11-12): the 7851 does not answer its CI-V
    ID for about 90 s (its LAN indicator goes off in seconds, its CI-V frames do come;
    the core closes every stream as wfview does); it heals by itself in the same session.
    The scope note says REMOTE: WAIT FOR RIG meanwhile. To compare: wfview disconnect
    and reconnect at once, does it wait too?
    Once (2026-11-12, after many quick restarts): only white noise on the head's speaker,
    the stream running (no xruns, overruns climbing); a power cycle fixed it. Next time
    first: x6100_mixer list (playback / DAC / mixer routes) to compare.
48. CW decoder (2026-11-12): scope panel CW DECODER, `cwdec on|off`; in CW / CW-R the
    codec audio (as the F3 scope; codec busy: tried again every 10 s), Goertzel on the
    keyer PITCH in 8 ms blocks, noise floor and peak, dit length followed (5-50 WPM); the
    text and WPM at the foot of the RF scope, each word on the console / log. PC tests:
    6-35 WPM decode (first letter while locking), 45 WPM after a few letters, noise only
    nothing. On the band 2026-11-12: decodes (PA3ME, 14 WPM, S9+10: CQ TEST ... DE
    PA3ME), stray E / T while it locks on at the start. To do: that start, QSB, a second
    signal nearby. As a remote head (2026-11-12): fed from the stream (the audio thread's
    left channel through a small ring) at the rig's CW pitch (CW Pitch in the head's own
    poll): works (2026-11-12).
49. Remote TX through a dummy load (2026-11-14; `--remote-tx-dummy` with `--remote`): the
    X6100 keys itself at 0.1 W into a DUMMY LOAD on its antenna port, its monitor (the
    mic, processed) comes back on the codec capture and goes to the rig as TX audio; the
    rig keys 150 ms later over LAN (heartbeat 500 ms, rig time-out 180 s) and lets go
    first. Fixed on applying: codec busy left the X6100 keyed with the rig never keyed
    (now dropped, REMOTE TX: CODEC BUSY). Test plan (first both radios into dummy loads):
    a. Before: X6100 dummy on its antenna port; the 7851's DATA OFF MOD (SSB) on LAN, else
       it sends its own mic; wfserver off on the X6100 (the codec; automatic since 2026-11-14:
       held off while x6100_trx --remote runs); note oob in the state.
    b. Start with --remote-tx-dummy: the note reads REMOTE TRX and the rig's name (REMOTE TRX IC9700; was REMOTE, TX VIA DUMMY 0.1 W), also while we transmit (the TX LED says it); REMOTE TX only when another client keys the rig. Fixed 2026-11-14: the note was gone after PTT until a few more PTTs (PTT clears the note; only a link change set it again).
    c. PTT while REMOTE: WAIT FOR RIG: refused (REMOTE LINK).
    d. PTT held and tapped (latched): X6100 TX at 0.1 W, the 7851 keys ~150 ms later; its
       PO / ALC follow the voice. Mic gain (TX panel) for the 7851's ALC; listen for
       clipping (Mic1 boost +24 dB in SSB) on a second receiver.
    e. Release: the 7851 first, then the X6100; no tail of carrier.
    f. Link lost while keyed (WiFi off): TX dropped (REMOTE LINK), the rig released by the
       heartbeat within 0.5 s. Quit while keyed: rig first. kill -9 while keyed: the rig
       lets go (heartbeat); check the X6100 baseband is not left keyed.
    g. wfserver running, PTT: REMOTE TX: CODEC BUSY, nothing keyed.
    h. SQL above the noise: the TX audio still goes. USB, LSB, AM, FM; CW (not meant for
       it: see what happens). Hand mic PTT: nothing should key (TX enable off unkeyed).
    i. Hold over 180 s: the rig's time-out; the X6100's TOT.
    j. Without --remote-tx-dummy: receive only as before, PTT refused (REMOTE RX).
    k. Speaker muted while keyed (added 2026-11-14): no monitor on the X6100 speaker, no
       feedback with the internal mic, and the TX audio to the rig still there (the
       capture sits before the RX volume: confirmed 2026-11-14, n); the RX audio back after release.
    l. Under the TX box (added 2026-11-14, after "5W shown"): the rig's RF power setting
       in percent (Icom 0-255, polled by the rig file), -- until known; changing it on
       the 7851 changes it here within a few seconds. Not the X6100's 5.0 W.
    m. Hand mic PTT (2026-11-14): does not key, the PTT key on top does. Logged: the
       baseband reports nothing for it with TX enable off (flow TX flag and hand mic key
       code stay 0), so it cannot be a PTT source here; the log is removed again. The
       hand mic as microphone works (meter follows) when keyed with the PTT key.
    n. No audio at the 7851 (2026-11-14: it keys, DATA OFF MOD LAN, its MONI silent; the
       0 % under the TX box with 200 W set). Logged now: while keyed, once a second
       `remote TX: capture .. dBFS, sent .. packets ..` (the capture level here and what
       the session sent), and `remote: rig RF power N (0-255)` on every change (RF Power
       added to our own poll). Console `notxdmute` keeps the speaker on while keyed:
       does the monitor (and so the TX audio) come back without the mute (k)? Raise VOL
       for it (the monitor may follow it); hand mic, against feedback.
       Result 2026-11-14: the capture carried the monitor (-19 to -33 dBFS), about 100
       packets a second went out, but every block was silent (peak -120 dBFS): the
       session's TX gain (profile mic_gain) was left at 0 by the memset. Fixed: 100 %.
       The capture level was the same with notxdmute: the mute (k) does not touch the
       TX audio, so it stays on (k confirmed). RF power: right after RF Power was added
       to our poll. To test again: the 7851 hears the voice (d).
    o. TX audio quality (2026-11-14: it arrives, but noisy and hardly understandable;
       the capture sits at about -33 dBFS without speech, the voice peaks about -20: some
       13 dB above the noise). Console, live while keyed: `txdboost 0` first (Mic1 +24 dB
       overdrives the codec input on AM, maybe on the monitor too), then `txdmoni` up
       (voice above a fixed noise), `txdgain` for the level at the rig (its ALC). Compare
       the capture level without speech and the voice peaks in the `remote TX:` line, and
       how the 7851 sounds. Open as well: the TX stream is LPCM 48 kHz (about 770 kbit/s
       over the internet); choppy rather than noisy would point there (16 kHz as RX).
       Result 2026-11-14: the earlier tests ran on the internal mic (MIC AUTO: the hand
       mic only with its own PTT, which cannot key here; now AUTO acts as HAND in this
       mode). Hand mic: txdboost -1 / 1 no difference; txdmoni 100 the best voice over
       the crackle; txdgain above 1-3 % overdrives the 7851 (LAN input 100 %; at 50 %
       and txdgain 3 about 150 W PEP). Still a crackling noise under the voice. Some
       30 dB more level than the -20 dBFS peaks suggest: the stream format (codec, rate)
       is now in the log line; console txdrec records what is sent (/tmp/x6100_txd.wav):
       crackle in the recording is the monitor / capture side, clean is the way to the rig.
       Recordings 2026-11-14, mic unplugged, no speech: txdrec (X6100, -51 dBFS) and the
       7851's own (16 kHz, -43.5 dBFS): the same noise at both ends, the same spectrum
       (strongest 50-150 Hz, falling to -25 dB at 3 kHz), the same pops (about 12 a
       second at random intervals, not on the capture's 1024-frame or the 20 ms block
       boundaries). No gaps, no clicks, no pitch shift: the way to the rig is clean; the
       crackle is made in the X6100's analog path (monitor, baseband audio out or codec
       input). Next: txdmoni 0 with txdrec (gone: the monitor / TX chain; still there:
       the audio out / codec input); the X6100 compressor off.
       txdmoni 0 (and boost 0), mic unplugged: the same noise and pops (-51 dBFS, about
       15 a second): not the monitor; they are on the baseband's audio out to the codec
       or in the codec input. Next: the voice far above that floor before the codec
       (the TX panel LINE OUT level, moni 100), else a noise gate on our side.
       TX stream since 2026-11-14: 16 kHz (was 48 kHz) as RX; the core resamples.
       LINE OUT 10-36: no difference heard. So the TX audio is cleaned before it is sent:
       band-pass 300-2700 Hz (on recordings: noise -10 dB, pop peaks -8..9 dB, the voice
       band untouched) and a gate at -40 dBFS after the filter, 20 dB down, hold 250 ms
       (the code run on the no-mic recording: -51 to -87 dBFS without speech, a 1 kHz
       tone at -23 dBFS passed unchanged, the pops never opened it). Console txdbp
       (toggle), txdgate N (0 off). To hear on the 7851; txdgain 3-5 at LAN input 50 %.
       First test with the gate (7851 in NFM): sent -80..-90 dBFS without speech, still
       crackle heard at the 7851: not in our stream any more. Open: the same with the
       7851 in SSB, and keyed from wfview (LAN, silent) or its own PTT without mic: the
       7851's own chain or RF into its audio?
       Correction (2026-11-14): it is ours (gone at txdgain 0; 7851 under 5 W, MONI; also
       in SSB and CW). The log showed only the last 20 ms block; the pops passed the gate
       at -20 dB, about -69 dBFS, and the 7851 takes our level some 30 dB hot (txdgain 100
       in that test). The gate now mutes (-60 dB; pauses -118 dBFS on the recording) and
       the log shows the loudest sample sent each second (after gain).
       Verified 2026-11-14: works. Pauses -133..-146 dBFS sent, the voice -44..-48 dBFS
       after txdgain 3, the 250 ms tail -70..-75. Defaults since: txdmoni 100, txdgain 3
       (the 7851, LAN input 50 %); the log line only with console txdlog.
    Blind spots: the monitor (level 70) also played on the X6100 speaker while keyed
    (now muted, k); CW is not handled;
    the hand mic PTT cannot key (m: not reported); a real antenna instead of the dummy radiates 0.1 W on
    the rig's frequency (with oob anywhere); the audio level path is fixed (TXD_MONI).

50. Remote rigs and switching (2026-11-14, after v0.17.16; not on the radio yet):
    `/etc/x6100/remote.conf` (mode 600 and root's, else no remote at all: unused at the
    start with a warning, and checked again at every switch to a rig: RIG: REMOTE.CONF
    NOT MODE 600; '#' a comment at the line start or after a blank, a '#' inside a
    password kept) lists up to 16 rigs:
    `<name> <host> <udp port> <user> <password> [txdummy] [txdgain=N] [txdgaindv=N]` (txdgaindv: DV, 2026-12-13)
    (docs/x6100_remote.conf.example). LOCAL and the rigs are switched at run time,
    without a restart: the RIG panel (GEN held 1.5 s; the status page at 0.6 s gives way
    to it) or console `rig <name>` / `rig local` (`rig` lists). The choice is in the
    state (`rig <name>`): the next start comes up as left; `--remote <name>` picks one
    at the start, `--remote <host> <port> <user> <password>` is a rig of its own
    (CMDLINE, not saved). LOCAL and each rig keep their own place (frequencies, modes,
    band memories, VFO B, AGC, ATT, PRE, RF gain, NR / NB, split, RIT / XIT, memory
    mode; the rigs' only while x6100_trx runs); the state file only ever holds
    LOCAL's. Settings (volume, keyer, mic, panels) are shared. The session opens in the
    loop: the codec busy (wfserver ending) is tried again once a second for 10 s, then
    LOCAL with REMOTE: CODEC BUSY. Not while transmitting. The panel shows no hosts.
    build.sh backup / restore / deploy carry remote.conf at mode 600 (no example
    installed); x6100_giveaway.sh removes it. Checked here: the parser (options, bad
    port, names), the switch LOCAL -> rig -> LOCAL -> rig (places, state view, marker,
    refused while keyed, unknown name), the panel rendered. Test plan:
    a. remote.conf with the 7851 (txdummy) and a second, made-up rig; chmod 644: the
       warning and LOCAL only; chmod 600: `rig` lists both.
    b. Start without --remote, state says local: LOCAL. GEN held: status page at 0.6 s,
       RIG panel at 1.5 s; GEN short and long otherwise as before.
    c. Panel: MFK to the 7851, push: REMOTE LINK, then REMOTE TRX; the panel shows
       CONNECTING, then LINK UP; wfserver goes (x6100_ui.sh status).
    d. Tune the 7851 elsewhere, switch to LOCAL: the X6100 back on its own band and
       frequency, local audio and scope, wfserver back; switch to the 7851 again: its
       frequency as left.
    e. Quit while on the 7851 and start again: comes up on the 7851; the state file
       holds LOCAL's frequency (grep band /etc/x6100/x6100_trx.state).
    f. Switch while keyed: refused (RIG: NOT WHILE TRANSMITTING).
    g. The made-up rig: REMOTE LINK, no session; what shows and how to get back (panel).
    h. --remote IC7851 and --remote local override the state; the long form shows as
       CMDLINE and is not saved.
    i. x6100_giveaway.sh -n lists remote.conf; build.sh backup saves it at mode 600.

51. Remote rigs past the X6100's range (2026-11-14, an IC-9700 on 145.5 MHz: the
    frequency ran into the TX box, the band stayed 20m, the scope kept the 20m edge,
    OOB red). Now: the frequency always eight digits as Icom shows it (145.500.00,
    1296.500.0; the same width as 74.000.000, measured: 396 of 480 px); the tuning
    range while remote 10 kHz - 1300 MHz (the rig refuses what it cannot do); the
    rig's frequency taken over with the band (and so the scope window); band names 2m,
    70cm, 23cm for the label; 2 m / 70 cm / 23 cm in every region's band plan (IARU;
    R2 144-148 / 420-450, UK 23 cm to 1325), so OOB and the TX check are right there;
    remote, the TX check is the rig's frequency against the band plan only. The
    baseband gets 14.200 MHz while the rig is past its range (RX or TX frequency): it
    keys there for --remote-tx-dummy (0.1 W into the dummy, the monitor as before);
    the TX line follows the rig. To test on the 9700: a. the frequency, band, scope at
    145.5 / 435 / 1296; b. the VFO knob tunes the 9700 (no jump to 75 MHz); c. no OOB
    on 2 m; d. TX via the dummy on 2 m: the 9700 hears the mic, the X6100 keys at
    14.200 (status line); e. back to LOCAL: the X6100's own range again.
    First test on the 9700 (2026-11-14): connects from the RIG panel; a 23 cm repeater
    with its shift works, RX and TX. Then fixed: 1298.375.000 was cut to 1298.375.0;
    now from 100 MHz the Hz digits are drawn small beside MHz.kHz (Icom style, bitmap
    font at scale 4, 3 when too wide; bottoms lined up; all digits kept; rendered: no
    overlap with the TX box). The band keys went to 70.500 and 160 m (the X6100's own
    list): remote, they now step through the rig's bands from its rig file (for the
    region; each band keeps its last frequency and mode while on that rig, a new one
    starts at the X6100's band memory of that name or the band's lower edge; NFM / AM
    kept). Checked with the real rig files: IC-9700 2m - 70cm - 23cm round, IC-785x
    2200m .. 6m and Gen. On the 9700 (2026-11-14): band keys verified; the small Hz
    digits look right, the scope follows the rig, no OOB on 2 m, back to LOCAL fine (a,
    b, c, e). Also connected: an IC-7760. Not tested yet: TX via the dummy (d), on the
    9700 and the 7760.

52. The rig's DATA OFF MOD set and restored (2026-11-14; not on the radio yet): TX via
    the dummy needs the rig's voice input on LAN, which left the rig's own mic off for
    local use after every session. Now for a txdummy rig, once its rig file is loaded:
    its Data Off Mod Input (the rig file's command, 1A 05 ..) is asked for (the answer
    picked out of the CI-V stream by its command bytes; the core keeps no value for
    it), set to the rig file's LAN input when it is not LAN already, and the old value
    is sent back when the head lets go (switch to LOCAL or another rig, quit). The set
    is a CI-V frame of our own (one BCD byte): the core does not encode values for that
    command. In all three rig files (IC-785x, IC-9700, IC-7760). Log lines: "DATA OFF
    MOD was MIC, now LAN", "DATA OFF MOD back to MIC"; no command / no LAN in the rig
    file or no answer: a note to set it by hand. A kill -9 or a crash leaves LAN on the
    rig. Test: a. the 7851 on MIC, switch to it: the log says MIC -> LAN, the rig's menu
    shows LAN, TX via the dummy works; b. switch to LOCAL: the menu shows MIC again,
    the 7851's own mic works; c. quit while on the 7851: MIC again; d. the rig already
    on LAN: left as it is, nothing put back; e. the same on the 9700 and the 7760.
    The menu check could not be done (2026-11-14): the head sent the scope mode and span
    again once a second whenever the rows had another width, and each send took the
    7851 back to its scope screen, so its menu closed. Now set after connecting (once
    the rig file is there) until a row of +- 50 kHz comes, at most 5 times 3 s apart,
    then left alone: a span or menu chosen on the rig stays (the rows are placed by
    their own edges, any span shows right).
    Verified on the 7851 (2026-11-14): the menu showed MIC turn into LAN on connecting
    and MIC again on exit (a, b). The 7851's screen still gets taken (focus changes)
    after the span fix: something else the head sends (found, below).
    The screen taken on all three rigs (7851, 9700, 7760): the core (libx6100_app)
    kept "Scope On/Off" (27 10 01) recurring for the whole session, several times a
    second, each one putting the rig back on its scope screen. wfview deletes it once
    scope data came (receiverwidget: queue->del(funcScopeOnOff, 0)); the core does so
    now too (libx6100_app 5eb8dd8, test_rig checks it and fails without). Pin updated.
    Verified (2026-11-14): the screen no longer jumps on the 7851, the 9700 and the 7760.
    The note names the rig (REMOTE TRX IC9700, verified); the screenshot with the RIG
    panel open works and its SCREENSHOT note now shows over the panel.
    Filter widths (2026-11-14): only FIL1-3 went between head and rig; the head showed
    its own widths (2.8 / 2.4 / 1.8 k) with the 7851 on 3.0 / 2.6 / 1.8 k. Now the rig's
    Filter Width is in our poll (about every 2 s) and asked at once after a mode or
    filter change (the old answer not used for 0.7 s); while remote the filter label and
    the passband on the scope use it (SSB / data from the same low edge, CW round the
    same centre, AM as the half width; FM as the head's: Icom's FM filters give no
    width). Setting a width from the head's filter panel still changes only the head's
    table (TODO). Verified on the 7760 (FIL1-3 3.0 / 2.6 / 1.8 k on rig and head); a FIL
    change first showed the head's own width (2.8, 2.4) until the rig's answer came:
    now each rig width seen is kept per mode group and FIL while on that rig, shown at
    once on a later change (only a first visit can still flash the table value);
    verified on the 7760 (2026-11-14).
    Tuner (2026-11-14): remote, the ATU key works on the rig's
    tuner, not the X6100's. Short: on / off (Tuner/ATU Status 0 / 1; only a change on
    the head goes out, at connect the head takes the rig's state; kept per rig like
    the place). Long: the rig tunes (Tuner/ATU Status 2, as wfview; TX rigs only,
    refused for a receive-only rig, and only where TX is allowed: band plan, link);
    TUNE in the indicator while the rig reports 2 (its tuner asked twice a second
    during a tune, also one started on the rig, else once a second). Test: ATU short on the head
    and on the rig both ways; ATU long on the 7851 / 7760: TUNE, the rig tunes, TUNE
    goes when done; on a receive-only rig: RIG TUNE REFUSED.
    Notes RIG TUNER OFF / RIG TUNER  ON / RIG    TUNING, one width. The app
    (libx6100_app) got its own ATU button: state in its text (ATU ?, ATU OFF, ATU ON
    green, TUNING amber), short in / out, long tune; verified on Android with the 7851.
    Later the same day: a TUNER key or tune on the rig itself showed late (the rig file
    polls the tuner Medium; Icom does not announce it): the app and x6100_trx now ask
    the tuner once a second, twice a second while the rig reports tuning.
    ATU speeds head <-> rig verified (2026-11-15).
    To test further: the label shows 3.00k / 2.60k / 1.80k on the 7851's FIL1-3,
    follows a width changed on the rig within about 2 s, and a FIL change at once.
    Also 2026-11-14: wfserver built from wfview v3 (main) works; the CW decoder holds
    up in a contest.

53. `build.sh dist` (2026-11-14): out/x6100_trx-<rev>.tar.gz for freshly flashed
    OpenX6X00 images: payload/ with the files at their places on the radio
    (/root/x6100_trx, x6100_ui.sh, x6100_giveaway.sh, the quick reference,
    /root/x6100_dist/ with the examples and post_install.sh, /etc/init.d/S96x6100_trx,
    /opt/wfserver with X6100.rig / X6200.rig when the bundle is built), install.sh
    (PC, bash: files and links only as one tar over ssh, owner root, then
    post_install.sh in the same session: one ssh connection) and README.md.
    post_install.sh (busybox): owners, modes, /etc/x6100 with the examples where a file
    is missing (existing settings kept), wfserver.ini likewise; never remote.conf, never
    the boot choice. Checked here with a stand-in binary and the wfserver bundle: 194
    files, x6100_trx.conf kept, the others seeded, modes right. Not yet on a real image
    (zig not here: the archive comes from build.sh dist on the build PC).
    On OpenX6X00 0.3.12 (2026-11-14, freshly flashed; files copied, settings restored):
    x6100_trx runs, boot trx works (S96x6100_trx after S95gui, as before; /etc/x6100 on
    the ext4 root survives reboots; the image's new S00adata / S04restore_backup_config
    do not touch it). A boot trx that seemed lost was x6100_trx boot trx typed for
    x6100_ui.sh boot trx: x6100_trx --help now names x6100_ui.sh.
    OpenX6X00 0.3.12 keeps /root/.ssh, the ssh host keys and the WiFi profiles in
    /mnt/backups/backup.tgz on the card's data partition (FAT, /dev/mmcblk0p3, kept when
    a new image is written) and restores them at every boot (S04restore_backup_config):
    why the ssh key still worked after dd of a new image (2026-11-14). For a radio
    without that backup (Jan's) the first login needs the password. x6100_giveaway.sh
    now removes that backup too: it brought the key and the WiFi passwords back.
    OpenX6X00 takes root with a key only (sshd_config: PasswordAuthentication no,
    PermitRootLogin prohibit-password): Jan's first ssh said Permission denied
    (publickey). The key goes in on the radio's web page http://<radio>/ssh ("Add a
    key"). The backup restore (S04restore_backup_config) runs only on a freshly
    written card (no ssh host keys yet) and takes only regular files under the WiFi,
    etc/ssh key and root/.ssh folders; backup() writes it anew at every shutdown.
    The dist README now starts with the key step; install.sh says what to do when ssh
    refuses.

54. The rig on / off from the head (2026-11-15; verified on the IC-7851, IC-7760 and IC-9700: on
    from standby): CI-V 18 01 / 18 00 to
    the address the rig gave at login, as a frame of our own (in standby the rig answers
    no ID, so no rig file and the core would refuse it). Power on sends a run of FE
    first to wake the rig's CPU, as wfview's powerOn (150 at 115200, 75 / 50 / 25 / 13 /
    7 at 57600 / 38400 / 19200 / 9600 / 4800); without it the 7851 stayed in standby.
    One function for all: session_power() in the libx6100_app core. Needs the rig's LAN
    kept alive in standby (its network setting for power on over LAN). Core: RIG panel, MFK held on
    the line of the rig in use: on at once, off after a second hold within 3 s (HOLD
    AGAIN: RIG OFF); the panel shows OFF after it; console rig on / rig off (no second
    ask). The state is ours (the rig reports none in standby): the last command, else on
    while the rig answers. Test: the 7851 off from the head (standby, link stays), on
    again (REMOTE: WAIT FOR, then the rig file, scope and audio come back).
    App (libx6100_app): a tap on the rig name at the top, Power on / Power off (off
    asks again); native console power on|off. Same function.
    A rig in standby kept the "reading radio state" overlay over the rig name: the
    overlay now has its own Power on button while no state comes.
    With it the app stayed on "switching on": the core's ID query went to all (00) and
    the 7851 left it unanswered; it now goes to the address from the login
    (libx6100_app session), as x6100_trx's own query did.
    Still "Radio Login OK!" with the rig in standby: no radio chosen, so no CI-V
    path and no Power on. The control stream now says why it waits (no radio list,
    busy without another client, more than one radio) instead of nothing.

55. The IC-7851 held a session some 90 s after a disconnect (2026-11-15; verified on the
    7851: reconnect without the wait): kill, then sleep 90 before a new start worked,
    less did not (wfview main
    the same). Seen meanwhile: LAN indication off, no scope, audio still heard: the
    7851 dropped control and CI-V and kept audio going, and the session counted any
    datagram as a live link. Changed in the libx6100_app core (x6100_trx and the app):
    a. Link loss per stream: control (once heard) or CI-V (once open) silent 15 s, or a
       disconnect from the rig on any stream; audio alone no longer keeps the link.
       Status "No control / CI-V from the radio" or "Radio closed the ... stream".
    b. Teardown with a wait: after the shutdown up to 1 s before the sockets close;
       the rig's retransmit requests (CI-V close, token remove) are answered, its
       pings too, the disconnect goes out 3 times on each stream (250 ms apart); ends
       early when the rig closes control.
    c. The token goes back whenever the login took (wfview: only with streams open),
       so a rig in standby (no streams) is released as well.
    Not helped: kill -9, or Android ending the process without onDestroy; the rig
    then times out on its own. Test: x6100_trx stop / start on the 7851 without the
    90 s wait; the same in the app (disconnect / connect); a cable pull: REMOTE lost
    within 15 s and back without the wait. Loopback test checks token remove, 3
    disconnects per stream and a rig-side close.
    Result on the 7851: stop / start works without the 90 s. Within about 1 s the rig
    still reports busy (it is still closing the old session); a moment later it connects.
    Since then: busy without another client logs out and in again by itself (at least
    1 s apart, up to 10 times; status "Radio busy (old session), login again n/10"),
    so a fast reconnect gets through without a second try by hand. Verified on the
    7851 (2026-11-15): fast stop / start reconnects by itself.

56. Birdie scan FULL RANGE (2026-11-15; run on the radio): next to THIS BAND and ALL
    BANDS, the radio's whole RX range (FREQ MIN - MAX, 148.5 kHz - 75 MHz unless set
    otherwise) as one stretch: about 2080 windows, about 50 min; birdies between the
    bands are kept too (ALL BANDS keeps only those inside a band). GEN BIRDIE SCAN
    turns THIS BAND / ALL BANDS / FULL RANGE; console `birdiescan full [quiet]`. The
    list grew from 1024 to 4096 entries (334 in the bands alone in the 2026-11-06 scan).
    A full scan replaces the whole list. Test: `birdiescan full quiet` with a dummy
    load; time taken, count, whether the list was full (the end message says so).
    The GEN push went THIS BAND <-> ALL BANDS only (the row was handled as two values);
    it now steps through all three, round. A turn reached FULL RANGE already.
    First full scan (2026-11-15, dummy load): 1015 birdies, 79 kHz - 75 MHz (list not
    full), 105 from 30 dB. One source dominates: about 6395.68 kHz and all its harmonics
    1-11 (nine of them 47-56 dB), with sidebands every about 99.93 kHz. The 7.58 kHz comb
    of the 2026-11-06 / 07 scans is gone (40 m, 20 m), its two strongest (51165.4, 70352.4
    kHz) were harmonics of 6395.68 kHz and stay. Analysis and list:
    docs/x6100_birdies_full_20261115.md.
    The FCC photos: STM32F4 (probably F427) on the base unit. 6395.68 kHz / 64 = 99.932
    kHz: very likely the I2S bit clock of the IQ, the IQ rate 99.93 kHz, not 100. Console
    `spancal [carrier Hz]` (default the 12791.331 kHz birdie) measures it: expected about
    -680 ppm. Run 2026-11-15: IQ rate 99934.4 Hz, -656 ppm (offline check of a true 99932
    Hz: 99934.4): the IQ is 99.93 kHz wide. spancal now keeps it (state: iqrate; console
    iqrate [Hz], 0 for 100000); every bin / Hz conversion uses it (scope, tap-to-tune,
    scan, markers). Next: spancal again, then birdiescan on a band; cold / warm.
    The 7.58 kHz combs were scan artefacts: one strong line per window plus the harmonics
    of its beat (LO + k x beat, within about 10 Hz) and their images; on 40 / 20 / 4 m the
    line sits 7.575 kHz below window centres 7036 / 14072 / 70360 kHz. The scan now keeps
    a peak only when the overlapping window finds it within 150 Hz (bscan_candidate);
    the dropped count is printed. Not on the radio yet: a 20 m scan should keep
    14064.4 kHz only if it is real, and none of its comb.

57. Dual watch audio (2026-11-15; not on a rig yet): a 2-channel stream from an Icom has
    main left, sub right. Dual watch was heard right (main left, sub right), a single
    receiver only on the left. In the libx6100_app core (app and x6100_trx): a right
    channel silent (below -80 dBFS) for 0.3 s gets the left one too; anything on the
    right ends it at once (20 ms fade). Without the rig file, so every rig the same.
    Not told apart: dual watch with the sub squelch closed (silent too): main on both
    until the sub opens. Test: single RX on both sides, dual watch main left / sub
    right, switching between them on the rig.

58. App TX level (2026-11-15; DATA OFF MOD verified on the IC-7851: LAN on connect, MIC
    back at the disconnect): with Bluetooth buds TX
    stayed at about 10 W of 200 on speech. Found on the way: the buds' mic is only used
    in call mode (now a per-connection Microphone choice, Phone / Bluetooth headset;
    mic gain 100-400 %; mic peak on the PTT button; a 1 kHz test tone). The real cause:
    the rig's DATA OFF MOD stood on MIC, and the app never set it (x6100_trx does, for
    --remote-tx-dummy). Now the session core does it with profile.lan_mod: asked once
    the rig file is in, set to LAN, the old value back before the disconnect. The app
    has it per connection (on by default). x6100_trx keeps its own lanmod_* for now;
    it could move onto the core's. Test: the rig on MIC, connect from the app: LAN;
    disconnect: MIC again; TX power with the buds.

59. Dual watch in the app, step 1 (2026-11-15; DW and the sub line verified on the 7851; 785x,
    7760, 7610): DW in the AGC row (dim off, amber on; a tap switches it on the rig),
    while on the other receiver over the top left of the spectrum (SUB <freq> <mode>),
    and in the rig-name menu the audio route (auto: main left, sub right / main on both
    / sub on both). The core already polled both receivers (RX Frequency, RX Mode with
    VFO=-1 in the rig files); VFO Dual Watch is now kept in the state. rx[1] is Icom's
    unselected receiver: the sub while main is selected. Next: step 2 (tap the sub line
    to make it the active receiver; tuning, mode, filter and scope follow), step 3 (a
    two-column layout from about 600 dp wide: tablets, unfolded foldables). The 9700
    later (no Command29, other addressing). Test: DW on / off from the app and on the
    rig (the label follows within about a second), the sub line follows the sub's
    frequency and mode, the three audio routes.
    Step 2 (2026-11-15; verified on the 7851; the mode now asked at once after a
    switch, it trailed the frequency): the big frequency is the active receiver
    (Icom's selected one), tagged MAIN or SUB; the line over the spectrum the other one;
    a tap swaps (VFO Main/Sub Band 07 D2 and Scope Main/Sub 27 12 together). Tuning,
    mode and filter follow the selected receiver; the scope draws the newest row of
    either receiver. Test: tap the SUB line: tag SUB, the line MAIN, the scope shows the
    sub's band; tune and change mode: the sub changes; tap MAIN: back; a switch made on
    the rig shows within about a second.
    Mode, DATA and filter changes made on the rig were slow (RX Mode at the rig files'
    Medium: every several seconds); now polled at High, about once a second per
    receiver; DW asked once a second. Verified on the 7851 (2026-11-15).

60. No audio now and then, every rig, the app (2026-11-18; not on a rig yet): a new
    connect by hand brought it back. Now: no audio data for 5 s while control and CI-V
    run (rig file in, not around TX) is a lost link ("No audio from the radio"), and
    both the app and x6100_trx connect again 2 s after a lost link (the new session
    first; x6100_trx stayed down until a rig switch before). The app's status bar shows
    NO AUDIO (no packets for 2 s) or NO OUTPUT (packets, but the phone plays none).
    Test: when it happens again, which of the two shows, and whether it comes back by
    itself within about 7 s.

61. Filter width from the head on a remote rig (2026-11-18; not on a rig yet): the filter
    panel's BW (F5 long, MFK turn) changed only the head's table; now, remote, it sets
    the rig's own Filter Width for its mode and filter, in the steps the rig takes (50 Hz
    to 500, then 100; AM 200; 50-3600 Hz, AM 200-10000), shown at once and held until
    the rig confirms it (at most 1.5 s). FM: none (Icom's FM filters have no width).
    The rig layer encodes Filter Width (Hz to the rig's index per mode; test_rig).
    Markers: each has a tag of its own in its colour; on one column they stack T, M, S
    (as the IC-7851); a remote rig with main and sub uses M / S / T, as the app. Test:
    on the 7851, F5 long, BW: the rig's filter narrows / widens, the label and the
    passband follow, the rig shows the same width.

62. Baseband not answering at the start (2026-11-18; seen once: no answer on I2C at all,
    `--bbreset` brought it back, but the calibration came half there, Bad message, and
    the defaults were used although the baseband answered a second later). Now: when
    the calibration read or the first refresh still fails after its 10 tries,
    x6100_trx resets the baseband once itself (as `--bbreset`; not for a calibration
    that answers but is bad) and tries again; when the refresh then works and the
    calibration was not read, it is read once more and the registers sent again. Only
    when it still does not answer: "power cycle the X6100". Test: next time it happens,
    the console shows `bbreset: the baseband does not answer, reset` and then
    `calibration: read now` (or no warning).

63. Remote audio on a rig with dual watch (2026-11-20, with the app): the selected
    receiver on both sides of the stream (main left, sub right), following MAIN / SUB;
    before, the head always played as received. Test: on the 7851 with DW, the SUB
    selected: the sub is heard; MAIN selected: the main.

64. Scan (2026-11-20; not on the radio yet): GEN row SCAN, MEMORY / BAND, hold MFK
    starts. Memory scan through the stored channels (memory mode, as V/M), band scan over
    the band the VFO is in, in the tuning step. The squelch decides: a level above SQL
    after the step settles (band 120 ms, channel 250 ms) holds the scan, on again 2 s
    after the signal went (resume on, default; CI-V 0E D0: the scan ends there). Without
    a squelch it does not start. Any key, a VFO or MFK turn or PTT stops it; VOL and its
    push still work, so the squelch can be set while it runs. On the scope MEMORY SCAN n
    / BAND SCAN, HOLD on a signal, in green. CI-V 0E 00 / 01 / 02 / 22 / 23 / D0 / D3 as the
    IC-705 (civ test). Also fixed: the birdie scan progress on the scope showed only
    with split / RIT / XIT on (the text sat inside that block). Test: SQL set, a few
    channels stored, memory scan stops on the busy one and goes on after it; band scan
    on 40 m; hamlib (IC-705 model): `rigctl g MEM 0` / `g VFO 0`, `g STOP 0`; X6100.rig has
    Scanning (0E) again since 2026-11-20 (wfview itself may show no scan control).
    Fixed the same day: 0E 01 is programmed or memory scan by the mode (memory scan in
    memory mode, else the band), as an Icom; 02 the programmed (band) scan, 22 / 23 the
    memory scan. wfview's scan button sends 01: in memory mode it scanned the band.

65. Tune with split (2026-11-20, seen with RX on 4 m, TX on 10 m): the tune went out on
    the TX frequency (28 MHz) and the tuner memory went there, as it should, but the tune
    panel showed the RX band and frequency (4m 70.x MHz) while the main display showed
    the TX frequency, as while keyed. The panel now shows where the tune goes out (TX
    frequency and its band, with split, XIT or a duplex shift).

66. While transmitting with split or a duplex shift (2026-11-20, seen with RX 10 m, TX
    4 m on B): the big frequency showed the TX side, but the band and mode beside it
    (landscape top line, portrait status and info lines) the RX ones: 10m NFM next to
    70.250 while TX was USB. Now all three follow the same side (disp_hz / disp_band /
    disp_mode), the TX side while keyed or tuning, the receiver otherwise.

67. Remote split (2026-11-20; not on a rig yet): the rig's split is the head's (V/M long
    switches it on the rig, 0F 00 / 01; a change on the rig comes back), and the rig's
    other VFO (A / B rigs: the unselected one; main / sub rigs: the sub, RX Frequency /
    RX Mode of receiver 1) is the head's VFO B, frequency and mode. So the split note,
    the T marker, the TX frequency, band and mode while keyed and the band check follow
    the rig. A/B in remote mode makes the rig swap its own VFOs (07 B0; A/B long: 07 A0 /
    B1, the rig copies): the head's own swap would have been undone by the next poll.
    Test: on the 705 and the 7851, split on from the head and from the rig, the note and
    the T marker on the other VFO / the sub, keyed: the TX side on the big frequency.

68. 8.333 kHz step on the 25 kHz / 3 grid (2026-11-21): the step rounded to multiples of
    8333 Hz, so 900.000 went to 908.297 and drifted off the 25 kHz marks. Now channel =
    round(freq * 3 / 25000), stepped and back to Hz: 900.000 -> 908.333 -> 916.667 ->
    925.000, every third step on 25 kHz. Shared core/rig.c (the app) and x6100_trx's own
    knob tuning (step_tune) use the same rule, so core and app match. x6100_trx takes
    `step 8333` (and 6250) by console; it shows the step as raw Hz (fixed-width fields),
    the app as 8.333k. For a remote head on a 705 (the X6100 itself is HF only).

69. Remote AGC per receiver (2026-11-22, with the app): on a rig whose AGC Status is a
    Command29 command (785x, 7610, 7760) the head's AGC goes to the selected receiver
    (the sub when it is active), the selected receiver's AGC is asked once a second and
    taken over; before, it always went to the main. The step: x6100_trx keeps it in its
    state file already (and now takes 6250 / 8333 there too). Test: on the 7851 with the
    sub selected, AGC on the head changes the sub's AGC; switching to main shows the
    main's.

70. notx (2026-11-22; verified on the radio the same day: refused everywhere, the hand mic PTT
    gave no output): `notx` in x6100_trx.conf (read at every start,
    so a restart keeps it) or `--notx`. Every way to key is refused in tx_allowed (PTT
    key, CAT PTT 1C 00 01, tune, messages, CW text from CAT, SWR scan): TX OFF (CONF).
    On top of that, every pass: TX enable off on both VFOs (VFOA/B band registers 0), the
    TX power at the floor (0.1 W: x6100_set_txpwr clamps 0 to 1), and none of the keying
    bits in register 12 (IPTT, codec TX, ATU tune, SWR scan); so even the hand mic's own
    PTT does not put the baseband on the air. The power setting is locked (MFK PWR row and
    push, console pwr, CI-V 14 0A answers NG), shown as NO TX. One way: no command undoes
    it at run time, and it is not written to the state. Test: notx in the conf, restart:
    PTT and TUNE give TX OFF (CONF), the hand mic PTT gives no output into a dummy / power
    meter, wfview PTT is refused.

71. The baseband version recorded (2026-11-26): x6100_trx reads the BASE version string
    from the status block at start (x6100_base_version, I2C 0x0000) and prints it
    (`baseband: BASE 1.1.9`); each birdie scan names it on the console, and birdies.conf
    gets a header line `# baseband <version>, saved <UTC>`. The scan of 2026-11-15
    recorded none; by STATUS it ran on the stock BASE 1.1.9. The baseband runs whatever
    was last flashed into the STM32, whichever Linux image is on top.

72. Remote TX power in watts (2026-11-27, with the app): under the TX box the rig's RF
    power setting as the watts it gives on the TX band (the rig file's band Power times
    the setting, a quarter in AM), where the rig file gives it; else the percent as
    before. IC-9700 at 100 %: 100 W on 2 m, 75 W on 70 cm, 10 W on 23 cm. The app shows
    both, PWR n % with the watts under it; the head's box has room for one value.

73. GEN row REMOTE (2026-12-12): next to NTP SYNC and WIFI, the rig in use (LOCAL, or its
    name, RX / TRX and UP / CONNECTING; no host, user or password on the screen); MFK push
    opens the RIG panel, as GEN held 1.5 s does, which was hard to find. Rigs stay in
    /etc/x6100/remote.conf (mode 600; item 47); in a build without --remote (x6100_rx) the
    row says NOT IN THIS BUILD.

74. The LAN link down on leaving a rig (2026-12-12). Already so: a switch to another rig
    or LOCAL (rig_leave), quitting x6100_trx (PWR, Ctrl-C, SIGTERM from x6100_ui.sh trx
    stop) and the radio's power off (PWR held 4 s: the clean exit first) all close the
    session with the full teardown (the rig's DATA OFF MOD back, the disconnect with the
    linger, item 54). New: switching the rig off from the head (RIG panel hold, console
    rig off) also takes the link down 1.5 s after the 18 00, and the head goes LOCAL. The
    rig is remembered as switched off: chosen again, it connects (its LAN answers in
    standby) and an MFK hold switches it on (before, the standby link counted as on and
    the hold offered off). SIGKILL cannot be caught: the rig drops the session after its
    own timeout then.
75. D-STAR as a remote head, phase 1 (2026-12-13, docs plan: x6100_remote_dv_plan): on an
    IC-9700, IC-705 or IC-905 the AM/FM key goes AM -> NFM -> DV -> AM; DV set on the rig
    shows as DV (by the rig file's mode name: its number differs per rig). The baseband
    never gets DV: X6100_MODE_DV is a head value, bb_mode() puts NFM on the baseband
    (keyed into the dummy the monitor carries the mic as in FM), x6100_set_mode() refuses
    anything past NFM. On LOCAL or a rig without DV a DV mode (memory, console) falls back
    to NFM; not while the rig file is still to come. F5 and the filter panel do nothing in
    DV. Host test: `FAKERIG=.../fakerig tests/remote_dv_test.sh` (fakerig as IC-9700 and
    IC-785x). On the radio: the key cycle on the 9700, DV RX audio, a DV key-down with
    --remote-tx-dummy (DATA OFF MOD LAN in DV), and FM after switching to the 7851.
    Radio, 2026-12-13: DV shows on the head (IC-9700), set from the head and from the
    rig both ways; switching rigs drops DV (FM on the 7851). The DV key-down: below.
    Radio, 2026-12-13: the DV key-down with --remote-tx-dummy works (the 9700 takes DATA
    OFF MOD = LAN in DV, the echo test plays it back); the level wants txdgain 40 or more
    on the 9700 (3, the 7851's, is far too low in DV): per mode since:
    txdgain=3 txdgaindv=50 on its remote.conf line (SSB at 3 is right on the 9700; DV best
    at 50 by ear, the echo test); console
    txdgaindv N live, -1 as txdgain. The remote TX: log line shows the level in use.
    Phase 2 (2026-12-13): in DV the rig's last caller in two lines under the split / DUP
    line (PA3XYZ /9700 > CQCQCQ  2m15s ago; R1, locator, distance, bearing, message), green
    while receiving; a caller from before the connect is not shown (NOTHING HEARD YET until
    one is heard while connected; 2026-12-13, was --m--s); x6100_remote_status_t
    dv_*. Host test: the fakerig caller with its D-PRS position (35 km 154 deg). On the
    radio: the lines in DV, their length on the screen, the age counting.

76. Rig files of our own for the remote head (2026-12-13): x6100_trx read wfserver's plain
    wfview set (/opt/wfserver/share/wfview/rigs), which has no DV RX commands, so the
    D-STAR caller lines (item 75, phase 2) stayed at NOTHING HEARD YET while the app, with
    its own rigs, showed the callers. build.sh deploy and the dist now install
    libx6100_app's rigs/*.rig in /root/x6100_rigs; x6100_trx reads from there, falls back
    to wfserver's set when the directory is missing and prints the directory at the first
    connect (with a note on the fallback). --rigs <dir> still overrides. wfserver keeps
    its own set. On the radio: build.sh deploy, then the IC-9700 echo test: the caller
    lines fill.
    Radio, 2026-12-13: after build.sh deploy the IC-9700's last caller and message show
    on the head, as in the app.
    The IC-9700 showed the echo test's PI1UTR /ECHO from before the connect, at --m--s ago:
    such an old caller is no longer shown, in x6100_trx and the app.
    Radio, 2026-12-13: NOTHING HEARD YET after the connect; the echo test then shows the
    caller green while receiving, the message, and the age counting after.
77. D-STAR route panel on the remote head, phase 3 (2026-12-13): AM/FM held in DV. Rows:
    REPLY <last caller>, LOCAL CQ, GATEWAY CQ, ECHO, INFO, UNLINK, then LINK / RPT / CALL
    from the book: the conf's dvref / dvrpt / dvcall first, then the learned ones (what the
    rig transmits with: dv_book_learn, kept in the state file as dvref / dvrpt / dvcall).
    MFK push sets the route made from the repeater in R1 (x6100_remote_dv_route, core
    dv_route_make), a toast says it; IN USE marks the rig's route (dv_route_of); the title
    shows R1, NO REPEATER IN R1 when it has none. Closes on AM/FM, GEN, another key, 10 s
    idle, or when DV ends. Host test: Gateway CQ, Echo, Link REF030 C, Call PA3XYZ and
    Local CQ read back from fakerig. On the radio: the panel, each route on the 9700 (UR /
    R2 on its DV screen), the IN USE mark, a dvref line in the conf.
    Fix 2026-12-16: AM/FM was not a key with a long press, so its press changed the mode
    at once (DV -> AM) and the panel never opened, short or held. Now the mode changes on
    release of a short press, held 0.6 s opens the panel.
78. D-STAR character editor on the remote head, phase 4 (2026-12-13): the route panel's
    last rows NEW LINK / NEW RPT / NEW CALL. 8 places: MFK turn the character (space, A-Z,
    0-9, /), push the next place (round), MFK held sets: into the learned book (state file)
    and the route to the rig from the repeater in R1; AM/FM or GEN back to the rows, another
    key closes. LINK starts as REF, RPT as the call in R1 (the module to choose), CALL
    empty; the 8th place is the module for LINK / RPT, a letter needed. Idle 30 s while
    typing. On the radio: type REF030C and an unknown repeater, both set and offered after.
79. The remote rig's supply on the head (2026-12-14): RIG 13.8V 1.2A above the meter name,
    bottom left of the arc meter, RX and TX; the X6100's own battery stays in the info row
    (the RIG label keeps them apart: an IC-785x shows some 50 V). x6100_remote_status_t
    rig_vd / rig_id from the core's Vd / Id meters (addition 74: polled at Low, Id at the
    top while transmitting). Host test: 14.8 V / 1.0 A as IC-9700, 51.9 V / 1.2 A as
    IC-785x from fakerig. On the radio: where it sits on the meter, the 9700's and the
    7851's values against their own meters.
80. The DV route always on the head (2026-12-14, libx6100_app addition 75, pin 7f742db):
    in DV a row under the received lines, caller or not: TX GATEWAY CQ VIA PI1UTR B,
    TX REFLECTOR REF030 C VIA PI1UTR B; amber for ECHO / INFO / UNLINK. Before, the route
    was only seen in the route panel: a call could go out still on Echo or still linked.
    The app shows the same line (dv_route_text, one wording for both). On the radio: the
    row with each route, amber after an echo test.
81. Consistency with wfba2 and the app (2026-12-14): the route panel no longer offers the
    repeater in R1 as an RPT route (every route goes through it; the app left it out
    already). libx6100_app pin 0cc5b00, as wfba2: one core for the three. wfba2 now hides
    a caller from before the connect too, and has REPLY; the app has Reply in its list.
82. DV details on the head (2026-12-14, libx6100_app pin 6b5e3c8): the route panel's last
    row DETAILS... shows in the panel's place what the received lines leave out: HEARD /
    TO, R1 / R2, the message, the GPS position as sent (core dv_coord, degrees and
    minutes), distance and bearing, altitude, course and speed when moving, GPS time, the
    GPS message, MY call and the TX message. MFK push / AM/FM / GEN back to the rows,
    another key closes, 30 s idle. x6100_remote_status_t dv_my ... dv_gps_msg. The app has
    the same on a tap of its DV lines. Host test: MY, TX message, position, GPS message.
83. Antennas from the head (2026-12-14, libx6100_app pin 8c3530c): remote on a rig with
    Antenna in its rig file (IC-7610, 785x, 7760), APP short steps ANT1 ... the rig file's
    Max, APP long steps ANT-RX I/O OFF / A / B on the 785x (RX Antenna, 16 53) or RX-ANT
    on / off elsewhere (12 aa rr), as wfba2's ANT key and the app's ANT tag. On the meter's
    bottom line after the meter name: ANT2, ANT2 RX, ANT1 IO-A (accent colour while the
    receive path leaves the antenna in use); a toast on each change, also from the rig's
    own ANT key. Rigs without Antenna (9700, 705): APP stays the app panel. Host test:
    ANT1 -> ANT2 and I/O OFF -> A read back from fakerig (785x); 9700 has none. Check:
    7851 APP short / long, the rig following, the toast on a change at the rig.
84. The rig's MIC back after an unclean end (2026-12-16): PWR held ended x6100_trx and the
    IC-9700 stayed on DATA OFF MOD = LAN. The quit puts the rig's own value back only when
    this session changed it; a session that found LAN left it, so once LAN stayed (a kill,
    crash or power cut while connected) every later session found LAN and left it too.
    Now the rig's own value is kept in /etc/x6100/x6100_trx.lanmod ("<host> <port>
    <value>", one line per rig) from the moment the head sets LAN until it is back; a
    connect that finds LAN and such a line logs "left so by an earlier session" and puts it
    back on the way out. LAN with no line (set by hand) is left as it is. Host check: the
    record's get / put (per rig and port, replace, remove). On the radio: set the 9700 to
    MIC by hand once (the old sessions left no line), connect, quit with PWR held: MIC.
85. D-STAR caller card on the remote head (2026-12-16), as the IC-9700's own RX pop-up: a
    caller heard while connected (receive start, or a new caller read) gets a card in the
    place of the DV lines (under the REMOTE note and the split / DUP line, 440 px, clear of
    the scope labels on the right; the DV lines and the TX route are not drawn under it):
    the call /note large with RX (green) or HEARD; MSG; its own GPS position (degrees and
    minutes, core dv_coord; only when the position is the caller's, PA3XYZ or PA3XYZ-7);
    DST km, bearing, locator; the TX route (amber for ECHO / INFO / UNLINK); R1 and UR,
    the first to go where the spectrum is short (landscape 150: all but R1; portrait: the
    call and MSG). Till dvpop seconds after the transmission ends (conf / console
    `dvpop N`, 0-120, default 10, 0 off). Any key closes it and does nothing else; PTT and
    LOCK still act (LOCK long: the screenshot); an open panel (route, RIG, GEN) hides it.
    Radio, 2026-12-16 (first version): it lay over the DV lines, and LOCK closed it, so no
    screenshot; both fixed. Host render (draw_dv_pop into an 800x480 canvas, PNG):
    landscape RX / HEARD, portrait.
    Radio, 2026-12-16: the card came without position, distance and bearing. civtrace:
    the 9700 answered FA to 20 03 02 00 (the caller's position; fakerig took it), its own
    position (23 00) parsed fine. libx6100_app now reads 20 03 02, as 20 04 (pin d6a167a); to
    check on the radio: a GPS caller (PJ4NX) with position and DST in the card.
    Radio, 2026-12-16: works: PJ4NX /705 with 12 09.630N 068 12.940W, DST 7804 KM 264 DEG
    FK52VD, the TX route, the message (the 9700's own pop-up: 7800 km). The card covers the
    middle of the scope (the signal at the VFO) while it shows; since: as wide as its
    widest line (DST 7804KM 264DEG FK52VD, tighter), 440 at most, the hint only where it
    fits: with LOCAL / GATEWAY CQ it ends left of the signal (host render, 6 kHz at the
    VFO); a reflector route (TX REFLECTOR REF030 C VIA ...) still widens it to 440.
    The same card in libx6100_app (pin d11d6bb, its README item 37): core/dv_card.c
    (dv_card_make, dv_card_due) holds the shared rules; the app shows it in the place of
    its DV lines, 10 seconds, a tap closes it. wfba2 (b1ea1e1) shows it over its LCD.
    Since: x6100_trx draws the core's card too (dv_card_make and dv_card_due through the
    remote status, x6100_remote_dv_card_hold / _close; dvpop goes there), in the app's words:
    the message without MSG, `7804 KM  264 DEG  FK52VD` without DST (the user's choice from
    a side-by-side render). Host render through the real draw_dv_pop: unchanged otherwise.
    Radio, 2026-12-16: the card shows without MSG / DST (134a485). Still to see: gone 10 s
    after the call, a key closes it, dvpop 0 off.

86. D-STAR access repeaters in libx6100_app (2026-12-16, pin 947fd35, its README item 38,
    core addition 79): R1 could only be chosen on the rig (DR mode), as the rig's repeater
    list is not reachable over CI-V and 1F 01 alone leaves the frequency and shift as they
    were. core/dv_access.c learns each repeater the rig sits on with its frequency, duplex
    and offset (MAIN in DV, DUP- / DUP+ only); the app's route list offers them (`Use PI1ALK
    C  145.7375 -0.6`) and a pick sends 07 (DR left), then the frequency, DV, duplex and
    offset and R1 / R2 with the route in use kept. Host: test_dv, the preview. Not on the
    radio yet.
    x6100_trx too: the remote learns (dv_access_from on each poll, status dv_acc) and
    applies (x6100_remote_dv_access: 07, 400 ms later frequency, DV, duplex / offset, R1 /
    R2); the head keeps 12 (state `dvacc`, the space as _) and lists them in the route
    panel after UNLINK (`USE PI1ALK C  145.7375 -0.6`, not the one in R1); the head takes
    the new frequency and DV over as a change at the rig. Host: render of the panel, the
    state line round trip. Not on the radio yet.
    Only with MAIN selected (pin c9c02eb, dv_access_main_selected): on the IC-9700 rx[0] and
    the duplex read follow the selected band, and a pick's 07 and frequency go there; with
    SUB selected nothing is learned, and a pick says SELECT MAIN FIRST.
    Also where rx[0] is MAIN always (Command29, the IC-9700; pin abaaebd): the duplex read
    and 07 still follow the selected band, so SUB selected is refused there too (found by
    the wfba2 fakerig test).
    wfba2 too (65ff287): R1 RPT / USE row in the D-STAR window (wfba2.conf `dstar_acc`),
    fakerig end-to-end test (learn, SUB refused, pick) and a live run on the fakerig
    (learned PI1FAK B 430.4750 -1.6). Not on the radio yet.

87. Remote ATT step per band (2026-12-19, libx6100_app pin 7a04734, its addition 81): ATT
    on sent 12 dB to every rig; only the 6 dB step rigs (IC-7610, 785x, 7760) have it, the
    IC-9700, 705 and 7110 refused and ATT did nothing there. Now 12 dB where the band has
    it, else the band's first step from the rig file (9700 10 dB; 7110 20 dB on HF, 10 dB
    on V / UHF; 705 none above 4 m). Host test (one-off run): 9700 ATT 10, 785x ATT 12.
    Check: ATT on the 9700 / 7110 from the head.

88. RX lamp (2026-12-20, libx6100_app addition 82, as RS-BA1, wfba2 and the app): the RX in
    the status line green while the squelch is open, white while it is shut (was always
    green). Local: our own squelch (g_sql_open; SQL 0 always open, so green). Remote: the
    rig's squelch status (15 01 / 15 05, read by the core; x6100_remote_status_t rx_busy
    from rig_rx_busy); a rig file with neither: green as before. Host test: MAIN's
    squelch shut, open, shut on the fakerig (785x). Check: remote, RX green on a signal
    over the rig's squelch; local with SQL above 0.

89. Security review 2026-12-21, the libx6100 items:
    - A 4-byte CI-V frame from the rig read past the buffer (libx6100_app core,
      parse_frame: len - 5 wrapped); pin 5cb15c7 has the fix and a test for it (it
      crashed under AddressSanitizer before).
    - `--remote <host> <port> <user> -`: the password from X6100_REMOTE_PASSWORD, else one
      line on stdin; an argument shows in ps. `--remote <name>` (remote.conf) needs neither.
    - The fixed names in /tmp stay (wfserver's CI-V port is /tmp/x6100-civ, the scripts
      and the command pipe use theirs), but nothing another process put there first is
      used or written through: the command pipe is made afresh, opened without following a
      symlink and checked to be a FIFO of ours with mode 0600 (a FIFO made beforehand by
      someone else was taken and could send console commands); the TX recording, the
      remote and power-off markers and screenshots are created exclusively (tmp_fopen);
      the scripts drop a symlink, a non-regular file or one not root's before writing the
      log or a marker (tmp_claim / tmp_mark); the I2C sniffer's log is not opened through
      a symlink. Checked on the host with a planted symlink and FIFO.
    Check on the radio: boot, `printf 'status\n' > /tmp/x6100_trx.cmd`, power off from
    the GEN row (no GUI after it), wfserver on /tmp/x6100-civ.

## Next steps (suggested order)

1. Radio checks above; the 2026-10-27 evening checklist (scope panel, fixed edges, wfview
   X6100.rig, TX safety, messages, SWR scan) is done up to 5.4: TX safety and the CW
   messages verified, the rest open (items 10, 11, 13-15).
2. Network CAT and audio: wfview's wfserver on the radio over `cat pty` (decided
   2026-10-27): built 2026-10-28 (`contrib/wfserver`, self-contained bundle); run it
   on the radio and measure (item 17). Own Icom LAN server only as the fallback
   (`x6100_netaudio_design.md`).
3. liquid-dsp in use: network audio / RADE (Icom LAN server design in
   `x6100_netaudio_design.md`), recordings, RX / TX equaliser.
   RADE on the R16: benchmark ready (`contrib/rade`: rade_c built with zig, `rade_bench.sh`
   on the radio prints the real-time factor of V1 / V2 encode and decode); build on the
   PC and run it, then decide (2026-10-29). First run: encode RTF 0.42-0.54, decode
   1.08-1.21 at 1008 MHz on one core: TX fits, RX just misses. NEON yes, clock capped at
   1008 MHz; FARGAN and demod + decoder about 0.55 each: two-thread receiver rade_rx_mt
   built: 0.65-0.71 with a signal; V1 with no signal 1.49 (pilot search, scalar code):
   NEON did not help (A7 NEON no faster than VFP: 171 ms per search, frame 120 ms);
   rade_acq_fft.patch does the search with FFTs (13 instead of 98 million operations,
   same detection): search 170 -> 51.5 ms per frame. Result 2026-10-29: V1 encode 0.42-0.45,
   2-thread decode 0.61-0.65, no signal 0.48-0.52 (x6100_trx off / on): RADE V1 runs on
   the R16. RADE in x6100_trx itself is blocked by the audio routing (item 18); RADE via
   the PC (wfserver + FreeDV) is the way.
4. Measurements: S-meter calibration, codec level against ALC.
5. CTCSS for the repeaters (see TODO: no tone encoder known, mic bypasses Linux).
6. Later: own buildroot, self-contained (now the OpenX6X00 image is the base): a full image
   and an applications-only package (TODO, Image and distribution).

## Working notes

- Build: `bash build.sh` (pull, fingerprint, zig; liquid-dsp needs cmake and the
  submodule: `git submodule update --init --depth 1`). `bash build.sh deploy` to
  `$X6100_HOST:/root`, seeds missing settings / memories from the examples, and installs
  the wfserver bundle `out/wfserver-armhf.tar.gz` (`contrib/wfserver/container.sh
  <wfview>`: Ubuntu 24.04 in podman / docker as a normal user; or build.sh, run in
  out/) as /opt/wfserver when it changed.
- Settings on the radio live in `/etc/x6100`; a new SD image wipes them: `build.sh
  backup` before flashing, `build.sh restore` after.
- Commits as Roeland Jansen, no attribution lines, branch master. Tags are made locally
  and pushed with `git push origin <tag>` (v0.5.0-v0.7.0 were local only until 2026-10-24).
- Keyer since v0.9.0: `cwvol` in the state file is now 0-100 %; an old 0-50 value is read
  as a percentage (quieter), and a `cwpitch` above 900 is refused and falls back to 600.
- Cloud sessions: the container's global git identity is Claude; set the repo identity
  first (`git config user.name "Roeland Jansen"`, `git config user.email` as above) so
  no commit or tag is attributed to Claude.
- Never `git push --mirror` from a local clone: on 2026-10-26 it reset GitHub master to
  an old local state and removed tags v0.5.0-v0.10.0 (master restored, tags re-pushed
  by hand). Pull first; push tags by name.
