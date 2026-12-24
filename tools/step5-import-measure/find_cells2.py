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
seeded by the OCR boxes of the header words; rectify it (perspective) and crop the 12 handwritten cells.
Usage: find_cells2.py full.png ocr.json outdir debug.png"""
import sys, json, cv2, numpy as np
img_p, ocr_p, outdir, dbg_p = sys.argv[1:5]
base = img_p.split("/")[-1].replace(".full.png", "")
img = cv2.imread(img_p); H, W = img.shape[:2]
items = json.load(open(ocr_p))["items"]
def find(txts):
    for it in items:
        if it["text"].strip() in txts: return it["box"]
mv, act = find({"MV"}), find({"Actual"})
assert mv and act, "header not found"
hh = mv[2][1] - mv[0][1]
cy = (mv[0][1] + mv[2][1]) / 2
rx0 = int(max(0, mv[0][0] - 4 * hh)); rx1 = int(min(W, act[2][0] + 8 * hh))
ry0 = int(max(0, mv[0][1] - 1.5 * hh)); ry1 = int(min(H, mv[0][1] + 7 * hh))
roi = cv2.cvtColor(img[ry0:ry1, rx0:rx1], cv2.COLOR_BGR2GRAY)
bw = cv2.adaptiveThreshold(roi, 255, cv2.ADAPTIVE_THRESH_MEAN_C, cv2.THRESH_BINARY_INV, 51, 15)
L = int(1.3 * hh)
hor = cv2.morphologyEx(bw, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_RECT, (L, 1)))
ver = cv2.morphologyEx(bw, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_RECT, (1, L)))
grid = cv2.dilate(cv2.bitwise_or(hor, ver), np.ones((5, 5), np.uint8))
n, lab, stats, _ = cv2.connectedComponentsWithStats(grid)
mx_, my_ = int((mv[0][0] + mv[2][0]) / 2 - rx0), int(cy - ry0)
best = max((i for i in range(1, n) if stats[i, 0] <= mx_ <= stats[i, 0] + stats[i, 2] and stats[i, 1] <= my_ <= stats[i, 1] + stats[i, 3]),
           key=lambda i: stats[i, 4])
mask = (lab == best).astype(np.uint8) * 255
cnt = max(cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)[0], key=cv2.contourArea)
hull = cv2.convexHull(cnt)
quad = None
for eps in (0.01, 0.02, 0.03, 0.05, 0.08):
    ap = cv2.approxPolyDP(hull, eps * cv2.arcLength(hull, True), True)
    if len(ap) == 4: quad = ap.reshape(4, 2).astype(np.float32); break
assert quad is not None, "grid outline is not a quadrilateral"
s = quad.sum(1); d = quad[:, 0] - quad[:, 1]
tl, br, tr, bl = quad[s.argmin()], quad[s.argmax()], quad[d.argmax()], quad[d.argmin()]
TW = int(max(np.linalg.norm(tr - tl), np.linalg.norm(br - bl))); TH = int(max(np.linalg.norm(bl - tl), np.linalg.norm(br - tr)))
PAD = int(0.25 * hh)
size = (TW + 2 * PAD, TH + 2 * PAD)
M = cv2.getPerspectiveTransform(np.float32([tl, tr, br, bl]), np.float32([[PAD, PAD], [PAD + TW, PAD], [PAD + TW, PAD + TH], [PAD, PAD + TH]]))
colour = cv2.warpPerspective(img[ry0:ry1, rx0:rx1], M, size, borderValue=(255, 255, 255))
wh = cv2.warpPerspective(hor, M, size); wv = cv2.warpPerspective(ver, M, size)
def peaks(profile, thr, gap=10):
    idx = np.where(profile > thr)[0]; groups = []
    for i in idx:
        if groups and i - groups[-1][-1] <= gap: groups[-1].append(i)
        else: groups.append([i])
    return [int(np.mean(g)) for g in groups]
ys = peaks(wh.sum(axis=1) / 255, TW * 0.5); xs = peaks(wv.sum(axis=0) / 255, TH * 0.5)
found = (len(ys), len(xs))
# a border line lost by the warp is replaced by the edge of the rectified outline
for lst, lo, hi in ((ys, PAD, PAD + TH), (xs, PAD, PAD + TW)):
    for edge in (lo, hi):
        if len(lst) < 5 and all(abs(v - edge) > 20 for v in lst): lst.append(edge)
    lst.sort()
print(base, "table %dx%d" % (TW, TH), "h-lines found", found[0], "v-lines found", found[1], "-> used", len(ys), len(xs))
dbg = colour.copy()
for y in ys: cv2.line(dbg, (0, y), (dbg.shape[1], y), (0, 0, 255), 2)
for x in xs: cv2.line(dbg, (x, 0), (x, dbg.shape[0]), (0, 200, 0), 2)
cv2.imwrite(dbg_p, dbg); cv2.imwrite(f"{outdir}/{base}.table.png", colour)
ok = len(ys) == 5 and len(xs) == 5
cells = {}
if ok:
    names = ["mv_air", "written_expected", "mv_o2", "written_linearity"]
    for r in range(1, 4):
        for c in range(4):
            cw, ch = xs[c + 1] - xs[c], ys[r + 1] - ys[r]
            mx, my = int(0.05 * cw), int(0.15 * ch)
            X0, X1 = max(0, xs[c] - mx), min(colour.shape[1], xs[c + 1] + mx)
            Y0, Y1 = max(0, ys[r] - my), min(colour.shape[0], ys[r + 1] + my)
            cv2.imwrite(f"{outdir}/{base}.r{r}.{names[c]}.png", colour[Y0:Y1, X0:X1]); cells[f"r{r}.{names[c]}"] = [X0, Y0, X1, Y1]
json.dump({"ok": ok, "ys": ys, "xs": xs, "cells": cells}, open(f"{outdir}/{base}.grid.json", "w"))
