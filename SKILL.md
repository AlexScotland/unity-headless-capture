---
name: unity-headless-capture
description: Run a Unity project headlessly on Linux and capture it visually - license acquisition (incl. Google-auth sign-in), virtual display, play-mode frame recording, GIF assembly. Use when an agent must see/record a Unity game without a human at a GUI.
homepage: https://github.com/AlexScotland/dsh-skill-unity-headless-capture
---

# Unity headless capture

Everything needed to **see a Unity game running** on a machine with no display and no
human: Xvfb + software GL, headless licensing, play-mode frame recording, GIF assembly.
Born from the Rideshare/Shift "Shift" project; the worked example runbook lives at
`docs/headless-capture.md` in that repo.

## When to use

- An agent needs visual feedback from a Unity project it can't open interactively.
- CI wants play-mode screenshots/GIFs of a Unity game.
- A new machine needs to license Unity Personal headlessly (Google-auth accounts included).

## Quick start

```bash
S=~/.dsh/skills/unity-headless-capture/scripts
$S/env-check.sh                 # installs Xvfb/ffmpeg/xdotool if missing; reports editor, auth, entitlements
$S/auth-login.sh                # prints sign-in URL; human completes it in ANY browser with their Unity session (~2 min window)
$S/activate-seat.sh             # claims the Personal seat on this machine from the saved token
$S/run-capture.sh <project> 15  # headless editor: open scene, play, record frames (project needs the bootstrap template)
$S/make-gif.sh <project>/Captures/<session> out.gif 12 480:270
```

## Project-side requirement

`run-capture.sh` drives play mode through `scripts/templates/AgentAutoPlayBootstrap.cs`
(copy it into `<project>/Assets/Editor/`). It is env-gated (`AGENT_AUTOCAPTURE=1`):
inert on human machines, enters play mode, attaches a frame recorder, stops after N
seconds. Frame recorder + camera tagging requirements are project-specific — see the
Rideshare example (scene camera must be tagged `MainCamera` or `Camera.main` is null
and recorders capture nothing).

## Licensing headless (the hard part)

Unity Personal + Google sign-in means no password, so `--username/--password`
activation is dead. Working recipe, in order: `unity auth login --insecure-storage`
(the container has no keyring; that error message names the fix itself) → human opens
the printed sign-in URL in a browser that already has their Unity/Google session →
app-linking channel hands the session back server-side → token lands in
`~/.local/share/unity-keyring/credentials.json` → `activate-seat.sh` feeds it to the
bundled `Unity.Licensing.Client --activate-all --include-personal`. Gotchas:
licenses are machine-bound (never copy `.ulf` between machines); the sign-in wait
window is ~2 minutes; the Linux editor GUI has no login UI (dead-ends at a dialog);
one editor per project at a time (clear `Temp/UnityLockfile` after `kill -9`).

## Rules of the road

- **Run `secret-scan.sh` on any repo before publishing it** (worktree + history +
  untracked sweep). License backups and keyring files stay outside git, always.
- Scene source of truth in generated-Unity projects is the scene generator, never
  hand-edited `.unity` files.
- Serialize capture runs; two editors on one project fight over the lock.