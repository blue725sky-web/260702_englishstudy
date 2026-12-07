#!/usr/bin/env bash
# 全パーツをSTLに書き出す（OpenSCAD 2021.01 以降）
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p stl
for p in tank lid cap shutter; do
  echo "== $p"
  openscad -D "part=\"$p\"" -o "stl/$p.stl" reed_diffuser.scad
done
true

# イメージ画像（任意・要GUI環境 or xvfb-run）
R="${RENDER:-}"   # 例: RENDER=xvfb-run ./export_stl.sh
mkdir -p img
$R openscad -D 'part="assembly"' -D 'cutaway=false' --imgsize=1200,1200 --camera=0,0,33,62,0,30,190 --colorscheme=Tomorrow --render -o img/assembly.png reed_diffuser.scad || true
$R openscad -D 'part="assembly"' -D 'cutaway=true'  --imgsize=1200,1200 --camera=0,0,33,85,0,90,160 --viewall --autocenter --colorscheme=Tomorrow -o img/assembly_cutaway.png reed_diffuser.scad || true
$R openscad -D 'part="exploded"' --imgsize=900,1400 --viewall --autocenter --camera=0,0,0,70,0,30,0 --colorscheme=Tomorrow -o img/exploded.png reed_diffuser.scad || true
for p in tank lid cap shutter; do
  $R openscad -D "part=\"$p\"" --imgsize=900,900 --viewall --autocenter --camera=0,0,0,55,0,25,0 --colorscheme=Tomorrow -o "img/$p.png" reed_diffuser.scad || true
done
