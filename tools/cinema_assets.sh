#!/bin/bash
# Pass the two transparent cast sheets and two full-width concept paintings.
set -eu
out="$(dirname "$0")/../game/art/reel"
mkdir -p "$out"
cut_part(){
 convert "$1" -crop "$2" +repage -channel A -level '16%,94%' +channel -fuzz 6% -trim +repage +fuzz -resize "x$3" -strip -depth 8 "PNG32:$out/$4.png"
}
i=0
for item in jacket back turn crop crop_angle master; do
 cut_part "$1" "512x512+$((512*(i%3)))+$((512*(i/3)))" 320 "$item"
 i=$((i+1))
done
for i in {0..7}; do
 if [ "$i" -eq 6 ]; then cut_part "$2" "407x437+913+444" 230 "man6"; continue; fi
 cut_part "$2" "443x437+$((443*(i%4)))+$((444*(i/4)))" 230 "man$i"
done
convert "$3" -crop 1672x456+0+0 +repage -fill black -draw 'rectangle 259,36 1415,455' -resize 1280 -strip "$out/house.png"
convert "$3" -crop 373x110+648+829 +repage -strip "$out/chair.png"
convert "$4" -virtual-pixel black -define distort:viewport=260x480+0+0 -distort Perspective '1385,116 0,0 1505,110 259,0 1490,336 259,479 1373,330 0,479' +repage -strip "$out/latch.png"
