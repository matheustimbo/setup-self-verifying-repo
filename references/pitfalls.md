# Pitfalls, by symptom

| Symptom | Cause | Fix |
|---|---|---|
| Verify is green but nobody can tell what was tested | Evidence records the base revision while the change sits uncommitted | Refuse uncommitted changes. Record every revision. The audit compares. |
| A red run wrote into another checkout's lab | Steps continued after a failed setup on a shared address | Stop at the first failure. Nothing launches after a failed setup. |
| Passing verdict with a broken report | Verdict written before the report and the audit | Write FAIL first. Flip only after the audit passes. |
| Audit passes with part of the evidence removed | The audit trusts the report instead of recomputing | Each gate recomputes from raw files. Run the tampered-copy test. |
| Works on the first machine, fails to start on the next | The build inherited something incidental from the checkout or the machine | Make the build state what it needs explicitly. |
| Existing tests stop compiling only in the lab's checkout | The lab's checkout excludes a tracked file they need | Include it. Keep it out of what the lab runs instead. |
| A helper is alive, idle and never becomes ready | It is waiting for a capability the machine does not offer in this session | Read its own log. Give it the capability or choose a mode that does not need it. |
| The first assertion fails though the product shows the right state | Something from the environment covers or delays the product | Start helpers late, wait for a real readiness signal, not the first one that reports up. |
| The driver cannot find its target | The target lives where that driver does not look | Use a driver that can reach it for the same steps. Declare it. |
| A driver cannot attach | Your own earlier inspection session still holds the target | Close your session. Leave the target running. |
| A step never resumes | The guard's resume threshold is below the machine's idle value | Thresholds from observation. Time limit on a paused step. |
| Later work on the machine is slow or hangs, in any project | Helper processes left inside a capped, pausable group | End the group when the step ends. |
| A step fails with "not started" | The guard refused instead of waiting | Wait for headroom, with a limit. |
| A measurement times out or looks terrible | It was paused or throttled mid-sample | Keep measurements outside the guard. |
| A flaky step passes on retry | Retry hid a real race, or an outside dependency dropped briefly | Find which. Retry only the outside call, and only a few times. |
| Publishing is refused for the CI definitions | The credential lacks that permission | Ask the user to grant it through the forge's own flow. Do not park the files somewhere inactive and call CI done. |
| CI is green and nothing ran | No checks are configured, or the job is skipped by design | Report "no checks" and "skipped" as such, never as passing. |
| Delegated reviewers never start | The provider did not start them | Cancel and replace with another reviewer. Do not wait. |
| Your own shell dies mid-command | A stop-by-pattern matched your own command | Stop things by handle. See `machines.md`. |

## Questions an independent review should answer

1. Can the run report a pass for code other than the revisions it names?
2. Can a step be skipped, or fail, and the verdict still pass?
3. Does a failure in setup stop everything that would write to a service?
4. Does each gate recompute from raw evidence, and has each been seen failing?
5. Can the flow pass against the wrong instance, the wrong record or stale
   data?
6. What survives the run on this machine and on any borrowed one?
7. Can the lab reach anything outside the machines it names?
8. Does anything touch a target that may belong to someone else?
