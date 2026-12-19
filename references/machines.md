# Machines

The lab outlives the machine it was born on. Nothing in it may assume one.

## Probe, do not assume

Before choosing how a step runs, ask the machine what it can do: operating
system, the toolchains installed and their versions, what it can virtualize
or drive, how many cores and how much memory are free, what else is running.
Write the probe into the step so it decides at run time. A decision made from
memory about "this machine" breaks on the next one.

Pin tool versions from the codebase's lock files. Install what is missing
into a folder that belongs to the lab and leave the machine's global tools
alone. Put the lab's environment in one file a shell can load.

Check the current documentation of every tool on the day you use it. Flags,
defaults and recommended drivers change. Nothing in this skill is a source
for them.

## One verify on every machine

Keep a single verify. Branch inside the step that differs, on what the probe
found.

When a surface needs a capability this machine lacks, borrow it instead of
dropping the surface:

- Build or run that surface on another machine and bring the artifacts back.
- Keep the lab's state on one machine. The borrowed side reaches it through
  a connection you open for the step and close after.
- Verify the result on the side that holds the state, so a connection that
  silently pointed elsewhere fails the step.
- Probe that the connection is alive after the readiness check, not only
  that something answered.
- Shared pools of devices or runners drop out briefly. Retry the first call a
  few times, and return what you borrowed.
- If the usual driver cannot reach a borrowed target, run the same steps with
  a driver that can, and declare it.

Evidence copied from another machine is history. It is not proof for this
one. Moving a lab means the same revisions, a fresh verify on the new
machine, and a cleaned old machine. Verify copies by checksum.

## Shared and fragile machines

Find out what the machine does when idle with its usual load before deciding
it is in trouble. Read the live value of a health signal, not a flag that
latches. Sample twice to see a trend.

When the machine is shared, hot or small, put a resource guard around each
step: cap what the step may use, wait for headroom before starting, pause it
when the machine is stressed, and release everything when the step ends.

A guard has four ways to go wrong. Test for each:

- It pauses a step forever, because the resume threshold is below what the
  machine does on its own. Set thresholds from observed idle values and give
  a paused step a time limit, after which it fails.
- It outlives its step. Helper processes the step started stay capped and
  pausable and are reused by other work. End the guard's group with the step.
- It pauses something that measures time, or a guest system that cannot take
  a clock jump. Keep those outside it.
- It refuses to start and the run records that as the step failing. Wait for
  headroom instead, with a limit.

If the platform has no way to cap and pause a group of processes, lower the
build tool's own parallelism.

Start anything expensive as late as possible and stop it as soon as its step
ends. A helper that idles under load misbehaves in ways that look like
product failures.

## Isolation between checkouts

- Each agent works in its own checkout. Derive the lab's names and storage
  from the checkout's path so two checkouts never share state.
- A fixed address means one lab per machine. Say so, and check it is free
  before starting.
- What the lab builds must not depend on the checkout's incidental state,
  such as file modes, the user's shell settings or files that happen to be
  present.
- A checkout that excludes secrets must still include every tracked file the
  existing tests need.

## Stopping what you started

Keep a handle to everything you start: a process id, a named unit, a
container name. Stop things by that handle. Never stop processes by a text
pattern that could match your own command, another checkout's lab or the
user's other work. Before touching a shared target by its address, confirm
it is yours by name.
