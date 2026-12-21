# x6100_trx — quick reference

Transceiver front end for the X6100 on stock BASE 1.1.9, driven by the front
panel. `x6100_rx` is the same program, receive only (PTT and tune refused).

## Start

Stop the stock GUI first (`scripts/x6100_ui.sh stop`). That also starts wfserver when it is
installed and set up (`contrib/wfserver`): it runs while x6100_trx serves the CI-V pty (always on, `catpty`);
`x6100_ui.sh wfserver off` / `on` switches that off / on, `x6100_ui.sh start` stops it. While an
x6100_trx with `--remote` runs, wfserver is held off (the remote head needs the codec) and comes
back after it (2026-11-14). `x6100_ui.sh trx stop` ends a running x6100_trx without bringing the
GUI back (to start one by hand, e.g. with `--remote`), `trx start` starts it again as at boot.
x6100_trx refuses to start while a GUI (OpenX6X00 / R1CBU x6100_gui, IU1WXY) or another
x6100_trx still runs.

At boot, instead of the GUI (OpenX6X00, 2026-11-07): `x6100_ui.sh boot trx` (the GUI again:
`x6100_ui.sh boot gui`; `x6100_ui.sh status` says which). Our init script
`/etc/init.d/S96x6100_trx` (installed by `build.sh deploy`) then stops the GUI loop after
S95gui and starts x6100_trx detached, its output in `/tmp/x6100_trx.log`; when x6100_trx
quits (PWR) the GUI comes back. No file of the image is changed.

Right after a GUI let the baseband go it may not answer on I2C for a moment: x6100_trx tries
the calibration read and the first register write 10 times over 5 s (console: again n/10);
if it still fails, x6100_trx resets the baseband once itself (as `--bbreset`, 2026-11-18),
tries again and reads the calibration once more when the baseband answers again (it takes
some 5 s to come up after a reset); only when it still does not answer: power cycle the X6100.

At the start the console names the CAT endpoints (CI-V on the DEV port and the pty, with
the CI-V address) and the network: `network: wlan0 192.168.1.20; wfview (wfserver
running): UDP 50001 control, 50002 CI-V, 50003 audio`, the ports from
/etc/x6100/wfserver.ini. When an address changes (WiFi up later, another network) or wfserver
starts or stops, the line
comes again.

```
x6100_trx [--oob] [--no-limit] [--cat[=baud|pty]] [--cat-log] [--probe] [freq] [mode] [agc] [att|noatt] [pre|nopre] [vol 0-100] [layout portrait|landscape]
x6100_trx 7074000 lsb vol 30
x6100_trx --oob 5450000 usb slow
```

| Option | Effect |
|---|---|
| `--oob` | no band check before TX, baseband TX enabled everywhere (transverter, tests; legal limits are yours) |
| `--notx` | no TX at all (2026-11-22), as `notx` in x6100_trx.conf: PTT, tune, messages, CW text, SWR scan and CAT keying refused (TX OFF (CONF)); TX enable held off on both VFOs and the power at the baseband's floor (0.1 W, the register takes no 0) every pass, so even the hand mic PTT does not bring it on the air; the power setting is locked (MFK, `pwr`, CI-V 14 0A answers NG) and shown as NO TX. In the conf it holds over every restart; there is no command that undoes it at run time |
| `--no-limit` | tune 10 kHz - 100 MHz instead of `freqmin` - `freqmax` (default 148.5 kHz - 75 MHz; baseband probe); put it before the frequency |
| `--cat[=baud\|pty]` | CI-V as an IC-705 on /dev/ttyS2 (DEV USB-C, PC side the second CH342 port, e.g. ttyACM1), 4800-19200, default 19200 (the most the DEV port carries); `pty`: on a pseudo-terminal, /tmp/x6100-civ, any speed, for a client on the radio (wfserver, rigctld, socat). See `docs/x6100_civ.md` |
| `--cat-log` | as `--cat`, and print CI-V commands (`>`) with our OK / NG reply (`<`); polls answered with data are not shown |
| `--probe` | print the flow flag word on change, and every second the IQ peak and all flag bits seen (overflow hunt) |
| `--bbreset` | reset the baseband first (GPIO 204 on gpiochip1, as X6100Control), for a baseband that does not answer on I2C (2026-11-05) |
| `--remote <name>` | start on that rig of `/etc/x6100/remote.conf` (mode 600 and root's, else no remote; or `local`), instead of the one x6100_trx was left on (2026-11-14). Without it x6100_trx comes up as left: LOCAL or the last rig. Switching while running: the RIG panel (GEN held 1.5 s) or console `rig`. The rigs: `docs/x6100_remote.conf.example` (mode 600, passwords) |
| `--remote <host> <udp port> <user> <password>` | control head for a remote Icom (IC-7851; wfserver or its LAN port): the rig's frequency, mode, controls, S meter, scope and audio (2026-11-11; STATUS item 47). A rig with main and sub (785x, 7760, 7610, 9700): its receiver in use shows as M / S next to the TX box and MAIN / SUB in the portrait status line, where A / B shows otherwise (2026-11-18). A rig of its own, CMDLINE on the RIG panel, not saved: for a test; `remote.conf` for keeps. Password `-`: from `X6100_REMOTE_PASSWORD`, else one line on stdin (a password argument shows in `ps`; 2026-12-21). `--rigs <dir>`: the .rig files (default /root/x6100_rigs, libx6100_app's set as `build.sh deploy` puts it; else /opt/wfserver/share/wfview/rigs, without the DV RX commands; 2026-12-13, STATUS item 76) |
| `--remote-tx-dummy` | with `--remote`: TX for that rig (as `txdummy` in remote.conf). Voice TX on the rig with the X6100 mic. The X6100 keys itself at 0.1 W, so **a dummy load on its antenna port**; its monitor goes to the rig as TX audio, the rig keys 150 ms later. The rig's DATA OFF MOD is set to LAN on the way in and its own value put back on the way out (switch, quit), from the rig file's Data Off Mod Input (2026-11-14). Its own value stays in `/etc/x6100/x6100_trx.lanmod` while the rig is on LAN: after a session that did not put it back (kill -9, crash, power cut) the next connect to that rig says `left so by an earlier session` and puts it back on the way out (2026-12-16; STATUS item 84). A rig found on LAN with no such line was set so by hand and is left on LAN. Under the TX box: the rig's RF power in % (any --remote). The hand mic PTT cannot key here (the baseband does not report it; use the PTT key, the hand mic still works as the mic); MIC AUTO acts as HAND in this mode (2026-11-14; STATUS item 49) |
| `--help`, `-h`, `help`, `?` | the options in short, and exit (2026-11-05) |

Out-of-range frequency arguments are refused (a stray `20` is not 20 Hz).

## Front panel

| Control | Short | Long |
|---|---|---|
| VFO knob | tune; turned fast, steps up to 1 kHz grow x2, x5, x10 by the dial speed, back to the set step as it slows or turns back (GEN row VFO SPEED, `vfofast on\|off`); past the top of the tuning range (`freqmax`) it goes round to `freqmin`, and the other way | |
| FST | step 10 / 50 / 100 / 500 Hz / 1k / 2.5k / 5k / 6.25k / 8.333k / 10k / 12.5k / 25k / 100k, as libx6100_app and wfba2 (2026-12-19; shown as 2K5, 6K25, 8K33, 12K5; 8.333k on the 25 kHz / 3 airband grid); on LW / MW (any mode): 100 / 1k / 5k / 9k / 10k (channel raster) / 100k; 60 m: 10 / 100 / 1k / 5k / CH / 10k / 100k (MFK picks the 60 m channel, the VFO knob fine-tunes in 100 Hz) | 1 Hz step on / off |
| VOL knob | volume (VOL long: squelch or RF gain, see right); push = mute (also while locked); on SQL push = the squelch just above the noise now (the highest S-meter reading of the last second + 2; toast SQL nn), then turn to fine-tune | VOL / SQL / RFG for the knob, as printed on the radio; back to VOL 10 s after the last turn; locked: VOL / SQL only; the VOL column (portrait: the footer) shows which, in accent |
| MFK knob | RF gain or TX power | |
| MFK push | RF gain 100 / TX power 5.0 W | switch RF gain <-> TX power |
| BAND- / BAND+ | previous / next band (last frequency per band kept): 160m .. 6m, 4m (70.0-70.5 MHz; TX in region nl only, check the output first: it is past the 6 m low-pass filters) with GEN in between at its frequency (GEN 5450 kHz: .. 60m, GEN, 40m ..; below 160m or above 4m: between 4m and 160m); GEN is everything outside the ham bands (last frequency and mode there; 10.000 MHz AM out of the box; state `gen <Hz> <mode>`). On a remote rig (2026-11-14): the rig's bands from its rig file for the region instead (an IC-9700: 2m, 70cm, 23cm), round; each keeps its last frequency and mode while on that rig | |
| SSB / CW / AM-FM | USB <-> LSB / CW <-> CWR / AM <-> NFM; as a remote head on a rig with D-STAR (IC-9700, IC-705, IC-905) AM -> NFM -> DV -> AM (2026-12-13: DV is the rig's, the baseband stays in NFM; F5 and the filter panel do nothing in DV, one fixed filter). In DV the rig's last caller under the split / DUP line at the top of the scope: `PA3XYZ /9700 > CQCQCQ  2M15S AGO` (green, RX, while receiving; BK / EMR / LOSS when set; `DV  NOTHING HEARD YET` dim until a caller is heard while connected: the rig keeps its last caller, one from before the connect is not shown (2026-12-13, was `--M--S`); each new caller also as a `dv:` line on the console) and `R1 PI1UTR G  JO22NC 35 KM 154 DEG  MESSAGE`, all in capitals as the rest of the screen; under them, caller or not, the route the rig transmits with: `TX GATEWAY CQ VIA PI1UTR B`, `TX REFLECTOR REF030 C VIA PI1UTR B`, amber for ECHO / INFO / UNLINK (commands to the repeater, no QSO; 2026-12-14) (locator, distance and bearing when the caller sends its D-PRS position) ; a caller heard while connected also gets a card in the place of the DV lines, as wide as its widest line so the signal at the VFO mostly stays in view (2026-12-16, as the IC-9700's own RX pop-up; the lines are not drawn under it): the call large with `RX` (green) or `HEARD`, its message, its own GPS position in degrees and minutes, `7804 KM  264 DEG  FK52VD`, the TX route, then R1 and UR (the first to go where the spectrum is short; portrait: the call and the message); for `dvpop` seconds (10) after the transmission ends; any key closes it and does nothing else (PTT and LOCK still act: LOCK long takes the screenshot), an open panel hides it; held in DV the route panel (2026-12-13): REPLY to the last caller, LOCAL CQ, GATEWAY CQ, ECHO, INFO, UNLINK, then USE PI1ALK C  145.7375 -0.6 (2026-12-16: another repeater to key into, learned with its frequency and shift whenever the rig sits on one in DV with DUP- / DUP+, from its DR mode or by hand; push: the rig leaves DR (07), then that frequency, DV, duplex and offset, R1 / R2 with the route kept; the state file keeps 12 as `dvacc`), then LINK / RPT / CALL from the book (`dvref` / `dvrpt` / `dvcall` in the conf, then the learned ones); MFK turn chooses, push sets the route from the repeater in R1 and closes, AM/FM or GEN closes, 10 s idle too; IN USE marks the rig's route; the last rows NEW LINK / NEW RPT / NEW CALL open a character editor (2026-12-13): 8 places, MFK turn the character (space A-Z 0-9 /), push the next place, MFK held sets it (into the learned book, the route to the rig), AM/FM back to the rows; LINK starts as REF, RPT as the repeater in R1, the 8th place is the module; the last row DETAILS... shows what the received lines leave out (2026-12-14): the caller with UR / R1 / R2 and its message, its GPS position as sent (52 05.123N 005 07.456E), distance and bearing, altitude, course and speed when moving, GPS time and message, your MY call and TX message; MFK push or AM/FM back to the rows | |
| A/B | VFO A <-> B (frequency, mode, filter); remote: the rig swaps its own VFOs, A / B or main / sub (07 B0, 2026-11-20) | A=B: the other VFO takes the one in use; remote: the rig copies (07 A0 / B1) |
| PRE | attenuator on / off (~12 dB) | preamp on / off |
| DFN | NR (noise reduction) on / off | NB (noise blanker) on / off |
| DFL | notch on / off | DSP panel (NR, NB, notch levels) |
| AGC | off / slow / fast / auto, per mode group | RIT / XIT panel |
| V/M | memory mode with the memory panel / back to the VFO (Icom style) | split on / off: RX on the VFO in use, TX on the other; remote: the rig's split (0F), TX on its other VFO / the sub, shown as VFO B (2026-11-20) |
| F1 | next scope mode: CENTER -> SCROLL-C -> FIX -> SCROLL-F -> CENTER | scope panel: mode, VBW, averaging, waveform, colours, waterfall (see Scope panel) |
| F2 | span ±48 / 24 / 12 / 6 / 3 / 1.5 kHz; FIX / SCROLL-F: next fixed edge 1-4; audio scope: 0-3 / 0-6 kHz | FIX / SCROLL-F: edge panel, lower and upper of the edge in use (see Fixed edges); else reference level: MFK turn = ±1 dB (±30), MFK push = RF <-> AF scope; F2 long, other key or 10 s idle closes |
| F3 | audio scope on / off (RF <-> AF) | RF scope left (5/8) + audio scope right (3/8), on / off. While another program holds the codec capture (wfserver, the IU1WXY Bluetooth loopback) the audio scope does not open: AUDIO SCOPE: CODEC BUSY |
| F4 | TX meter: PO / SWR / ALC | TX panel: mic, compressor, VOX, monitor, squelch, TX timeout |
| F5 | filter FIL1 / FIL2 / FIL3 | filter panel |
| PTT | hold = TX; tap (< 400 ms) = latch, next press drops | |
| ATU | tuner in / out; on shows the tuner memory it uses, nearest the TX frequency within 0.5 % (`ATU 14074 L 23 C 112 S 1`), or `ATU ON: NO MEMORY` (straight through until a tune). Remote: the rig's tuner on / off (RIG ATU ON / OFF; the head shows the rig's state, taken at connect); a rig whose rig file has no tuner (IC-9700): RIG HAS NO TUNER, nothing sent (2026-11-15) | tune (keys TX at tune power); the result becomes a tuner memory. Remote: the rig's tuner tunes (TX rigs only, TX allowed there; TUNE while the rig tunes, 2026-11-14) |
| LOCK | lock knobs and keys (PTT, volume, mute and squelch (VOL long: SQL) still work; since 2026-11-05); acts on release | screenshot: the screen as seen, PNG in /tmp (`/tmp/x6100_shot_<UTC>.png`), also while locked (2026-11-07) |
| PWR | display on / off | release after 1.5-4 s: quit; hold 4 s: power off (as the stock UI). TX is dropped and filters saved first |
| GEN | settings panel: brightness, CAT, wfserver, NTP (MFK turn = row, push = switch or edit, long = default: see Panels; GEN, other key or 10 s idle closes) | status page: IP, uptime, battery, CAT, NTP result, build (any key or 30 s closes). Held on to 1.5 s: the RIG panel (2026-11-14): LOCAL and the rigs of remote.conf with RX / TRX and the link of the one in use (no hosts shown); MFK turn chooses, push switches (not while transmitting; a rig that does not answer within 15 s gives way to LOCAL, 2026-12-19), hold switches the rig in use on or off (off: hold again within 3 s; the rig's LAN must stay alive in standby; 2026-11-15; since 2026-12-12 off also takes the LAN link down and goes back to LOCAL after 1.5 s: choose the rig again and hold to switch it on), GEN, another key or 10 s closes (was 30 s, 2026-12-19) |
| KEY | key type: straight / paddle / paddle reversed | keyer panel |
| MSG | message panel: M1-M8, MFK push sends (see Messages) | send the selected message again every `msgrepeat` s |
| APP | app panel: SWR SCAN, MFK push starts; remote on a rig with antennas: next antenna (ANT1 ...) | SWR scan of the band segment the VFO is in; remote on a rig with antennas: ANT-RX I/O OFF / A / B (785x) or RX-ANT on / off |

## Panels and the MFK knob

All panels with rows (GEN settings, KEY, scope F1, TX F4, RIT / AGC, DSP, filter F5,
edge F2) work as a radio menu (2026-11-07; before, MFK push went to the next row):

| MFK | Action |
|---|---|
| turn | select the row (round; the filter panel skips SFT in AM, all but BW in FM) |
| push on an on / off row | switch it at once (e.g. WATERFALL 3D, WIFI, RIT) |
| push on any other row | edit it: an amber frame, the hint says MFK: ADJUST; turn changes the value, push again ends the edit |
| hold | the selected row back to its default (GEN: also start / connect, as the hint says) |

The edit ends too when the panel closes. MSG, APP and the memory panel keep their own
use: MFK turn selects, push sends / starts / clears.

## Scope modes

| Mode | Behaviour |
|---|---|
| CENTER | tuned frequency in the middle, spectrum moves with tuning |
| SCROLL-C | as CENTER, waterfall shifts with tuning |
| FIX | fixed window: the edge in use (1-4) of the range the VFO is in; a new range moves it. With the VFO outside the window: `<< SCOPE OUT OF RANGE` or `SCOPE OUT OF RANGE >>` (amber, the arrows on the side of the VFO), as an Icom |
| SCROLL-F | as FIX; tuning past an edge moves the window by its own width, on the grid of the edge (Icom style: 7.000-7.075, at 7.075 and up 7.075-7.150), the waterfall with it. In FIX and SCROLL-F the baseband LO goes near the window centre (the IF shift 10-40 kHz either way), so the IQ covers the whole window (edges are at most 75 kHz for that) |

## Fixed edges (FIX / SCROLL-F, IC-705 style)

![fixed edge](images/x6100_trx_fixed_edge.png)

Four edges per range, the IC-705 ranges (MHz): 01 below 1.6, 02 1.6-2, 03 2-6, 04 6-8,
05 8-11, 06 11-15, 07 15-20, 08 20-22, 09 22-26, 10 26-30, 11 30-45, 12 45-60.

- F2 in FIX / SCROLL-F: next edge (1 -> 2 -> 3 -> 4 -> 1); the scope label shows
  `FIX E2 14075-14150`. The edge number holds for every range.
- F2 long in FIX / SCROLL-F: the edge panel (as an Icom's fixed edge menu): LOWER and
  UPPER of the edge in use. MFK turn: lower or upper; push: edit it, then MFK turn moves it in 1 kHz steps (the window shows the edge while you
  set it), push again: done; MFK long: this edge back to its default; F2: the
  next edge, the panel stays; F2 long, another key or 10 s idle closes. The other end
  follows when the width would pass the maximum; the edge stays inside its range.
- An edge is at most 75 kHz wide with the IF shift (96 kHz with `ifshift 0`; the IQ is 100 kHz wide):
  then the IQ covers it whole with the DC spike out of the passband (2026-10-31). A wider
  one (CI-V, or stored before) is cut from its lower end.
- Defaults: 75 kHz windows from the bottom of the ham band in the range, the fourth at
  its top, each kept inside the band (20 m: 14000-14075, 14075-14150, 14150-14225,
  14275-14350); a range without a band uses the range itself.
- CI-V 27 16 (edge in use) and 27 1E (edge frequencies) set and read them, as wfview does.

## Scope panel (F1 long, IC-7851 style)

![scope panel](images/x6100_trx_scope_panel.png)

MFK turn: row; push: switch (on / off rows) or edit; hold: default (see Panels); F1 long, another key or 10 s
idle closes. Kept in the state file (five lines: RF trace, RF colours, waterfall and TX, AF
trace, AF colours).

| Row | Values (default) | Console / state |
|---|---|---|
| MODE | CENTER, SCROLL-C, FIX, SCROLL-F (CENTER) | on the scope line |
| CENTER TYPE | FILTER, CARRIER (CARRIER): CENTER / SCROLL-C centred on the carrier or on the middle of the receive filter | `ctype filter\|carrier`; CI-V 27 1C |
| REF LEVEL | -30 to +30 dB (0): the RF scope reference level, in every scope mode (also F2 long in CENTER / SCROLL-C) | `ref` (CI-V 27 19 is the CAT scope's own level) |
| VBW | NARROW, WIDE (NARROW): narrow smooths over neighbouring bins | `vbw narrow\|wide`; CI-V 27 1D |
| AVERAGING | OFF, 2, 3, 4 (2): over frames | `scavg off\|2\|3\|4` |
| WAVEFORM TYPE | FILL, LINE, FILL+LINE (FILL+LINE) | `wave fill\|line\|fill+line` |
| MAX HOLD | OFF, DECAY, 10 S, ON (DECAY): DECAY falls slowly from each peak, 10 S holds the maximum for 10 s, ON holds it; tuning starts it again | `maxhold off\|decay\|10s\|on` |
| CURRENT RED / GREEN / BLUE | 0-255 (255, 63, 127): the fill | `fillr`, `fillg`, `fillb` |
| LINE RED / GREEN / BLUE | 0-255 (255, 255, 0) | `liner`, `lineg`, `lineb` |
| MAX HOLD RED / GREEN / BLUE | 0-255 (0, 127, 127) | `holdr`, `holdg`, `holdb` |
| WATERFALL | ON, OFF (ON) | `wf on\|off` |
| WATERFALL SPEED | SLOW, MID, FAST (FAST): a line every 4th / 2nd / frame | `wfspeed slow\|mid\|fast` |
| WATERFALL SIZE | SMALL, MID, LARGE (MID): the scope above takes or gives the rows | `wfsize small\|mid\|large` |
| WF PEAK LEVEL | 30-80 dB in steps of 10 (50): the range from the noise to the top colour | `wflevel 50` |
| WATERFALL 3D | OFF, ON (OFF): the gimmick, Yaesu style: the last 32 waterfall lines as spectra in perspective, the newest in front, the VFO a red tick on the front edge; the waterfall speed sets how fast they move back (as the 3D view in the OpenX6X00 GUI) | `wf3d on\|off` |
| CW DECODER | OFF, ON (OFF): in CW / CW-R the decoded text at the foot of the RF scope, with the speed (5-50 WPM, followed), each word also on the console / log; audio from the codec as the F3 scope (not while wfserver holds it); as a remote head the rig's audio from the stream, at the rig's CW pitch (2026-11-12) | `cwdec on\|off` |
| MARKERS | A, A B, A T, A B T (A B T): which scope markers show (A VFO A, B VFO B, T TX), as the IC-7851 MARKER key (M, S, T there); B and T also through the waterfall | `markers a\|ab\|at\|abt` |
| SCOPE DURING TX | ON, OFF (ON): off keeps the last RX picture while transmitting | `txscope on\|off`; CI-V 27 1B |
| AF REF LEVEL | -30 to +30 dB (0): the audio scope reference level | `aref` |
| AF WAVEFORM TYPE, AF AVERAGING, AF MAX HOLD | as the RF rows, for the audio scope (F3) | `afwave`, `afavg`, `afhold` |
| AF CURRENT / LINE / MAX HOLD RED / GREEN / BLUE | 0-255, for the audio scope | `affillr` .. `afholdb` |

The defaults are the IC-7851 settings the scope was modelled on. The audio scope has its
own waveform, averaging, max hold and colours (AF rows); on the first start with them they
are copied from the RF rows. The waterfall rows apply to both scopes.

## Filter panel (F5 long, IC-705 style)

| Control | Action |
|---|---|
| MFK turn | select BW, SFT, PBT (AM: BW, PBT; FM: BW only); editing: adjust BW or SFT, on PBT shift inner and outer together by 50 Hz. Remote: BW sets the rig's own filter width (its Filter Width, 50 Hz steps to 500 Hz, 100 Hz above, AM 200 Hz; 2026-11-18) |
| MFK push | edit the selected box (amber frame); push again: done |
| MFK long | DEF (default for this FIL); on PBT: PBT CLR (inner and outer to centre) |
| F5 | next FIL |
| F5 long, other key, 10 s idle | close and save |

The PBT box shows `--` at centre, one value when inner and outer agree, else
inner / outer (amber while active). The edge text and graph show the passband
as PBT leaves it; BW / SFT stay the saved filter. PBT itself is not saved in
filters.conf (it is kept in the state file, as from wfview / CI-V 14 07 / 08).

Per mode group (SSB, SSB-D, CW, AM, FM), saved in `/etc/x6100/filters.conf`.
Maximum 6000 Hz (baseband audio runs at 12 kHz). AM / FM are symmetric.

| Group | FIL1 | FIL2 | FIL3 |
|---|---|---|---|
| AM / FM | ±3 kHz | ±2.5 kHz | ±2 kHz |

Saved values override the defaults; MFK long (DEF) restores them.

## DSP panel (DFL long)

The baseband's noise reduction, noise blanker and manual notch on one sheet.

| Control | Action |
|---|---|
| MFK turn | select: NR level, NB level, NB width, notch, notch width; editing: adjust it |
| MFK push | edit the selected value (amber frame); push again: done |
| MFK long | selected value back to its default |
| DFN short / long | NR / NB on, off (panel stays open) |
| DFL short | notch on, off (panel stays open) |
| DFL long, another key, 10 s idle | close |

Values are kept in the last state (see Settings); defaults NR 20, NB 10 / 10, notch 1000 / 50 Hz.

## Display

- A or B right of the TX box: the VFO in use; A/B and A=B also show a 1.5 s note in the middle of the scope (`A COPIED TO B`)
- TX box left of the frequency: red outline / red TX = RX, red fill / white TX = TX
- STEP and status fields right-aligned, fixed width
- S-meter: S0-S9, then S9+10 .. S9+60 in rounded 10 dB steps; dBm line exact
- AGC default AUTO; AM / FM SLOW (AUTO squashes AM)
- AM snaps to the channel raster: the AM/FM key into AM sets the step to the raster
  (LW / MW 9 kHz, MW in region r2 10 kHz, above MW 5 kHz: the ITU short-wave raster)
  and moves the dial to the nearest channel; the VFO then stays on the raster. Off
  the carrier the baseband AM detector gives a tone. FST still offers 100 Hz / 1 kHz
  for a station off the raster. Leaving AM by a mode key gives back the old step.
- The receiver uses the baseband IF shift (register 35, console / conf `ifshift`, Hz, default
  10000, 0 = off): the LO sits 10 kHz below the receive frequency, so the DC / LO
  spike of the zero-IF receiver (seen on the scope as a carrier at S3-4) lies outside
  the passband. It beat with the carrier as a tone off the carrier. With the shift the
  receiver sits on the carrier and the AM offset below is not used; the RF scope maps
  the IQ around the LO, so at the widest span the last 10 kHz on the right stay empty.
  The spike itself (10 kHz left of the receive line) is not drawn: the scope bridges
  +-375 Hz around the LO; the S-meter is not affected.
  Off while transmitting and during a birdie scan. Verified 2026-10-30: the spike moved
  10 kHz left, the carrier sits on the receive line. If a
  station is heard 20 kHz off, the sign is the other way (`ifshift -10000`).
  All modes since 2026-10-30 (SSB: the spike no longer adds to the S-meter), also in TX
  (`ifshift_tx 1`, default): the baseband transmits on the dial frequency with the
  shift on (verified 2026-10-30: CW on 7.030 heard on 7.030), so nothing retunes at key
  down (CW keyer, hand mic, VOX). While transmitting the scope maps the TX IQ around
  the TX frequency (verified, CW keying clean). `ifshift_tx 0`: shift off in TX and in
  CW (the old way).
- With `ifshift 0`:
  AM receives 100 Hz above the dial (AM OFFSET in the AGC long panel, console / conf
  `am_offset`, 0-1000, 0 = off): the baseband is zero
  IF and its DC notch takes part of the carrier when tuned exactly on it, which sounds
  distorted. The dial and TX stay on the carrier. The upper edge stays at the FIL
  width (an adjacent station above stays out); the lower edge comes 2 x offset inside
  (FIL ±4.5 kHz, offset 100: -4.3 .. +4.5 kHz), so the top of the audio comes from one
  sideband only, about 6 dB down. 100 Hz is a compromise: lower distorts the carrier
  (DC notch), higher puts a tone at the offset on weak stations; 50 Hz still usable

  ![AM on 918 kHz](images/x6100_trx_am.png)

- F1-F5 tags along the bottom edge: SCOPE, SPAN, AUDIO, METER, FIL
- Audio scope (F3; F3 long: next to the RF scope, RF left / AF right): spectrum and waterfall of the demodulated RX audio (codec capture, 48 kHz), 0-3 or 0-6 kHz (F2), normalised dBFS scale (80 dB window, its bottom 10 dB under the noise floor measured inside the receive passband, so the picture stays put with volume and band noise; shifted by the AF reference level), receive passband shaded, MN line at the notch when on. The capture is opened only while the audio scope is shown
- Battery voltage (info line, right): green on external power (charging below 100 %),
  amber under 20 %, red under 10 %; a note on the scope at 20 % and 10 %
- OVF (red, top left of the dial): flow IQ at its clip level
- OOB (red, under OVF; in TX under the audio source; also in portrait, since 2026-11-07): band check off (`--oob` or `oob` in the conf) and tuned outside the region's allocations; where you transmit is your responsibility
- Tune line (2026-11-07): while you tune (the frequency changes: VFO knob, keys, CAT), the VFO frequency is drawn as a red line through the waterfall too, as the cursor on the scope; it goes 10 s after the last change. In the 3D waterfall the same line runs across the floor from front to back and on up to the top of the waterfall, under the scope cursor, over the ridges. Not while a panel is open
- Scope markers as on the IC-7851 (2026-11-07; tagged A, B, T where the IC-7851 has M, S, T): **A** (red) VFO A, **B** (green) VFO B (RIT on the one in use), **T** (yellow) the TX frequency (with split on the other VFO); which ones: scope panel MARKERS (A, A B, A T, A B T, as the IC-7851 MARKER key); B and T also run dashed through the flat waterfall, A not; no T where TX is refused (outside the allocations without `oob`): A and B then show as without TX; a dashed line each (solid colour, the gaps show the signal) with a lettered tag under the frequency labels, lines dashed (one marker: with gaps; markers on one column: alternating their colours, M and T together red / yellow; each marker a tag of its own in its colour, stacked T, M, S on one column: as the IC-7851); out of view an arrow at that edge in the marker's colour (`<<` / `>>`). With split T is on the other VFO, with XIT / a duplex shift apart from M
- NB / NR / MN (blue, top right of the dial) in fixed places, e.g. `NB    MN`, `   NR   `, `NB NR MN`; MN = manual notch, as on Icom radios
- Tune panel (ATU long press / CAT): amber TUNING with live PO and SWR bars (SWR green / yellow / red), then green TUNED for 4 s with the time taken and the network (L, C, S in decimal, relay bits and hex)
- Clock under the filter label: system time, UTC (`20261024 10:08:27Z`; ISO 8601 until 2026-11-18); hidden behind the filter panel while that is open. At start x6100_trx runs one NTP sync with the image's busybox `ntpd -q` (server: `ntp` in the conf, else /etc/ntp.conf, else pool.ntp.org) and reports the result on the console (a failure as a warning); skipped when the image syncs itself (init.d S48sntp / S49ntp, as on IU1WXY), when a time daemon runs, or with `ntp off`. The clock is grey once the time is known (NTP synced, synced by the OS, or set by hand) and amber while not (NTP failed, off or still running, or a time before 2026: a clock never set, e.g. no network in the field). Set it by hand on the console: `time 2026-10-31T10:15:00Z` (UTC; the Z may be left out) or `time 10:15[:00]` for today; not from the settings or state file. From CAT (wfview Set Clock or "set radio time on connect": 1A 05 0170 UTC offset, 0166 time, 0165 date): only while NTP does not keep the clock (`cattime`, GEN row CAT CLOCK); the status page then says "set by CAT"
- Under the clock, right aligned (2026-11-03): **LAN** (green) while a wfview client is connected through wfserver, as the LAN icon on an Icom (wfserver pings each client every 100 ms: some 30 UDP datagrams a second while one is there; off 3 s after it goes), and **CAT** while CI-V frames come in (the last 3 s) on the DEV port, or on the pty while wfserver is not running: wfserver polls the radio over the pty with no client too (2026-11-03), so a client through it shows as LAN instead
- WiFi symbol right of the battery (portrait: left of it; 2026-11-07): three arcs lit by the signal of wlan0 (3 from -60 dBm, 2 from -70, 1 from -80, none: the dot amber), all dim when connected with the level unknown, no symbol when not connected (WiFi off). Read every 5 s from the kernel (`/proc/net/wireless`, `/sys/class/net/wlan0/operstate`), no program started; verified on the radio 2026-11-07
- Remote head: the rig's supply above the meter name, bottom left of the arc meter (2026-12-14): `RIG 13.8V 1.2A` (Vd and Id through the rig file's tables, read about every 0.6 s, Id faster while transmitting; volts only where the rig has no Id). RIG: the remote rig's, not the X6100's own battery, which stays in the info row (an IC-785x reads some 50 V there, its PA supply)


## Portrait (handheld)

GEN row LAYOUT: PORTRAIT, for the radio held upright with its left side up (the mic at
the VFO knob on top), e.g. with a telescopic antenna on the ATU (2026-11-05). The
panel is natively portrait, so it is only another rotation (180, the left side up:
verified). Top to bottom (on the radio, MW AM, locked; and the mock-up in RX and TX):

<img src="images/x6100_trx_portrait.jpg" alt="portrait on the radio" width="280">

![portrait mock-up](images/x6100_trx_portrait_mock.png)

- status line: RX (green), band, VFO, BT (while Bluetooth is on), the WiFi symbol, battery
  V and %; the whole line red with TX (or
  TUNE) while transmitting
- the arc meter: S in RX, the F4 meter (PO / SWR / ALC) in TX
- the frequency, MHz.kHz.Hz, large: always three digits after the kHz, the last one 0 unless the 1 Hz step is on (FST long), so the width stays the same (2026-11-07)
- mode, filter, step; under it AGC, ATT / PRE / NB / NR / ATU when on, SPLIT or DUP
- a small scope (its mode label top right) and the waterfall
- footer, in fixed columns: LOCK (amber) or the auto lock count-down (LOCK IN n), then
  `RFG 100  SQL   0  VOL  32`, always all three; the one the VOL knob turns (VOL long)
  stands out (accent for SQL / RFG), the volume amber when muted, RF gain brighter
  below 100

Auto lock: after `autolock` seconds (default 20, 0 = off) without a knob turn or key, the
VFO and MFK lock; LOCK unlocks. PTT and the volume always work. Back to landscape
(`layout landscape`, GEN row) the auto lock is released; a lock set with LOCK stays.
Panels (GEN, filter,
DSP, ...) are landscape: while one is open the screen turns back to landscape, and to
portrait when it closes (the scope and waterfall start again). The tune panel is left
out in portrait: TUNE shows in the red line. Command line or console: `layout portrait` /
`layout landscape` (the console takes it while locked too). Conf: `layout portrait`, `portraitrot 180`
(the left side up; 0 for the right side up), `autolock 20`; LAYOUT is kept in the state.

## Settings panel (GEN)

MFK as in every panel (see Panels): turn selects the row, push switches a row of two
values (LAYOUT, VFO SPEED, WIFI, BLUETOOTH, ...) or starts editing one with more
(BRIGHTNESS, CAT, CAT CLOCK, WIFI NETWORK, BT DEVICE), hold: default or the action.

Changed rows go into the state file 2 s after the last change (not only at exit), so a
kill or a power loss keeps them; a row set in `x6100_trx.conf` cannot be changed here.

![GEN settings](images/x6100_trx_gen.png)

| Row | Values | When |
|---|---|---|
| BRIGHTNESS | 5-100 % in steps of 5 (default 100) | at once |
| LAYOUT | LANDSCAPE (default) / PORTRAIT: the radio upright, its left side up, as a handheld (see Portrait); `layout` in the conf fixes it | when the panel closes |
| VFO SPEED | ON (default) / OFF: turned fast, the VFO knob multiplies steps up to 1 kHz by 2, 5 or 10 (from 12, 25, 45 detents per second); `vfofast` in the conf fixes it | at once |
| CAT (CI-V) | the DEV port: OFF, 4800, 9600, 19200 (default 19200: the most it carries). The pty /tmp/x6100-civ (wfserver, rigctld, socat) is served at the same time, at any speed (`catpty off` in the conf turns it off); each has its own scope and transceive settings | next start |
| CI-V ADDRESS | IC-705 A4 (default) / X6100 61 (wfview with `contrib/wfview/X6100.rig`); `civaddr` in the conf fixes it | at once |
| CAT MEMORIES | READ ONLY (default) / READ / WRITE: may a CAT client (wfview, rigctl) write and clear memory channels (09, 0B, 1A 00 with content)? Read only: those answer NG, reading and using channels (08, 0A, 1A 00) still works; `catmem` in the conf fixes it | at once |
| CAT CLOCK | IF NOT SYNCED (default) / OFF / ON: may a CAT client (wfview Set Clock) set the clock? If not synced: only while NTP does not keep it (unknown, set by hand or by CAT, the OS without a kernel sync); the hint says whether it may now. Otherwise NG; `cattime` in the conf fixes it | at once |
| DATA OFF MOD | TX audio in SSB / AM / FM: MIC (default) / USB (the codec: audio from Linux, wfserver) / LAN (the codec when CAT keys, e.g. wfview over wfserver; the mic when the PTT key keys: local and remote without switching; 2026-11-07); push edits, turn picks, hold: default; the hand mic PTT is always MIC; also CI-V 1A 05 0118 (00 MIC, 01 USB, 03 = LAN as the IC-705 WLAN, 02 MIC,USB also gives LAN); wfview: Settings, Radio, Modulation input, Data Off = LAN (contrib/wfserver/README.md, TX audio from wfview); `modin` in the conf fixes both rows | at once |
| DATA MOD | the same for USB-D / LSB-D: USB (default) / MIC / LAN; CI-V 1A 05 0119 | at once |
| WFSERVER | ON / OFF (ON), N/A when not installed: runs `x6100_ui.sh wfserver on\|off` (autostart while x6100_trx serves the CI-V pty, which is always on); MFK hold starts it (also when x6100_trx was not started by `x6100_ui.sh stop`); the second column shows RUNNING, NOT RUNNING, STOPPING or NEEDS THE CI-V PTY (catpty off) | at once (off: up to 10 s) |
| NTP SYNC | AT START / OFF | next start |
| REMOTE | the rig in use: LOCAL, or its name with RX / TRX and UP / CONNECTING (no host, user or password); push: the RIG panel, as GEN held 1.5 s; the rigs come from `/etc/x6100/remote.conf` (2026-12-12) | at once |
| WIFI | ON / OFF (NetworkManager); shows network, IP and signal | at once |
| WIFI NETWORK | edit (push), turn: choose a saved network, hold MFK: connect. New networks: `nmtui` over ssh | at once |
| BLUETOOTH | ON / OFF; kept (state `bt`) and applied at the next start: the image switches it on at every boot. Off when not used: on the shared WiFi / Bluetooth chip it costs WiFi airtime (wfview audio dropouts over WiFi) | at once |
| BT PAIRING | turn right: visible as X6100 for 120 s, for a phone that pairs from its side; left: hidden. A headset never searches: pair it from the radio with `bluetoothctl` (scan on, scan off, pair, trust, connect in one session), WiFi briefly off for the scan: with WiFi on the scan finds nothing | at once |
| BT DEVICE | edit (push), turn: choose a paired device, hold MFK: connect / disconnect. A headset connected here (or seen connected) is connected again by itself every 20 s while it is not: after Bluetooth off / on, the headset off / on, at start (`btauto`, state); disconnecting it here stops that | at once |
| SCAN | push or turn: MEMORY / BAND, hold MFK: start (squelch set); memory scan through the stored channels (memory mode), band scan over the band the VFO is in in the tuning step; a signal above SQL holds it, 2 s after it went on again (CI-V 0E D0: the scan ends on a signal instead); any key, a VFO or MFK turn or PTT stops it, VOL (and its push to SQL) still works; MEMORY SCAN 12 / BAND SCAN HOLD in green on the scope; CI-V 0E: 00 stop, 01 memory scan in memory mode else band scan (wfview's scan button), 02 band scan, 22 / 23 memory scan (2026-11-20) | at once |
| BIRDIE SCAN | push (round) or turn: THIS BAND / ALL BANDS / FULL RANGE, hold MFK: start (antenna off); any key stops | at once |
| BIRDIE MARKS | ON / OFF (ON): yellow ticks on the scope | at once |
| BIRDIE NOTCH | ON / OFF (OFF): automatic notch on a birdie in USB / LSB / AM | at once |

Bluetooth headset: music audio (A2DP) only. On the IU1WXY image a connected headset
plays the RX audio (the image's btaudio-ctl loopback, about 400 ms behind). There is no
headset microphone on this radio: HFP sets up the voice link but no audio crosses USB,
neither mSBC nor CVSD (tested 2026-10-31, `scripts/x6100_bt_hfp_test.sh`).

The panel shows five rows and scrolls with the selection (position top right). WiFi and
Bluetooth are the image's own (NetworkManager, bluez) and keep their state themselves;
brightness, CAT, NTP and the birdie switches go to `x6100_trx.state` at exit. A row set in `x6100_trx.conf` shows CONF and
cannot be changed here: the conf wins at start, so change it there.

GEN long: status page (IP address, battery with charge (the gauge tops out at 99: shown as
100 %, as the stock UI does) and external supply, CHARGING below 100 % / FULL (the flow
flag bit 4, "charging" in X6100Control, stays 0 while charging on BASE 1.1.9), CAT, last
NTP result, region, uptime, build).

![GEN status](images/x6100_trx_status.png)

## Settings

Two files in `/etc/x6100`, both in console tokens (`#` = comment):

| File | Written by | Holds |
|---|---|---|
| `x6100_trx.state` | x6100_trx, at exit and after every tune | last state: frequency, mode, filter, VFO B, split, RIT / XIT, duplex, keyer, TX audio, volume / mute, gains, AGC per mode group, DSP, scope, REF, band memories, tuner memories |
| `x6100_trx.conf` | you, never x6100_trx | what must be the same at every start (example: `docs/x6100_trx.conf.example`) |
| `filters.conf` | filter panel | filter widths and shifts per mode group |
| `memories.conf` | memory panel / console | memory channels 1-99 |
| `birdies.conf` | birdie scan / console | birdies: `birdie <Hz> <dB>`; a header with the baseband version and the save time (UTC), so scans can be compared across baseband versions (2026-11-26) |

At start: defaults, then `x6100_trx.state`, then `x6100_trx.conf`, then the command line;
later wins. Command-line values apply to that run only (but end up in the state at exit).

A new SD card image wipes `/etc/x6100`. On the PC:

```
sh ./build.sh backup     # radio -> ~/.config/x6100 (or $X6100_CONFIG), WiFi profiles included
sh ./build.sh restore    # ~/.config/x6100 -> radio, overwriting; restarts NetworkManager
                         # for the WiFi profiles (an ssh session over WiFi drops)
sh ./build.sh deploy     # also puts back settings the radio lacks (conf, memories: the examples)
```

## Console (ssh)

When the ssh session closes (the WiFi gone, the laptop asleep), x6100_trx goes on without
the console (SIGHUP; 2026-11-07): RX, TX, CAT and a running scan carry on, a toast says
CONSOLE GONE. Before, it was killed and saved nothing.

Without a console (started at boot, or the ssh session gone) the same lines go into the
command pipe (2026-11-07): `printf '%s\n' 'bbreset' > /tmp/x6100_trx.cmd` over ssh, any console
line the same way; the replies go to /tmp/x6100_trx.log. While locked only layout, help
and bbreset are taken, as on the console.

Type a line + Enter while running; tokens can be combined (`14074000 usb`). `help` or `?`
lists the commands in short, grouped (also while locked, as `layout`).

What you type is shown at the end of the status line (`> memw 5`), so redraws do not
wipe it; Backspace and ^U (clear) work, Enter runs it and keeps it on its own line.
The status line is cut to the terminal width. It ends with the receive level and
battery (`iq -90.6 dB  bat 8.2V 87%`, `ext` on external power), while transmitting with
`TX 5.0 W  swr 1.2  alc 3`.

The status line starts with the VFO in use (A / B); with split, RIT or XIT it adds
`RX 7123.000 TX 7115.000 LSB SPLIT`; with a duplex shift `... NFM DUP-`.

| Token | Effect |
|---|---|
| `7074000`, `7.074`, `7074k` | frequency (Hz, MHz, kHz) |
| `usb lsb cw cwr am nfm` | mode |
| `off slow fast auto` | AGC |
| `att noatt pre nopre` | attenuator / preamp |
| `center scrollc fix scrollf` | scope mode |
| `fil1 fil2 fil3` | receive filter |
| `step 1\|10\|100\|1000\|5000\|9000\|10000\|100000` | tuning step (9000 on LW / MW only) |
| `pwr 0.1-10` | TX power in W |
| `vol 0-100` | volume (also unmutes) |
| `nr nonr nb nonb notch nonotch` | noise reduction / blanker / notch on, off |
| `nrl 0-60`, `nbl 0-100`, `nbw 0-100` | NR level, NB level, NB width (start: 20, 10, 10) |
| `ntf 100-3000`, `ntw 10-100` | notch frequency, notch width in Hz (start: 1000, 50) |
| `ref -30-30`, `aref -30-30` | RF / audio scope reference level in dB (+ = trace up) |
| `rfg 0-100` | RF gain |
| `atu noatu` | tuner in / out |
| `rf af split`, `af3 af6` | scope view, audio range |
| `span 96000-3000` | scope span in Hz |
| `edge 1-4` | fixed edge in use (state) |
| `fixedge 6 2 14100000 14175000` | fixed edge: range 1-12, edge 1-4, lower and upper Hz (at most 96 kHz; used as at most 75 kHz with the IF shift); state file holds the changed ones; `fixedge` alone lists the edges of the VFO range |
| `band 40m 7074000` | remembered frequency of a band |
| `agc ssb|ssbd|cw|am|fm off|slow|fast|auto` | AGC of a mode group |
| `atumem 7120000 L C S` | a tuner memory (state file; `atunet 40m L C S` from older ones still loads) |
| `mute nomute` | audio mute |
| `meter po\|swr\|alc` | TX meter on the dial (F4; state) |
| `cat 19200`, `cat off` | CI-V on the DEV port at start (settings file; `--cat` overrides; `cat pty` from before reads as off) |
| `catpty on`, `catpty off` | CI-V on the pty /tmp/x6100-civ as well (default on; settings file) |
| `civaddr a4`, `civaddr 61` | CI-V address: a4 IC-705 (default), 61 X6100 with `contrib/wfview/X6100.rig`; also the GEN row CI-V ADDRESS (state); in the settings file it fixes that row |
| `catmem ro`, `catmem rw` | CAT and memory channels: ro (default) lets clients read and use them only, write / clear (09, 0B, 1A 00 with content) answer NG; rw as an Icom; also the GEN row CAT MEMORIES (state); in the settings file it fixes that row |
| `cattime off`, `cattime unsynced`, `cattime on` | CAT and the clock (1A 05 0165 / 0166 / 0170): unsynced (default) only while NTP does not keep it, off never, on always; also the GEN row CAT CLOCK (state); in the settings file it fixes that row |
| `vfofast on`, `vfofast off` | faster tuning when the VFO knob turns fast (default on): steps up to 1 kHz x2, x5, x10 by the dial speed; also the GEN row VFO SPEED (state); in the settings file it fixes that row |
| `modin mic usb` | TX audio input DATA OFF MOD, DATA MOD: mic, usb (the codec, a Linux program such as wfserver) or lan (the codec when CAT keys, the mic for the PTT key); also the GEN rows (state); in the settings file it fixes them |
| `ntp <server>`, `ntp on`, `ntp off` | NTP sync at start (settings file) |
| `bt on`, `bt off` | Bluetooth as last set on the GEN row BLUETOOTH, applied at start (state; without it the image's choice stays) |
| `btauto 70:26:05:C0:19:7B`, `btauto off` | the Bluetooth headset connected again by itself (state; set by the GEN row BT DEVICE) |
| `time 2026-10-31T10:15:00Z`, `time 10:15` | set the clock by hand, UTC (console only); the clock turns grey |
| `bright 5-100` | display brightness in % |
| `ab`, `a=b` | VFO A <-> B, A=B |
| `txsplit`, `notxsplit` | split on / off |
| `rit`, `norit`, `xit`, `noxit`, `ritofs -9990-9990` | RIT / XIT on / off, offset in Hz |
| `pbtin -1250-1250`, `pbtout -1250-1250` | twin PBT shifts in Hz (0 = centre; CI-V 14 07 / 08, wfview); in AM as a receive offset plus symmetric narrowing (the baseband filter is symmetric), not in FM; the FIL label shows PBT while it acts; `pbtin 0 pbtout 0` resets |
| `dupauto`, `dupoff`, `dup-`, `dup+`, `dupshift 10-10000` | repeater duplex, shift in kHz |
| `am_offset 100` | AM receive offset above the dial, 0-1000 Hz (0 = off), only with `ifshift 0`; also AGC long, row AM OFFSET |
| `ifshift 10000` | IF shift, -40000 to 40000 Hz (0 = off): the LO that far below the receive frequency, the DC spike out of the passband |
| `ifshift_tx 1` | keep the IF shift while transmitting (verified); 0: off in TX and in CW |
| `hold on`, `hold off` | scope HOLD (as CI-V 27 17 from wfview): scope and waterfall frozen, the S-meter goes on; label HOLD; not kept |
| `bbreset` | reset the baseband (its GPIO reset line, 100 ms) and send it everything again; the calibration is read again (kept when that fails). For a hung baseband: no flow for 5 s shows BASEBAND NOT RESPONDING in red on the screen (redrawn every second), and the console says so once (2026-11-05). Also without a console (started at boot): MFK push while that shows, or `printf 'bbreset\n' > /tmp/x6100_trx.cmd` over ssh; allowed while locked (2026-11-07). Every hang goes into `/etc/x6100/bb_hangs.log` (kept over reboots): a HANG line with the time, how long x6100_trx ran, frequency / mode / band, TX, wfview / wfserver / CAT, supply and battery, the I2C retry counts; a BACK line with how long it lasted and what reset it (2026-11-09) |
| `civtrace` | remote head: every CI-V frame to and from the rig in hex on the console / log, on / off (2026-12-13, a test aid, not saved; the D-STAR reads are 20 00 / 01 / 02) |
| `dvref` / `dvrpt` / `dvcall` <word>[,<word>...] | remote head, D-STAR book for the DV route panel (2026-12-13): reflectors, repeaters, calls, the module joined on (`dvref REF030C,XLX123B`, `dvrpt PI1ALKB`, `dvcall PA3XYZ`), up to 12 each; in the conf your own (offered first), in the state file the learned ones (what the rig transmits with, its own DR screen too) |
| `dvpop N` | remote head, D-STAR caller card (2026-12-16): seconds it stays after a DV transmission ends, 0-120 (10), 0 off; conf or console |
| `shot` | screenshot: the screen as it is (landscape, or portrait upright, panels included) as a PNG, `/tmp/x6100_shot_<UTC>.png` (uncompressed, about 1.1 MB; the path in the log); LOCK long does the same; by the command pipe: `printf '%s\n' 'shot' > /tmp/x6100_trx.cmd` (2026-11-07) |
| `step ch` | 60 m channel steps |
| `memr` | list the used memory channels |
| `memr 5`, `memw 5`, `memc 5` | recall / write the VFO into / clear memory channel 5 |
| `mem 5 7074000 lsb fil1 [tx 7076000 lsb] [dupoff \| dup- 100 \| dup+ 100] [name text]` | set a memory channel (as in memories.conf) |
| `birdiescan [all\|full] [quiet]`, `birdiestop`, `birdies`, `birdieclear` | birdie scan (this band / all bands / the full RX range), stop, list, clear. `quiet`: WiFi and Bluetooth off for the scan (they may be the source), WiFi back on when it is done (Bluetooth if it was on); the ssh session goes with the WiFi, x6100_trx carries on: log in again afterwards |
| `birdiemarks`, `nobirdiemarks`, `birdienotch`, `nobirdienotch` | birdie ticks, automatic notch on / off |
| `spancal [carrier Hz]` | the true IQ width (2026-11-15): a steady carrier 40 kHz above the centre, then 40 kHz below, 128 spectra each (about 10 s); their distance gives the IQ rate in Hz and ppm against the 100 kHz the scope assumes, the middle the radio's own frequency error. Default carrier the 12791.331 kHz birdie (dummy load, no antenna). Receive only, the VFO comes back. The result is kept as the IQ width when both peaks are 20 dB or more and it lies within 99-101 kHz (state: `iqrate`) |
| `iqrate [Hz]` | the IQ width the scope, the scan, the markers and tap-to-tune use: without a value shown, `0` back to 100000 (conf, console, state; 2026-11-15) |
| `vfob 7074000 lsb fil1`, `vfo a\|b` | the VFO not in use; which one is in use (state file) |
| `region r1\|r2\|r3\|nl\|uk` | transmit allocations for the TX check and the OOB marker (default r1); nl and uk also have 4 m (70.0-70.5 MHz); uk has the 11 UK 60 m segments (Ofcom, 5258.5-5264, 5276-5284, 5288.5-5292, 5298-5307, 5313-5323, 5333-5338, 5354-5358, 5362-5374.5, 5378-5382, 5395-5401.5, 5403.5-5406.5 kHz; FST CH steps through their lower edges; 2026-11-07) |
| `oob`, `nolimit` | as `--oob` / `--no-limit` (settings file): warned at every start, red OOB on the dial |
| `nooob` | the band check on again at once (2026-11-07). `oob` / `nooob` go into the state: the last one holds at the next start (with the start warning when oob); an `oob` or `nooob` line in x6100_trx.conf wins over the state, `--oob` over both |
| `notxdmute` / `txdmute` | `--remote-tx-dummy` only, a test aid (2026-11-14, not saved): the speaker stays on while keyed / is muted again (the default). To find out whether the mute also silences the monitor that goes to the rig |
| `txdmoni N` / `txdboost N` / `txdgain N` / `txdgaindv N` | `--remote-tx-dummy` only, a test aid (2026-11-14, not saved, live): the monitor level while keyed 0-100 (100), the codec's Mic1 boost for the capture 0-7 (-1: as for RX, 1 = +24 dB in SSB), the TX gain to the rig in % 0-400 (3: the 7851 with its LAN input at 50 %), and in DV (txdgaindv, -1 = as txdgain; the IC-9700 about 50 in DV, 3 in SSB; remote.conf `txdgaindv=N` keeps it per rig, 2026-12-13). `txdlog` toggles the `remote TX:` log line (once a second while keyed, off by default), which shows them all |
| `txdrec` | `--remote-tx-dummy` only, a test aid (2026-11-14): the next TX as it goes to the rig (before the TX gain), key-down to release, at most 60 s, to `/tmp/x6100_txd.wav` (mono, 16 bit, 48 kHz). Fetch: `scp root@<radio>:/tmp/x6100_txd.wav .` |
| `rig` / `rig <name>` / `rig local` / `rig on` / `rig off` | remote rigs (2026-11-14): `rig on` / `rig off` switch the rig in use on / into standby (CI-V 18 01 / 18 00, also without its rig file; 2026-11-15); `rig off` then takes the LAN link down and goes back to LOCAL (2026-12-12). `rig` lists LOCAL and the rigs of `/etc/x6100/remote.conf` with host, port and RX / TRX (the one in use marked `*`); `rig <name>` switches to it, `rig local` back to the X6100 itself, without a restart and not while transmitting. LOCAL and each rig keep their own frequencies, modes, band memories and AGC / ATT / PRE / RF gain / NR / NB; settings (volume, keyer, mic) are shared. The choice goes into the state: the next start comes up as left. While remote, wfserver is held off |
| `txdbp` / `txdgate N` | `--remote-tx-dummy` only (2026-11-14): the TX audio is cleaned before it goes to the rig (and into `txdrec`): a band-pass 300-2700 Hz (on; `txdbp` toggles) and a gate that mutes the pauses (-60 dB) below N dBFS after the filter (-40; 0 = no gate; -80..0). Against the pops and rumble of the X6100's capture (STATUS 49 o) |
| `freqmin 148500`, `freqmax 75000000` | tuning range in Hz (VFO, CAT, memories), each within 5 kHz - 75 MHz, freqmin below freqmax; default 148.5 kHz (the LW broadcast band edge; below it MW bleeds through, 77.5 kHz tried) - 75 MHz (RX and TX work up to there, 2026-11-04; TX above 54 MHz is past the low-pass filters: into a dummy load only); kept in the state; below the IF shift (a few kHz) the LO goes above the receive frequency |

## Messages (MSG)

![messages](images/x6100_trx_msg.png)

M1-M8, kept in `/etc/x6100/messages.conf` (example: `docs/x6100_messages.conf.example`).
Sent with the codec as TX audio (register 12 `0x4000`), not with the PTT:

- **CW** (`msg 1 cw CQ CQ DE PA3XYZ K`), in CW / CW-R only: a keyed tone at the CW
  pitch in USB with the VFO the pitch below the dial, so the carrier lands on the dial;
  keyer speed, smoothed edges (about 5 ms), about -10 dBFS. Letters, digits, / ? . , = + -.
- **Voice** (`msg 2 voice cq.wav`), not in CW: a WAV file in `/etc/x6100/voice`
  (48 kHz, 16 bit, mono or stereo), played at its own level in the mode in use. The
  microphone does not reach Linux: record the file on a PC.

MSG: panel (MFK turn: select; MFK push: send). MSG long: send the selected message,
then again every `msgrepeat` s (1-600, default 10) until a key. Any key or the PTT
key stops a message; TX timeout, SWR trip and the band check apply as on PTT. The scope
shows `MSG n` while sending, `MSG n AGAIN IN s S` between repeats.

Console: `msg` (list), `msg <n> cw <text>`, `msg <n> voice <file>`, `msg <n> clear`,
`msgrepeat <s>`, `msgsend <n>`, `msgstop`. CI-V 17 (send CW, from a logger or wfview) uses
the same CW sender: its text is added while it sends, 17 FF stops; the scope shows
`CAT CW`. CI-V 28 00 01-08 sends M1-M8 as the MSG panel does, 28 00 00 stops (hamlib
`send_voice_mem`, voice TX memory T1-T8 on an Icom). `build.sh backup` / `restore` keep the
messages and the WAV files.

## SWR scan (APP)

![SWR scan](images/x6100_trx_swrscan.png)

APP long, or APP and MFK push (console: `swrscan`): the baseband's own scan carrier
(register 12 `swrscan` 0x10 in AM at 5 W, no PTT and no microphone, as R1CBU's x6100_gui
keys it) stepped over the allocation segment the VFO is in (inside its band, region
table), 41 points of 300 ms, the SWR read in the second half of each; about 12 s. The curve replaces the RF scope
(SWR 1 at the bottom, 4 at the top, grid at 1.5 / 2 / 3, red above 3) with the lowest
point marked, until a key. Any key or the PTT key stops the scan; the curve so far
stays. The SWR trip is off during the scan (it measures).

## TX safety

- TX only inside the allocations of the region (`region` in the conf: r1, r2, r3, nl, uk; default r1) and a band the baseband transmits in, unless `oob`
- TX timeout (TX panel, `tot`: off, 1, 3, 5 min; 3 out of the box): our PTT (key, CAT) drops;
  a TX keyed outside Linux (hand mic, VOX) cannot be dropped: TX enable (registers 0 / 6)
  goes off and the power to the minimum, and TX stays blocked until a key is pressed
  (`TX TIMEOUT: ANY KEY`; that key does nothing else; verified 2026-10-27). The power
  alone did not do it:
  the baseband kept 3 W after the cut (2026-10-27)
- a refusal or trip (OUT OF BAND, TX TIMEOUT, SWR HIGH, ...) shows on the scope for 10 s
  (or until the next TX); after a power cut (TOT on hand mic / VOX, stuck TX) 10 s from
  the end of the cut (verified 2026-10-27: TOT drops the PTT key TX; hand mic stays keyed)
- SWR above 3.0 for 300 ms drops TX
- any key except PTT and F1-F5 drops a latched TX; tune aborts on any key
- hand mic PTT keys the baseband directly; the display follows the TX flag. It does
  not abort a tune: Linux never sees it (flow flags show only b1 TX, 2026-10-24).
  Abort a tune with the PTT key, any other key or CAT PTT
- lost I2C writes (a NAK; OpenX6X00 base_guard.h: a lost PTT off kept a radio keyed): a
  failed write is sent again at once (3 tries), the other registers still go out and a
  failed one stays pending for the next pass; the whole register block goes out every
  second, after every un-key and after a write error; if the baseband is still in TX
  0.3-2 s after an un-key (up to 10 s after an error) the block goes out every 250 ms.
  Each event is a console line. Still in TX 2 s into a watch armed by a write error:
  power to the minimum (0.1 W) until the baseband is in RX (`TX STUCK: POWER MIN`).
  After 2 s of failed writes: our TX drops, new TX is refused (`I2C ERROR`) and
  x6100_trx keeps trying instead of quitting (nobody would send the PTT off); on
  recovery all registers go out again

## Birdies

Birdies are carriers from the radio's own oscillators: fixed narrow lines on the scope,
a whistle in SSB. A receive-only scan finds them; disconnect the antenna or use a dummy
load, and keep PRE / ATT as you normally listen.

- Start: GEN, row BIRDIE SCAN, turn for THIS BAND, ALL BANDS or FULL RANGE, hold MFK. Console:
  `birdiescan` (this band), `birdiescan all` or `birdiescan full`. Any key or `birdiestop` stops; TX is
  refused and the tuner is out (straight through) while it runs; the VFO and the tuner
  come back at the end.
- The scan steps 36 kHz windows over the band (80 m about 20 s, all bands about 6 min,
  FULL RANGE the radio's whole RX range, FREQ MIN - MAX: 148.5 kHz - 75 MHz, about 50 min),
  averages 32 spectrum frames per window and keeps narrow peaks at least 16 dB over the
  noise (10 dB until 2026-11-07: two scans agreed on all from 16 dB, the weaker ones came
  and went; weaker entries in an older list are dropped when it is read). A peak counts
  only when the overlapping window (the oscillator 36 kHz on) finds it at the same
  frequency (within 150 Hz; 2026-11-15): mirror images, harmonics of a beat in the
  baseband and the oscillator's own spurs move with it and are dropped (the count is
  printed at the end). Progress shows
  on the scope (cyan); the console prints each birdie. A scan started on the console goes
  on when the ssh session closes (WiFi gone): x6100_trx keeps running without a console.
- Kept in `/etc/x6100/birdies.conf` (`birdie <Hz> <dB over the noise>`); a scan of a
  band replaces that band's entries. `birdies` lists them, `birdieclear` empties the
  list. Part of `build.sh backup`.
- BIRDIE MARKS: a yellow tick at the top of the RF scope at each birdie.
- BIRDIE NOTCH (off until checked on the radio): in USB, LSB and AM the baseband notch
  (40 Hz wide) sits on the strongest birdie in the passband and follows the tuning;
  shown as BN on the audio scope. Not in CW, digital or FM, and not while the notch is
  on by hand (DFL): that one wins. The baseband has one notch.

Own design; the idea of a birdie scan with an automatic notch comes from the IU1WXY
release notes (v0.128).

## Tuner memories

Every tune (ATU long, CAT) stores its network (L, C, S) with the TX frequency it was
tuned on, up to 200. With the tuner in, x6100_trx sets the network of the memory
nearest the TX frequency, within 0.5 % (9 kHz at 1.8 MHz, 35 kHz at 7 MHz, 70 kHz
at 14 MHz, 140 kHz at 28 MHz); outside that the tuner goes straight through until
you tune there. A new tune within half that window replaces the old memory. Split
and XIT count: the TX frequency decides. The console reports each tune:

```
ATU tuned at 7123.000 kHz: L=12 C=34 S=1 (7 tuner memories)
```

Kept in `x6100_trx.state` as `atumem <Hz> <L> <C> <S>`, written right after each tune
(so a backup or a power loss does not miss it) and at exit; part of `build.sh backup`.

## CW keyer (KEY)

![keyer](images/x6100_trx_keyer.png)

KEY short cycles the key type (note on the scope); KEY long opens the keyer panel
(orange): MFK turn = row, push = switch or edit, long = default (see Panels); KEY long, another key
or 10 s idle closes. The baseband keys and times the CW itself (registers 33 / 34).

| Value | Range (default) |
|---|---|
| KEY TYPE | STRAIGHT, PADDLE (dot on the left paddle), PADDLE REV (straight) |
| SPEED | 5-50 WPM (20) |
| IAMBIC | A / B (B, as Icom) |
| PITCH | 300-900 Hz in 10 Hz steps (600): sidetone and CW pitch, the IC-705 range |
| SIDETONE | volume 0-100 % in 5 % steps (20 %), full register range |
| BREAK-IN | delay 0-1000 ms in 10 ms steps (100) |
| RATIO | dash / dot 2.5-4.5 (3.0) |

Kept in the state file. Console: `keytype straight|paddle|rev`, `wpm 22`, `iambic a|b`,
`cwpitch 650`, `cwvol 25`, `qsk 150`, `ratio 3.2`. In CW the console status line shows
`22 wpm paddle`. CI-V: 14 0C (speed, 6-48 WPM), 14 09 (pitch, 300-900 Hz), 14 0F
(break-in delay, 0-1000 ms here).

## TX panel (F4 long)

F4 long opens the TX panel (red): MFK turn = row, push = switch or edit, long = default (see Panels);
F4 long, another key or 10 s idle closes. On / off rows show green when on. The
defaults are the values x6100_trx wrote at start before (from the R1CBU GUI; VOX gain
and delay are new, VOX stays off), so
nothing changes until a value is set. Ranges and register layout as in X6100Control
/ OpenX6X00 (the R1CBU line).

While transmitting, the top left of the arc meter shows where the TX audio comes from
(2026-11-07): MIC INT, MIC AUTO, MIC HAND (red: the internal mic is not used then), USB
(GEN DATA OFF MOD / DATA MOD on USB with the PTT key or CAT), LAN (on LAN, keyed by CAT), CW, MSG (a message being
sent), TUNE. The hand mic's own PTT always takes the mic row's choice.

| Value | Range (default) | Register |
|---|---|---|
| MIC | INT, HAND, AUTO (AUTO) | 21 [1:0] |
| INT MIC GAIN | 0-50 (30) | 20 [23:16] |
| HAND MIC GAIN | 0-50 (20) | 20 [31:24] |
| COMPRESSOR | ON / OFF (OFF) | 25 [4] |
| COMP LEVEL | 1:2, 1:4, 1:8 (1:4) | 25 [3:0] |
| VOX | ON / OFF (OFF) | 22 [30] |
| VOX GAIN | 0-100 (50) | 22 [6:0] |
| ANTI-VOX | 0-100 (0) | 22 [14:8] |
| VOX DELAY | 100-2000 ms in 50 ms steps (500) | 22 [29:16] |
| MONITOR | ON / OFF (ON) | 29 (0 when off) |
| MONI LEVEL | 0-100 (30) | 29 |
| LINE IN | 0-36 (10, as stock) | 20 [7:0]: audio from the codec into the baseband TX (DATA MOD USB, wfserver) |
| LINE OUT | 0-36 (10) | 20 [15:8] |
| SQUELCH | 0-100 (0 = open): x6100_trx's own S-meter squelch in every mode, the value is the position on the S bar (40 ≈ S6, 60 = S9, 100 = S9+60); a marker on the bar and on the arc meter (also in portrait), amber closed, green open; also mutes the audio to Linux (wfserver, wfview: the codec capture to Linux off while closed, AIF1 Data Digital ADC); opens at once, closes after 0.3 s below (2026-11-07; the baseband's threshold in 21 [15:8] did nothing in NFM, now kept 0) | own |
| TX TIMEOUT | OFF, 1, 3, 5 MIN (3) | none: x6100_trx |

VOX does not key on BASE 1.1.9 (2026-10-30: the IU1WXY GUI writes the same register 22
and does not key either; register 21 [3:2] at 1-3 neither). The panel shows VOX N/A; the
settings are still written, for a later baseband. Were it to work: VOX keys the baseband itself, as the hand mic PTT: x6100_trx follows the TX flag, so
with split or duplex the first few ms go out on the RX frequency. Kept in the state
file. Console: `mic int|hand|auto`, `imicg 30`, `hmicg 20`, `comp on|off`,
`complvl 1:2|1:4|1:8`, `vox on|off`, `voxg 50`, `antivox 0`, `voxdly 500`,
`moni on|off`, `monilvl 30`, `linein 10`, `lineout 10`, `sql 0`, `tot off|1|3|5`. CI-V: 14 03 / 0B / 0E / 15 / 16 / 17 (squelch,
mic gain, compressor level, monitor, VOX gain, anti-VOX), 16 44 / 45 / 46
(compressor, monitor, VOX).

## Memory channels (V/M)

![memory](images/x6100_trx_memory.png)

| Control | Action |
|---|---|
| V/M | memory mode: the VFO is kept, the selected channel tuned (empty: the next stored), the panel opens; V/M again: back to the VFO as it was. The dial shows M and the channel (amber) instead of A / B |
| MFK turn | channel 1-99; a stored channel is tuned at once (listen while scrolling), an empty one passed over |
| MFK long | write the VFO into the channel: the one kept, where V/M came from (frequency, mode, filter; with split also the TX side; duplex unless AUTO); a rewrite keeps the name |
| MFK push, twice within 3 s | clear the channel |
| other key, 10 s idle | close the panel; memory mode stays until V/M. Tuning in memory mode changes the frequency only, not the channel; A/B, A=B and the band keys leave memory mode (a band key without restoring the VFO, as an Icom) |

Kept in `/etc/x6100/memories.conf`, one channel per line, written on every change and
included in `build.sh backup`:

```
mem 3 7074000 lsb fil1 name FT8 40m
mem 5 29620000 nfm fil2 tx 29520000 nfm name RPT 10m
```

Names are set in that file, from the console (`mem ...`) or over CI-V (1A 00, e.g. a
memory editor in the CAT program); the radio has no keyboard. CI-V also selects and
tunes in memory mode (08; 07 back to the VFO), writes the VFO (09), copies a channel into
the VFO (0A) and clears (0B) channels: see
`x6100_civ.md`.
`build.sh deploy` installs `docs/x6100_memories.conf.example` (FT8 on 160-6 m, a 60 m
spot, a 10 m repeater as a split channel) when the radio has no memories.conf and
there is no local backup.

`memr` on the console lists them:

```
 6   14074.000 kHz USB  fil1  FT8 20m
20   29620.000 kHz NFM  fil1  TX 29520.000 NFM  10m RPT 29.62
13 of 99 channels used
```

## Split, repeater duplex, RIT / XIT

![split](images/x6100_trx_splittx.png)

- V/M long: split. RX on the VFO in use (+ RIT), TX on the other VFO with its mode and
  filter (+ XIT). The TX check and the OOB marker use the TX frequency.
- AGC long: RIT / XIT / DUP panel (green). One offset for both, as on Icom radios: MFK
  turn = row; push on RIT, XIT, AGC HANG switches them, on the other rows edits (offset in 10 Hz steps, ±9990);
  MFK long = offset 0 (CLEAR); AGC long, other key or 10 s closes.
- Repeater duplex, rows DUPLEX and SHIFT of the same panel: TX = RX - / + the shift,
  without split.

  | DUPLEX | TX |
  |---|---|
  | AUTO (default) | NFM on 29.620-29.680 MHz (10 m repeater outputs): RX - 100 kHz, shown as `AUTO -100 KHZ`; elsewhere simplex |
  | OFF | always simplex |
  | DUP- / DUP+ | RX - / + SHIFT (10-10000 kHz in 10 kHz steps, 100), any band and mode |

  MFK long on DUPLEX = AUTO, on SHIFT = 100 kHz. Split takes precedence over duplex.
  Tuning, the tuner memories, the TX check and the OOB marker use the TX frequency, as
  with split. No CTCSS: the baseband has no known tone encoder and the microphone
  audio does not pass through Linux, so repeaters that need a tone cannot be opened yet.
- AM OFFSET, the sixth row of the same panel (it scrolls, five rows in view): the AM
  receive offset, 0-1000 Hz in 10 Hz steps (100), MFK long = 100; green in AM.

  ![AM offset](images/x6100_trx_am_offset.png)

- AGC SLOW, AGC FAST, AGC HANG, the last rows of the same panel (2026-11-03, as the stock
  UI 1.2.0 RADIO SETTING1): the AGC time constants in units of 10 ms, SLOW 20-1000
  (250 = 2.5 s; 10 ms steps, 50 ms from 1 s), FAST 1-100 (5 = 50 ms), and hang on /
  off (off); MFK long = default. AGC AUTO follows none of them: it picks its time by mode
  in the baseband (2026-11-04: MID and FAST changed in AUTO made no difference). Registers
  28 (slow / mid / fast; mid stays
  50) and 27 bit 12. Console / conf / state: `agcslow 250`, `agcfast 5`, `agchang off`.

- Top left of the spectrum (amber): `SPLIT TX 7.120.00 LSB  RIT +120` or
  `DUP- TX 29.520.00` while in use; on
  the RF scope a green line at the RX frequency and a red one, marked TX, at the TX
  frequency when it is in view (a 100 kHz duplex shift is usually outside the span;
  the receive passband shading follows RIT). While transmitting with split or a
  duplex shift the frequency display shows the TX frequency (without XIT); the scope
  stays on RX.
- The baseband gets the TX frequency and mode just before PTT goes out and keeps it
  until the PTT drop has gone out. Front panel PTT, CAT PTT and tune follow split;
  the hand mic PTT keys the baseband directly: x6100_trx moves to the TX side as soon
  as the baseband reports TX, so the first few ms go out on the RX frequency (avoid
  the hand mic PTT with split across a band edge). Verified on the radio 2026-10-24:
  PTT key and hand mic both transmit on the split TX frequency.
- CI-V: 0F 00 / 01 (split), 0F 10 / 11 / 12 (simplex, DUP-, DUP+), 21 00 / 01 / 02
  (offset, RIT, XIT).

## 60 m channels (FST: CH)

FST to CH on 60 m: the MFK knob steps through the channels (RF gain / power wait
until you leave CH), the VFO knob fine-tunes around them in 100 Hz steps.

| Region | Channels (dial, USB) |
|---|---|
| r2 | 5330.5, 5346.5, 5357.0, 5371.5, 5403.5 (US; outside 5351.5-5366.5 TX needs oob) |
| r1, r3, nl | 5351.5, 5354.0, 5357.0, 5360.0, 5363.0 (no official channels in the WRC-15 segment: edge, FT8 and a 3 kHz raster as a convenience) |
| uk | 5258.5, 5276.0, 5288.5, 5298.0, 5313.0, 5333.0, 5354.0, 5362.0, 5378.0, 5395.0, 5403.5 (the lower edge of each UK segment; 2026-11-07) |

## Regions (TX allocations)

| | 160 m | 80 m | 60 m | 40 m | 30-10 m | 6 m |
|---|---|---|---|---|---|---|
| r1 | 1810-2000 | 3500-3800 | 5351.5-5366.5 | 7000-7200 | 10100-10150, 14000-14350, 18068-18168, 21000-21450, 24890-24990, 28000-29700 | 50-52 MHz |
| r2 | 1800-2000 | 3500-4000 | 5351.5-5366.5 | 7000-7300 | as r1 | 50-54 MHz |
| r3 | 1800-2000 | 3500-3900 | 5351.5-5366.5 | 7000-7300 | as r1 | 50-54 MHz |
| nl | 1810-1880 | 3500-3800 | 5351.5-5366.5 | 7000-7200 | as r1 | 50-52 MHz |
| uk | 1810-2000 | 3500-3800 | 11 segments: 5258.5-5264, 5276-5284, 5288.5-5292, 5298-5307, 5313-5323, 5333-5338, 5354-5358, 5362-5374.5, 5378-5382, 5395-5401.5, 5403.5-5406.5 (Ofcom) | 7000-7200 | as r1 | 50-52 MHz; 4 m 70.0-70.5 |

kHz unless stated. The dial frequency is checked, not the edges of the signal. nl: F
registration (stcrt 2015-3772, 2021-31799; 60 m per WRC-15). National rules and power
limits are the operator's to know; national 60 m channels (e.g. US) are not in r2.

On the RF scope the selected region shows: a red bar along the top over what lies
outside its allocations, and a dashed red line at each band edge in view.
