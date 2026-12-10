#!/bin/bash
# Assemble frame_*.png sequence into a palette-optimized GIF.
# Usage: make-gif.sh <frame-dir> <out.gif> [fps=12] [scale=480:270]
set -u
D=${1:?frame dir}; OUT=${2:?out.gif}; FPS=${3:-12}; SC=${4:-480:270}
ffmpeg -framerate "$FPS" -i "$D/frame_%04d.png" \
  -vf "scale=${SC}:flags=lanczos,split[s0][s1];[s0]palettegen=max_colors=128[p];[s1][p]paletteuse=dither=bayer:bayer_scale=3" \
  -y "$OUT" 2>&1 | tail -1
ls -la "$OUT" | awk '{print "wrote", $NF, $5, "bytes"}'
