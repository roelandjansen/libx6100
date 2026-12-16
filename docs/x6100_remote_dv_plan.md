# x6100_trx remote head: D-STAR (DV)

Date: 20261213
Status: all phases done (STATUS items 75-78; DV TX via the dummy verified); phase 3 and 4 on the radio to check

## Decisions

- DV through the rig: the rig encodes and decodes D-STAR. The head sends and receives
  plain LAN audio, routes and PTT. No codec on the X6100.
- Rigs: those whose rig file has DV (IC-9700, IC-705, IC-905), in remote mode only.
- Mode key: AM/FM cycles AM -> FM -> DV -> AM on a DV rig; elsewhere AM / FM as now.
- Route panel: hold AM/FM while in DV.
- Targets without typing: learned list, config list and "reply to last caller".
- Typing: an Icom-style character spinner as well (decision 3: both).
- DR memories in the route panel: to be decided (open question 2).

## Already in the core (libx6100_app)

- RX: caller, note, UR / R1 / R2, message, status (voice, signal, BK, EMR, loss),
  heard-before-connect (rx_seen).
- D-PRS position and GPS message; the rig's own position; locator, distance, bearing.
- Routes: Local CQ, Gateway CQ, Echo, Info, Unlink, Link, Repeater, Call
  (rig_set_dv_tx, dv_route); DR mode left first (addition 67).
- Memory record with UR / R1 / R2; CQCQCQ stored for repeater commands.

Expected core work: none.

## Phases

### 1. DV mode on the head

- A remote-only mode value next to x6100_mode_t, never written to the baseband.
- One gate function for every baseband mode write; assert in debug builds.
- Audit every use of the mode as register value or table index (filter groups,
  AGC groups, TX tables, panels).
- AM/FM key cycle as above; mode_from_icom() maps the rig's DV to it.
- Filter / SFT panels off in DV (one fixed filter).

### 2. Receive line

- Under the frequency, where the SPLIT / sub line sits:
  `PA3XYZ /9700 > CQCQCQ  2m15s ago`, R1 and the message below.
- A caller heard only before the connect is not shown (2026-12-13; was `--m--s ago`): NOTHING HEARD YET until one is heard while connected.
- Receiving mark on the S meter; BK, EMR, packet loss when set.
- Locator, distance and bearing when the caller sends a position.

### 3. Route panel

- MFK turn: row; push: set; hold AM/FM, another key or 10 s idle: close.
- Rows, in this order:
  1. Reply to last caller (UR = the caller on the receive line)
  2. Local CQ, Gateway CQ, Echo, Info, Unlink
  3. Reflectors (Link), repeaters (Repeater), calls (Call)
  4. NEW: the spinner (phase 4)
- The route in use marked.

### 3a. Lists

- Learned: from what the rig transmits with (also set on the rig itself); kept in
  the x6100_trx state file, 12 each, most recent first.
- Config: `dv_ref=`, `dv_rpt=`, `dv_call=` (comma separated) in the state file or
  remote.conf; shown with the learned ones, never pushed out by them.

### 4. Character spinner

- Fields of 8 characters, A-Z, 0-9, space, `/`; the module letter as the 8th.
- MFK turn: character; push: next position; hold: save and set; another key: cancel.
- Saved into the learned list.

### 5. TX

- The existing `--remote-tx-dummy` path: the head keys itself at 0.1 W into a dummy,
  its mic goes to the rig as LAN audio.
- Check on the IC-9700 that DV takes the LAN audio (wfba2 sets DATA OFF MOD to LAN).
  Done 2026-12-13: it does (echo test), but far quieter than SSB at the same gain: the
  DV level is its own, remote.conf `txdgaindv=N` (console `txdgaindv N`); the 9700 wants
  about 50 in DV, 3 in SSB.
- PTT heartbeat and TX timeout as now.

### Rig files

- The DV receive reads (DV RX Call / Message / Status / GPS) are libx6100_app's additions,
  not in wfview's rig files. x6100_trx reads libx6100_app's rigs from /root/x6100_rigs
  (build.sh deploy and the dist put them there, 2026-12-13); with wfserver's set it hears
  nothing (STATUS item 76).

## Testing

- fakerig (wfba2) as IC-9700 with DV: heard, routes, refusal rules, D-PRS; reached from
  the X6100 through a remote.conf entry.
- The real IC-9700 for TX and routes.

## Risks

- Phase 1 audit: a missed spot writes an invalid mode to the baseband. Gate + assert.
- No DV TX without `--remote-tx-dummy` and a dummy load (as for every mode).
- Lists are per client: app, wfba2 and head each learn their own.

## Size

| Phase | Estimate |
|-------|----------|
| 1 DV mode + audit | 1-1.5 days |
| 2 Receive line | 0.5 day |
| 3 / 3a Route panel, lists | 1-1.5 days |
| 4 Spinner | 1 day |
| 5 TX check | 0.5 day, on the rig |

## Open

- Question 2: DR memories in the route panel, or in the V/M memory panel only.
