# Deterministic gates

The audit is a program that reads one evidence folder and prints a list of
named gates, each pass or fail with a reason. It exits non-zero if any gate
fails. It starts nothing. Write each gate as a pure function over file
contents so the quality suite can call it with bad input.

## Gates worth having

Keep the ones that apply to the product's surfaces. Add one per kind of
artifact the flow produces.

| Gate | Checks | Rejects |
|---|---|---|
| revisions | Recorded revisions equal the current checkout, nothing uncommitted | Evidence from other code |
| steps | The exact list of steps, in order, each passed | Skipped, repeated, reordered or failed steps |
| tests | Counts parsed from the raw test output meet the known suite | Empty, reduced or skipped suites |
| coverage | The raw coverage data includes the code under change and matches the number reported | A stale or edited summary |
| measurements | Statistics recomputed from raw samples equal the reported ones | Edited summaries |
| flow | The value read from each hop's artifact maps to one new record, tied to what the first hop created, in the system's final state | A flow that passed against the wrong instance or reused old data |
| artifacts | Each required capture, output or file exists exactly once, is well-formed and is not trivially empty | Blank, missing or duplicated artifacts |
| builds | Each build exists and its recorded size is a positive number | Missing builds |

"Well-formed and not trivially empty" depends on the artifact: an image has
plausible dimensions and more than one colour, a recording has a duration and
more than one frame, a command's output has the expected structure, a data
file has rows.

## Negative controls

A gate you have not seen fail is not a gate. Keep two kinds of proof:

1. Tests in quality that call each gate with evidence that should fail.
2. A tampered copy of a real passing run, one change per gate, for example a
   different revision, a removed summary, a swapped value, a truncated file.
   The audit must reject every change and name the right gate.

Also test the verifier's control flow with stubbed commands: a failed setup
launches nothing after it, a broken report cannot leave a passing verdict,
uncommitted changes are refused before any step.

## What a number may claim

- Record the unit, the sample count, warm-up, the machine's load and whether
  the run was throttled. A number taken on a busy machine is not comparable
  with one taken idle.
- Never pause or throttle a measurement. A step that measures time runs
  outside any resource guard.
- A debug or lab build measures the lab, not the product. Say so in the
  report.
- Coverage of the lab's own entry points is not coverage of the product.
  Report both apart.
- A capture documents that the flow ran. It attests fidelity to a design only
  if a comparison gate exists.

## Defects a first version usually has

- A check and a write done as separate operations. Make the write conditional
  on the state it checked, and test the interleaving.
- An input that stays editable while its request is pending, so the answer
  for one value lands next to another. Lock it while waiting.
- A faked asynchronous callback with no idempotency, so a retry creates a
  second effect.

## Next steps to offer once the base holds

Identity per test so a removed test is detected, coverage of the change
instead of the total, protection of the verifier's own files from the
candidate change, regression against references, and authorization tests.
