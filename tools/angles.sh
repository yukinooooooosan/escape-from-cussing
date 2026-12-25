#!/usr/bin/env bash
# Split the transparent angle sheets. First argument is the directory
# containing back.png, turn.png, hands.png, bough.png reader.png, watch.png,
# caller.png, stepper.png and guest.png. Existing side views remain unchanged.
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
# The reaching toe crosses the centre line of the paper.
for cell in "8 715x512+0+0" "9 766x512+770+0" "10 916x512+0+512" "11 620x512+916+512"; do
  read -r index crop <<< "$cell"
  convert "$1/reader.png" -crop "$crop" +repage -channel A -level '29%,94%' +channel \
    -trim +repage -filter Lanczos -resize x455 -strip -depth 8 "PNG32:$out/../people/reach$index.png"
done
# Match the lit contour of the original face and preserve the flyaways.
for k in 1 2 3; do
  convert "$1/watch.png" -crop "724x724+$(((k-1)*724))+0" +repage \
    -channel A -level '9%,96%' +channel -trim +repage -filter Lanczos -resize x300 \
    -strip -depth 8 "PNG32:$out/../people/watch$k.png"
done
# Four different exposures of the same figure across one sheet.
people_sheet() {
  local file=$1 group=$2 height=$3 count=$4 index=$5
  local width x k
  width=$(identify -format %w "$file")
  for ((k=0;k<count;k++)); do
    x=$((k*width/count))
    convert "$file" -crop "$(((k+1)*width/count-x))x+${x}+0" +repage \
      -channel A -level '32%,96%' +channel -trim +repage -filter Lanczos -resize "x$height" \
      -strip -depth 8 "PNG32:$out/../people/$group$((index+k)).png"
  done
}
people_sheet "$1/caller.png" hawk 457 4 3
# Keep the shoe at column 418 on the second body.
for cell in "4 0 417" "5 417 601" "6 1018 465" "7 1483 500"; do
  read -r index x w <<< "$cell"
  convert "$1/stepper.png" -crop "${w}x+$x+0" +repage -channel A -level '26%,96%' +channel \
    -trim +repage -filter Lanczos -resize x391 -strip -depth 8 "PNG32:$out/../people/rise$index.png"
done
# Seated, hand to the mattress, lift, second step.
for cell in "3 0 464" "4 464 479" "5 943 553" "6 1496 676"; do
  read -r index x w <<< "$cell"
  convert "$1/guest.png" -crop "${w}x+$x+0" +repage -channel A -level '22%,95%' +channel \
    -trim +repage -filter Lanczos -resize x416 -strip -depth 8 "PNG32:$out/../people/guest$index.png"
done
