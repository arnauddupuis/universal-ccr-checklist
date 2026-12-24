# Copyright 2026 Arnaud Dupuis
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

"""Locate the printed 4x4 worksheet grid in an upright scan with classical OpenCV (no ML),
seeded by the OCR boxes of the header words, then crop the 12 handwritten cells.
Usage: find_cells.py full.png ocr.json outdir debug.png"""
import sys, json, cv2, numpy as np
img_p, ocr_p, outdir, dbg_p = sys.argv[1:5]
base = img_p.split("/")[-1].replace(".full.png", "")
img = cv2.imread(img_p); H, W = img.shape[:2]
items = json.load(open(ocr_p))["items"]
def find(txts):
    for it in items:
        if it["text"].strip() in txts: return it["box"]
mv, pct = find({"MV"}), find({"%"})
act = find({"Actual"})
assert mv and act, "header not found"
x0h, y0h = mv[0][0], min(mv[0][1], mv[1][1]); hh = mv[2][1] - mv[0][1]
x1h = (pct[2][0] if pct else act[2][0] + 3 * (act[2][0] - act[0][0]) / 2)
# generous region of interest around the table
rx0 = int(max(0, x0h - 3 * hh)); rx1 = int(min(W, x1h + 3 * hh))
ry0 = int(max(0, y0h - 1.0 * hh)); ry1 = int(min(H, y0h + 6.5 * hh))
roi = cv2.cvtColor(img[ry0:ry1, rx0:rx1], cv2.COLOR_BGR2GRAY)
bw = cv2.adaptiveThreshold(roi, 255, cv2.ADAPTIVE_THRESH_MEAN_C, cv2.THRESH_BINARY_INV, 51, 15)
h, w = bw.shape
hor = cv2.morphologyEx(bw, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_RECT, (w // 4, 1)))
ver = cv2.morphologyEx(bw, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_RECT, (1, h // 4)))
def peaks(profile, min_gap, thr):
    idx = np.where(profile > thr)[0]; groups = []
    for i in idx:
        if groups and i - groups[-1][-1] <= min_gap: groups[-1].append(i)
        else: groups.append([i])
    return [int(np.mean(g)) for g in groups]
ys = peaks(hor.sum(axis=1) / 255, 8, w * 0.35)
xs = peaks(ver.sum(axis=0) / 255, 8, h * 0.35)
print(base, "h-lines", len(ys), "v-lines", len(xs), ys, xs)
dbg = img[ry0:ry1, rx0:rx1].copy()
for y in ys: cv2.line(dbg, (0, y), (w, y), (0, 0, 255), 2)
for x in xs: cv2.line(dbg, (x, 0), (x, h), (0, 200, 0), 2)
cv2.imwrite(dbg_p, dbg)
ok = len(ys) == 5 and len(xs) == 5
cells = {}
if ok:
    names = ["mv_air", "written_expected", "mv_o2", "written_linearity"]
    for r in range(1, 4):
        for c in range(4):
            cw, ch = xs[c + 1] - xs[c], ys[r + 1] - ys[r]
            # margin: writing leaves its cell (analysis doc), keep a little context
            mx, my = int(0.06 * cw), int(0.18 * ch)
            X0, X1 = rx0 + xs[c] - mx, rx0 + xs[c + 1] + mx
            Y0, Y1 = ry0 + ys[r] - my, ry0 + ys[r + 1] + my
            p = f"{outdir}/{base}.r{r}.{names[c]}.png"
            cv2.imwrite(p, img[Y0:Y1, X0:X1]); cells[f"r{r}.{names[c]}"] = [X0, Y0, X1, Y1]
json.dump({"ok": ok, "roi": [rx0, ry0, rx1, ry1], "ys": ys, "xs": xs, "cells": cells}, open(f"{outdir}/{base}.grid.json", "w"))
