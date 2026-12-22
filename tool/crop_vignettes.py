#!/usr/bin/env python3
"""Crops the story vignettes out of the owner's design grids in mockup/ into
assets/images/vignettes/<part>_<nn>.webp (4x upscaled) (part p1..p5, nn 01..32, row by row).
Grid 6 is skipped: its tiles carry number badges."""
import os
import cv2
import numpy as np
from PIL import Image

# 4x EDSR super-resolution (a deterministic model, it invents no detail):
# EDSR_x4.pb from https://github.com/Saafke/EDSR_Tensorflow, opencv-contrib 4.10.
SR = cv2.dnn_superres.DnnSuperResImpl_create()
SR.readModel(os.environ["EDSR_MODEL"])
SR.setModel("edsr", 4)
SHEETS = {"p1": ("d2ff48167f022ad1", 133), "p2": ("d2ff48167f022ad11", 129), "p3": ("d2366fe0d2bbd0ca", 123),
          "p4": ("e71cd7871b23aa021", 121), "p5": ("a16d7b2e4feb9b3b2", 134)}
XS = [40, 242, 443, 644]
os.makedirs("assets/images/vignettes", exist_ok=True)
for k, (f, y0) in SHEETS.items():
    im = Image.open(f"mockup/Gemini_Generated_Image_{f}.jpeg").convert("RGB")
    for i in range(32):
        r, c = divmod(i, 4); y = int(y0 + r * 125.7)
        # inset trims the rounded card border of the design sheet
        t = im.crop((XS[c] + 6, y + 7, XS[c] + 174, y + 84))
        up = SR.upsample(cv2.cvtColor(np.array(t), cv2.COLOR_RGB2BGR))
        Image.fromarray(cv2.cvtColor(up, cv2.COLOR_BGR2RGB)).save(
            f"assets/images/vignettes/{k}_{i+1:02d}.webp", quality=90)
