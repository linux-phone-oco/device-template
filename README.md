# Device template

**A new phone's lab is `device.toml`, parts for osfact, a kernel list and one flow.** Use this template to make
`VENDOR-CODENAME-lab`. The phone is facts in [`device.toml`](device.toml); what its images hold is parts, the phone's
own in [`parts/`](parts/README.md) and those every phone shares in
[lab-tools](https://github.com/linux-phone-oco/lab-tools); its kernel is a list of topic branches in
[`kernel/`](kernel/README.md). The tools are named and pinned, never copied.

## The one flow

The default the phone starts is **N**, the newest composition proven on it. Each step changes one thing (docs decision
[2026-12-23-the-default-is-the-newest-proven-composition](https://github.com/linux-phone-oco/docs/blob/main/docs/decisions.md)):

1. **Compose** N plus one change: the proven kernel list plus the one topic, or the proven parts plus the one new part
   (`rhizoid assemble`, `osfact pack`). The candidate is `[images.proven-N+1]` with `unproven_part`.
2. **Try it from memory**: nothing is written to the phone, and the lease holds the watchdog only while the lab machine
   renews it (`image-install`, `lpoco-lease-petter`). A try never marks the stored default.
3. **Judge it by health against N**: the phone's health check (`lpoco-health`, with this lab's own checks) says healthy
   with 0 fail and no check worse than N's.
4. **Write it as the default** and read it back; the states move: the topics known-good with their run, the part's run in
   `[[composition]]`, `[images.proven-N+1]`, N-1 kept on the lab machine. The first write to a phone passes a gate
   first (docs decision 2026-12-23-the-gate-to-the-first-write-is-quality).

The judge against N and the promotion are not yet one command: lab-tools items `devlab-judges-against-n` and
`promote-procedure`. Until then each lab's own `procedures/` run them.

## Start

1. **Use this template**, name it `VENDOR-CODENAME-lab`.
2. Fill `device.toml` (every value marked `CHANGE`; `[health]` says what the phone has and lacks) and `kernel/topics.toml`.
   A `#> ` line is a table the phone does not have yet.
3. Put the phone user's password in `~/.config/devlab/CODENAME/password` (mode 600) on the lab machine.
4. `make land-check` is what CI checks. The labs that do this today:
   [google-walleye-lab](https://github.com/linux-phone-oco/google-walleye-lab) and
   [surya-lab](https://github.com/linux-phone-oco/surya-lab); they are examples, not the mould.

## The base

A device made from this template has its own open base (tad, `data/`): its queue, tries, measurements, decisions,
research and parts. `make setup` installs tad and `ikb`; `ikb --help` lists what can be recorded, `ikb help RECORD`
how. The standing tables follow [grenudi/ideal-knowledge-base](https://github.com/grenudi/ideal-knowledge-base)
(`idealkb.toml`); the device's own are in `tables.toml`. Fill the device (`ikb device ...`) and declare what is
claimed of each part (`ikb part`: status, evidence, date) - [linux-phone-oco/docs](https://github.com/linux-phone-oco/docs)
pulls `parts` (contract in `devicebase.toml`) and derives the device's support status from them; it types nothing of
its own. The phone's queue is `tad q phone-queue`, its keeper's next item `tad q phone-next`; `lpoco lab gather` files runs
with the `test-run` record. Keep the template's own `data/` empty: a new device starts with no rows.

## Followed and made once

Every file here is one of three kinds. **Followed**: laid by `bin/follow.sh` of ideal-knowledge-base, at the release a pin
file names - the standing statements and tables from [grenudi/ideal-knowledge-base](https://github.com/grenudi/ideal-knowledge-base)
(`idealkb.toml`), the device layer (the phone's statements and the `devices`, `parts`, `test_runs` and `test_results` tables) from
[linux-phone-oco/docs](https://github.com/linux-phone-oco/docs) (`devicebase.toml`, folder `device-layer/` there). This template
follows them like any device base; change a followed file at its source, not here. **Made once**: the seed listed in
`made-once`, laid when a base is made from this template and then the base's own. **Data**: `data/`.

## Map

A lab made from this template has these top-level folders; each has a README saying what belongs in it.
Add a folder only with its README and a line here (`make layout` holds the two together).

| folder or file | what it is |
|---|---|
| `device.toml` | the phone as facts, and the flow's state: N, N-1 and the candidate |
| `kernel/` | what the kernel is made of: `topics.toml` (`[lists.proven]` and a list for each candidate) and config fragments |
| `parts/` | the phone's own osfact parts; `parts/lab/` holds only this lab's values |
| `procedures/` | the phone's own runs, one command each, and their steps crate |
| `tests/` | checks by where they run: ci, host (the lab machine), health (the phone), fixtures (captured phone text); no results |
| `research/` | the material behind research rows, `research/ABOUT/DATE/`; no tool is to read it, but for a run's plan (research/README.md) |
| `data/`, `queries/`, `records/` | the base: its rows, its named queries and records |
| `tables.toml`, `idealkb.toml`, `devicebase.toml`, `oco.toml` | the base's schema, pins and mark |
| `bin/` | the base's small install and check scripts |

A lab adds these only when it has something for them, each with its README and its line here: tools, the lab's own programs
where no shared tool does the job; debian, packages the distribution lacks.

Never at the top: run logs, built images, worktrees, copies of other repositories. The whole project's map:
[linux-phone-oco/docs MAP.md](https://github.com/linux-phone-oco/docs/blob/main/MAP.md).

## Licence

[0BSD](LICENSE).
