# setup-self-verifying-repo

An agent skill that builds a self-verifying development lab in any codebase:
one command brings the product up locally with synthetic data and faked
external services, tests run in layers, one flow crosses every surface the
product has, measurements are recorded, and a single verify command writes
evidence that a deterministic audit can re-check offline.

It fixes a contract and a way of reasoning. It names no tool. Start at
[SKILL.md](SKILL.md).

## Install

Clone into the skills folder your agent reads, for example:

```sh
git clone https://github.com/matheustimbo/setup-self-verifying-repo ~/.claude/skills/setup-self-verifying-repo
```

## Layout

- `SKILL.md`: the contract, the phases and the rules.
- `references/`: gates, machines and pitfalls, read when the topic comes up.
- `scripts/`: a verify skeleton and a revisions recorder to copy into a codebase.
- `examples/`: one dated case and one resource guard. History, not instructions.
