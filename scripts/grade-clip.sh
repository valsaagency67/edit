#!/usr/bin/env bash
# Corrige color de un clip suelto grabado en Apple Log (iPhone + Blackmagic Cam)
# y lo deja listo para redes: 1080x1920 (o 1920x1080), H.264, audio AAC.
#  - LUT Apple Log -> Rec.709 (scripts/applelog_709.cube)
#  - Look "noche/fiesta": un poco más de contraste y saturación, piel más
#    cálida y viñeta suave.
# Uso: scripts/grade-clip.sh <entrada.mov> <salida.mp4> [ancho:alto]
set -euo pipefail
IN=$1; OUT=$2; SIZE=${3:-1080:1920}
LUT="$(dirname "$0")/applelog_709.cube"
LOOK="eq=contrast=1.08:saturation=1.12:gamma=0.97,colorbalance=rs=0.02:bs=-0.03:rm=0.03:bm=-0.03:rh=0.01:bh=-0.02,vignette=angle=PI/5:mode=forward"
ffmpeg -nostdin -v error -stats -y -i "$IN" -map 0:v:0 -map 0:a:0 \
  -vf "scale=$SIZE:flags=lanczos,format=rgb48le,lut3d=$LUT:interp=tetrahedral,$LOOK,format=yuv420p" \
  -c:v libx264 -preset slow -crf 17 -maxrate 12M -bufsize 24M -profile:v high -level 4.1 \
  -colorspace bt709 -color_primaries bt709 -color_trc bt709 \
  -c:a aac -b:a 256k -movflags +faststart "$OUT"
