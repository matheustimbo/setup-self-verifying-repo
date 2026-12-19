# Case notes: one lab, December 2026

A dated record of one lab built with this skill's method. It is here to show
what the abstract rules looked like once, and how the failures surfaced.
Every tool, flag and number below may be obsolete. Do not copy from it. Check
current documentation and the codebase in front of you.

## The product

Three repositories: a web admin with an HTTP API, and two mobile apps built
with a cross-platform toolkit. Surfaces: the API, the admin in a browser,
each app on two mobile platforms.

## How the contract was met

- up and reset: containers for the API, an auth emulator and a proxy bound to
  the loopback, with a database in a volume named after the checkout's path.
- The flow: the browser created a record, the first app acted on it and
  showed a code rendered as a QR, the verifier decoded that QR from the app's
  screenshot, the second app typed the decoded code, and the server's final
  state had to show that confirmation tied to the record the browser created.
- Measurements: API latency from 20 raw samples, time to first frame reported
  by the apps to the lab server, debug build sizes, line coverage.
- The audit had 15 gates. A copy of the evidence with eight changes was
  rejected on all eight.

## What went wrong, and which rule it became

- The first green run recorded only base revisions while the change was
  staged. Rule: evidence names the code.
- A failed reset let later steps write into whatever answered on the fixed
  port. Rule: a failed setup stops the run.
- The server checked a record and wrote against it in two operations, so a
  cancellation between them was accepted. Found by review.
- Moved from a Mac to a Linux laptop. The container failed because the new
  checkout had restrictive file modes and the image inherited them. Rule: the
  build must not depend on the checkout's incidental state.
- The Linux machine could not run one of the mobile platforms. The step built on a Mac
  over a remote shell, used a simulator leased from a pool, and reached the
  Linux lab through a reverse tunnel. The usual mobile flow runner could not
  see pooled simulators, so the pool's driver ran the same steps and the log
  said so. Rule: borrow the capability, verify on the side that holds state,
  declare the substitution.
- A device emulator hung at boot when asked for the host GPU without a
  display, and with software rendering it was slow enough that a system "not
  responding" dialog covered the app. Fixed by giving it a display, more
  cores, a wait for the launcher and a late start.
- The laptop ran hot with other sessions on it. A latched alarm flag read as
  critical at 61 °C. A guard capped and paused each step by temperature. Its
  first thresholds paused a build for ten minutes with no way back. It left
  build daemons capped for hours. It paused a latency measurement into a
  timeout. Each became a line in `references/machines.md`. The guard is
  `resource-guard-linux-systemd.sh` in this folder.
- A helper script stopped an emulator by port and would have stopped someone
  else's. Found by review. Rule: confirm a shared target is yours by name.
- The agent killed its own shell three times with stop-by-pattern commands.
  Rule: stop things by handle.

## What it cost

Eight red runs were kept with a note each. The final run on the Linux machine
took about twelve minutes with the guard on.
