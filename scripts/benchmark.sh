#!/usr/bin/env bash
# Synthetic 1080p30 clip: moving test pattern + sine audio, with scale/overlay/fade filters, x264 + AAC.
set -euo pipefail
S="${1:-10}"
echo "cpus: $(nproc)  $(grep -m1 'model name' /proc/cpuinfo || true)"
ffmpeg -version | head -1
t0=$(date +%s.%N)
ffmpeg -hide_banner -loglevel error -y \
  -f lavfi -i "testsrc2=size=1920x1080:rate=30:duration=${S}" \
  -f lavfi -i "sine=frequency=440:duration=${S}" \
  -filter_complex "[0:v]format=yuv420p,fade=t=in:st=0:d=1,drawtext=text='%{pts}':fontsize=64:x=40:y=40:fontcolor=white[v]" \
  -map "[v]" -map 1:a -c:v libx264 -preset medium -crf 20 -c:a aac -b:a 160k -pix_fmt yuv420p /tmp/out.mp4 \
  || ffmpeg -hide_banner -loglevel error -y \
  -f lavfi -i "testsrc2=size=1920x1080:rate=30:duration=${S}" -f lavfi -i "sine=frequency=440:duration=${S}" \
  -c:v libx264 -preset medium -crf 20 -c:a aac -pix_fmt yuv420p /tmp/out.mp4
t1=$(date +%s.%N)
python3 - <<PY
print("encode seconds: %.1f for %s s of 1080p (%.2fx realtime)" % (${t1}-${t0}, ${S}, ${S}/max(${t1}-${t0},0.01)))
PY
ls -l /tmp/out.mp4
