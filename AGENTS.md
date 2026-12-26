# Working on Temperance

The rules for anyone who changes this repository, person or assistant.

## Before you start

Read this page, `docs/ARCHITECTURE.md` and the source you will change, then:

- `docs/INPUT.md` for anything touched, clicked or typed
- [Itasca](https://github.com/Good-Input-Co/kadunce/blob/main/docs/ITASCA-VISUAL-LANGUAGE.md),
  the shared visual language, for anything a person sees

`docs/README.md` lists every other page. If you have the private Shuffle checkout
beside this one, read the plan and the task there too. Without it, say the plan
wasn't available.

## Rules

- Get the maintainer's agreement on behavior and looks before you build. Open an
  issue.
- Don't change behavior outside your task.
- Reproduce a bug before you fix it, and measure what causes it.
- One person or assistant changes the code. Others only review, or work on
  different files.
- Every input goes in `docs/INPUT.md`, which opens with the controls map. A
  README may repeat the map.
- Public text describes Temperance, without names, approvals or a story of the
  work. `tests/verify-public.py` checks it.
- Don't change licensing, the ABI, packaging, ownership, sizes or accessibility
  unless the task is about them.
- When you hand over a task, name the outcome, the pages that matter, the checks,
  when to stop, and what is already allowed.

## Git history

- Credit no AI assistant in commits. The `Commit credit` check enforces it.
- Commit freely on your own branch. Clean it up before you open or merge a pull
  request.
- Keep commits for separate behavior, architecture, migration or design
  decisions. Squash failed attempts, test repairs, typo fixes, CI retries and
  forgotten files into the commit they belong to.
- Aim for one to three meaningful commits. Don't combine unrelated changes to get
  there.
- Clean up before anyone installs or tests the branch, and don't rewrite it after
  that. What they test must be what merges.
- Never rewrite history already on `main`.

## Checks

Run `tests/verify.sh` before you call a change complete. It builds and runs the
tests, so it needs the packages in the README.
