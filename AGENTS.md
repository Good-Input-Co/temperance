# Working on Temperance

The rules for anyone who changes this repository, person or assistant.

## Before you start

Read this page, `docs/ARCHITECTURE.md` and the source you will change, then:

- `docs/INPUT.md` for anything touched, clicked or typed
- [Itasca](https://github.com/Good-Input-Co/kadunce/blob/main/docs/ITASCA-VISUAL-LANGUAGE.md),
  the shared visual language, for anything a person sees

`docs/README.md` lists the rest. With the private Shuffle checkout beside this one,
read the plan there too. Without it, say the plan wasn't available.

## Rules

- Get the maintainer's agreement on behavior and looks before you build. Open an
  issue, with a picture if people see it.
- Change only what was asked for, above all in licensing, the ABI, packaging,
  sizes and accessibility. Report the rest.
- Nothing merges until the maintainer has accepted it on their own PC, even when
  every test passes. If it can't be seen there, say so and how you tried it, and
  wait for a yes.
- Reproduce a bug before you fix it, and measure what causes it.
- One person or assistant changes the code. Others only review.
- Every input goes in `docs/INPUT.md`, which opens with the controls map. A
  README may repeat the map.
- Public text describes Temperance, without names, approvals or a story of the
  work. `tests/verify-public.py` checks it.
- Hand over a task with its outcome, pages, checks, limits and when to stop.

## Git history

- Credit no AI assistant in commits. The `Commit credit` check enforces it.
- Commit freely on your own branch. Clean it up before a pull request.
- Keep commits for separate behavior, architecture, migration or design
  decisions. Squash failed attempts, test repairs, typo fixes, CI retries and
  forgotten files into the commit they belong to.
- Aim for one to three meaningful commits.
- Clean up before anyone installs or tests the branch, and don't rewrite it after
  that. What they test must be what merges.
- Never rewrite history already on `main`.

## Checks

Run `tests/verify.sh` before you call a change complete. It needs the
packages in the README.
