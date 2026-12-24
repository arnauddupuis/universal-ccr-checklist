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

"""Tesseract 5 (system binary, eng LSTM) on the 72 cell crops and the 6 full pages.
Usage: bench_tess.py <scratch>"""
import sys, json, glob, os, subprocess, time
import cv2
S = sys.argv[1]
WL = "tessedit_char_whitelist=0123456789.%-"
def tess(path, *args):
    r = subprocess.run(["tesseract", path, "stdout", *args], capture_output=True, text=True)
    return r.stdout.strip()
variants = {
    "tess_psm7": ["--psm", "7"],
    "tess_psm7_digits": ["--psm", "7", "-c", WL],
    "tess_psm8_digits": ["--psm", "8", "-c", WL],
}
out = {k: {"name": k, "cells": {}, "cells_inner_bin": {}, "pages": {}} for k in variants}
t0 = time.time()
for g in sorted(glob.glob(f"{S}/cells2/*.grid.json")):
    base = os.path.basename(g)[:-10]
    grid = json.load(open(g)); table = cv2.imread(f"{S}/cells2/{base}.table.png")
    xs, ys = grid["xs"], grid["ys"]
    names = ["mv_air", "written_expected", "mv_o2", "written_linearity"]
    for r in range(1, 4):
        for c in range(4):
            key = f"{base}.r{r}.{names[c]}"
            # variant A: the same padded crop given to the other engines
            pa = f"{S}/cells2/{key}.png"
            # variant B: inside of the cell only (grid lines excluded), grey, 2x, Otsu
            inner = table[ys[r] + 7:ys[r + 1] - 5, xs[c] + 7:xs[c + 1] - 5]
            grey = cv2.cvtColor(inner, cv2.COLOR_BGR2GRAY)
            grey = cv2.resize(grey, None, fx=2, fy=2, interpolation=cv2.INTER_CUBIC)
            _, bw = cv2.threshold(grey, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
            bw = cv2.copyMakeBorder(bw, 20, 20, 20, 20, cv2.BORDER_CONSTANT, value=255)
            pb = f"{S}/tess_tmp/{key}.png"; cv2.imwrite(pb, bw)
            for k, a in variants.items():
                out[k]["cells"][key] = {"text": tess(pa, *a)}
                out[k]["cells_inner_bin"][key] = {"text": tess(pb, *a)}
print("cells seconds: %.1f" % (time.time() - t0))
t0 = time.time()
for p in sorted(glob.glob(f"{S}/img/*.full.png")):
    base = os.path.basename(p)[:-9]
    for psm in ("3", "11"):
        tsv = tess(p, "--psm", psm, "tsv")
        items = []
        for line in tsv.splitlines()[1:]:
            f = line.split("\t")
            if len(f) >= 12 and f[11].strip():
                l, t, w, h = map(int, f[6:10])
                items.append({"text": f[11], "score": float(f[10]) / 100, "box": [[l, t], [l + w, t], [l + w, t + h], [l, t + h]], "line": "-".join(f[1:5])})
        json.dump({"name": f"tess_page_psm{psm}", "items": items}, open(f"{S}/res2/tess_page_psm{psm}.{base}.json", "w"), indent=1)
print("pages seconds: %.1f" % (time.time() - t0))
for k in variants:
    json.dump(out[k], open(f"{S}/res2/{k}.json", "w"), indent=1)
