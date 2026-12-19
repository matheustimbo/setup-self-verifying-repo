---
name: setup-self-verifying-repo
description: >-
  Builds a self-verifying development lab for coding agents in any codebase,
  whatever it ships (web app, API, CLI, library, mobile or desktop app, data
  pipeline, infrastructure): one command brings the product up locally with
  synthetic data and faked external services, tests run in layers, one flow
  crosses every surface the product has, measurements are recorded, and a
  single verify command writes evidence that a deterministic audit can
  re-check offline. Use before feature work when the user asks for an
  environment where agents develop, test, measure and prove their own work
  ("ambiente para agentes", "make verify", "quality gates", "self-verifying
  setup", "agents should verify their own work with evidence"), when moving
  such a lab to another machine or OS, or when a verify run is flaky and
  needs hardening.
---

# Set up a self-verifying repository

The goal is a codebase where an agent can change code, run one command, and
hand a reviewer evidence that a machine can re-check. The lab comes before the
features. It is done when a verify run passes on the exact commits you publish
and an audit of a tampered copy of that evidence fails.

This skill fixes the contract and the reasoning. It names no tool on purpose.
Choose every tool by looking at what the codebase already uses and at current
documentation on the day you build the lab. `examples/case-notes.md` shows one
dated instance. Treat it as a story, never as instructions.

Read `references/gates.md` before writing the audit, `references/machines.md`
before running anything heavy or borrowing another machine, and
`references/pitfalls.md` before the first full run.

## The contract

Five entry points at the root, in whatever build tool the codebase has. Keep
existing names if they exist.

| Entry point | Does | Must hold |
|---|---|---|
| up | Starts everything the product needs to run | No production data, credential or destination. Safe to repeat. |
| reset | Recreates the lab's own state | Deletes only what this checkout created. |
| quality | Tests the verifier itself | Fast, needs nothing running, runs in CI on every change. |
| verify | Runs every layer and writes an evidence folder | Refuses uncommitted changes. Stops at the first failure. A new folder per run. |
| audit | Re-derives the verdict from an evidence folder | Needs nothing running. Fails when the code or the evidence changed. |

verify is quality, then the steps in order, then the report, then the audit.
The verdict says FAIL from the first line of the run and flips to PASS only
after the audit passes. A product with nothing to start, such as a library,
still has all five. Its up and reset are trivial.

## Surfaces

A surface is any place a user or another system meets the product. List them
before anything else, because every later phase is "for each surface".

| If the product has | Running it for real means |
|---|---|
| A network API | Requests against the started service, checked against a contract |
| A web interface | A real browser engine, headless, driving the page |
| A command line | The built binary invoked as a user would, with its output and exit code captured |
| A library or SDK | A small consumer project that installs the built package and calls it |
| A mobile or desktop app | The built app on a simulator, emulator or the host, driven through its interface |
| A batch or data job | The job over a fixture dataset, with its output compared |
| Infrastructure definitions | A plan or an ephemeral environment, never a shared one |
| Something else | Whatever a user does with it, automated, leaving an artifact |

A surface the current machine cannot run is still in scope. See
`references/machines.md`.

## Phases

1. **Survey.** For each repository: real stack and versions from lock files,
   how it runs today, which tests and CI exist, where data and secrets come
   from, what reaches production, and the list of surfaces. Write it to a plan
   document in the codebase. List what would need an account, a cloud project
   or a third-party sandbox. Do not create those. Ask.
2. **Isolate.** Bring the product up from zero with synthetic data. Put every
   external dependency behind a fake with each outcome scripted, including
   the failures and the asynchronous ones. An open product decision, such as
   which provider to use, becomes an interface so the choice can change later.
3. **Pick one flow.** Choose the shortest path that crosses every surface.
   Each hop must read its input from an artifact the previous hop produced,
   such as a response, a file, a rendered code read back from a capture.
   Never hard-code the value in the test. With one surface, the flow is one
   complete user task.
4. **Layer the tests.** Fast isolated tests, contract tests at each boundary,
   component tests, the end-to-end flow. Prefer what the codebase already
   uses. Add a tool only for a layer nothing covers, and say why.
5. **Measure.** Pick the numbers this product is judged by, such as
   responsiveness, startup, throughput, size, coverage, static analysis.
   Store raw samples. Follow `references/gates.md` on what a number may claim.
6. **Write verify and audit.** Start from `scripts/verify-skeleton.sh` and
   `scripts/revisions.sh`. Then write the audit and a quality suite that
   feeds it bad evidence.
7. **Prove it.** Run verify on committed code. Copy the evidence, tamper with
   one thing per gate, and confirm the audit rejects each copy. Run the audit
   on the untouched copy with everything stopped.
8. **Review, then publish.** Get an independent adversarial review of the
   verifier before publishing. Its question is "how does this pass while the
   product is broken". Open change requests. Never merge or deploy.
9. **Document for agents.** One instructions file per repository and one at
   the root: how to bring up, test, measure, and what to attach before asking
   for review.

## Rules that do not bend

- Nothing from production: no data, no account, no credential, no real
  charge, no real message. A file that carries production identifiers stays
  out of what the lab builds and runs.
- Evidence names the code. Record every repository's revision at the start
  and have the audit compare it with the current checkout.
- Keep the first red result. A failed run stays on disk with a one-line note
  of the cause. Fix the cause, commit, run again in a new folder.
- Never weaken a gate to pass your own change. No removed tests, lowered
  floors or replaced references.
- A failed setup step stops the run before anything writes to a running
  service. A shared address can belong to another checkout's lab.
- Report what ran. A step done by a different means than the documented one
  is declared in that step's log and in the change request.
- A step the machine cannot run fails with a message that says what is
  missing. It never passes by skipping.
- Leave nothing behind: processes, containers, tunnels, borrowed devices,
  remote folders.
- Heavy work respects the machine and the other work on it.

## What the reviewer gets

The report, the revisions, logs of failures, the measurements with their raw
samples, an artifact per surface of the flow next to its reference when one
exists, and the audit output. Never build output, credentials or another
session's logs. State what the lab does not cover and which tests are
excluded.

## Reply

Say what passed and what failed with the real numbers, where the evidence is,
what the review found, what is missing, and what depends on the user or their
client.
