#!/bin/bash
n=$1; cd "${WORK:?folder holding women.pdf, tess/tessdata/ara.traineddata and wp/}"
[ -s wp/o$n.txt ] && exit 0
pdftoppm -r 300 -gray -f $n -l $n -png women.pdf wp/p$n && f=$(ls wp/p$n-*.png | head -1)
OMP_THREAD_LIMIT=1 TESSDATA_PREFIX=$PWD/tess/tessdata tesseract $f wp/o$n -l ara --psm 6 >/dev/null 2>&1
rm -f $f
