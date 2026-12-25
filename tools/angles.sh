#!/usr/bin/env bash
# Split the transparent angle sheets. First argument is the directory
# containing back.png, turn.png, hands.png and bough.png. Existing side views remain unchanged.
set -eu
out="$(dirname "$0")/../game/art/actor"
cut_sheet() {
  local sheet=$1 height=$2 i=0 name
  shift 2
  for name in "$@"; do
    convert "$sheet" -crop "512x512+$((i % 3 * 512))+$((i / 3 * 512))" +repage \
      -fuzz 8% -trim +repage +fuzz -filter Lanczos -resize "x$height" -strip -depth 8 "PNG32:$out/$name.png"
    i=$((i + 1))
  done
}
cut_sheet "$1/turn.png" 96 pump_angle shoe_angle slipper_angle pump_in shoe_in slipper_in
cut_sheet "$1/back.png" 222 away1 away2 away3 sailor_back shoe_away shoe_back
# The hand touching the armrest and the outstretched hand are wider.
for cell in "0 512 brush" "512 418 cheek" "930 606 brace" "0 512 clutch" "512 418 curl" "930 606 break_fall"; do
  read -r x width pose <<< "$cell"
  case "$pose" in
    brush|cheek|brace) y=0 ;;
    *) y=512 ;;
  esac
  convert "$1/hands.png" -crop "${width}x512+$x+$y" +repage \
    -fuzz 8% -trim +repage +fuzz -filter Lanczos -resize 128x144 -strip -depth 8 "PNG32:$out/$pose.png"
done
# Retain the open gaps between the petals on the foreground bough.
convert "$1/bough.png" -channel A -level '19%,91%' +channel -filter Lanczos \
  -resize 840x560 -strip -depth 8 -define png:color-type=6 "$out/../props/bough.png"
