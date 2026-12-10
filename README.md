# unity-headless-capture

**Run a Unity project headlessly on Linux and see it with your agent's eyes.**
License acquisition (Google-auth accounts included), virtual display, play-mode frame
recording, and GIF assembly — packaged as a skill any agent can load.

![driving](https://raw.githubusercontent.com/AlexScotland/Rideshare/feat/visual-feedback-loop/rideshare-drive.gif)

*The GIF above was captured end-to-end by an agent on a headless container: editor
licensed itself, opened the scene, entered play mode, drove the car with synthetic
WASD input, recorded 191 frames, and assembled them. No human touched the machine.*

## Why this exists

Giving an agent "eyes" on a Unity game sounds trivial and is not. The traps are
mechanical and expensive to rediscover: Unity Personal + Google sign-in has **no
password** to pass to headless activation; the Linux editor GUI has no login UI;
containers have no keyring; licenses are machine-bound; the sign-in window is ~2
minutes; and a scene camera tagged `Untagged` makes `Camera.main` null, so every
frame recorder silently captures nothing. All of that is encoded here as scripts and
one runbook, so the next agent spends minutes, not hours.

## What's in the box

| File | What it does |
|---|---|
| `SKILL.md` | Agent-facing skill: when to use it, quick start, gotchas |
| `scripts/env-check.sh` | Installs Xvfb/ffmpeg/xdotool if missing; reports editor, auth, entitlements, Xvfb |
| `scripts/auth-login.sh` | Headless Unity sign-in for Google-auth accounts (prints URL, waits, verifies) |
| `scripts/activate-seat.sh` | Claims the Personal seat from the saved token, never echoing it |
| `scripts/run-capture.sh` | Headless editor: open scene, play mode, record frames (project-side hook required, see below) |
| `scripts/make-gif.sh` | Frame sequence → palette-optimized GIF |
| `scripts/secret-scan.sh` | Sweeps a repo (worktree + history + untracked) for tokens before you publish anything |
| `scripts/templates/AgentAutoPlayBootstrap.cs` | Env-gated Unity editor script: `AGENT_AUTOCAPTURE=1` → auto play + record |

## Install

**DSH:** clone into the skills directory and it appears in the agent's catalog:
```bash
git clone https://github.com/AlexScotland/dsh-skill-unity-headless-capture ~/.dsh/skills/unity-headless-capture
```

**Claude Code / other Agent-Skills harnesses:** `SKILL.md` uses the standard
name/description frontmatter convention — clone into your harness's skills directory
(e.g. `~/.claude/skills/unity-headless-capture`).

**Any harness, CI, or bare shell:** the scripts are plain bash + python3 with no
dependencies beyond the box's package manager. Clone anywhere and run them directly.

## Quick start

```bash
S=scripts
$S/env-check.sh                                  # deps + status (installs Xvfb/ffmpeg/xdotool if needed)
$S/auth-login.sh                                   # prints sign-in URL; complete it in a browser with your Unity session
$S/activate-seat.sh                                  # claims the seat on this machine
cp $S/scripts/templates/AgentAutoPlayBootstrap.cs <your-project>/Assets/Editor/
$S/run-capture.sh <your-project> 15                # headless play-mode capture
$S/make-gif.sh <your-project>/Captures/<session> out.gif
```

## Requirements

- Linux with `Xvfb`, `ffmpeg`, `xdotool`, `curl`, `python3` (apt names match)
- Unity 6000+ editor extract (or a Hub install path; `env-check.sh` finds both)
- A Unity account — Personal is fine. **The license seat is machine-bound:** never
  copy `.ulf` files between machines; re-activate per machine instead.
- ~10 GB disk for the editor extract

## Project-side notes

- `run-capture.sh` drives play mode through the bootstrap template; copy it into your
  project once. It is env-gated, so it is inert on human machines.
- Your scene's main camera must be tagged `MainCamera`, or `Camera.main` is null and
  recorders capture zero frames (the classic silent failure).
- Generated-Unity projects: keep the scene generator as source of truth, not hand-edited
  `.unity` files.

## Ground rules

- Run `scripts/secret-scan.sh` on any repo **before** publishing it.
- Keep license backups and keyring files outside git, always.
- One editor per project at a time; clear `Temp/UnityLockfile` after `kill -9`.

## Provenance

Built and proven on the Rideshare/"Shift" co-op rideshare game (Unity 6): the camera-tag
fix, the headless capture loop, and the first agent-captured driving GIF shipped in
[AlexScotland/Rideshare PR #2](https://github.com/AlexScotland/Rideshare/pull/2), whose
`docs/headless-capture.md` is the long-form runbook this skill summarizes.

## License

MIT — see `LICENSE`.