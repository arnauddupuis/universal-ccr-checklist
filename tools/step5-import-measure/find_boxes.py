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

"""Find printed tick boxes with classical OpenCV (no ML) on the upright full-resolution scans, and measure the ink inside.
Scale comes from the OCR text-line height, not from knowledge of the form.
Usage: find_boxes.py <scratch>"""
import sys, json, glob, os, cv2, numpy as np
S = sys.argv[1]
tot = 0
for p in sorted(glob.glob(f"{S}/img/*.full.png")):
    base = os.path.basename(p)[:-9]
    items = json.load(open(f"{S}/out/{base}.rapid_v6small.json"))["items"]
    hs = sorted(abs(i["box"][3][1] - i["box"][0][1]) for i in items if len(i["text"]) > 20)
    lh = hs[len(hs) // 2]                      # median height of a printed text line, px
    img = cv2.imread(p); g = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    bw = cv2.adaptiveThreshold(g, 255, cv2.ADAPTIVE_THRESH_MEAN_C, cv2.THRESH_BINARY_INV, 51, 15)
    L = int(0.6 * lh)
    hor = cv2.morphologyEx(bw, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_RECT, (L, 1)))
    ver = cv2.morphologyEx(bw, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_RECT, (1, L)))
    lines = cv2.dilate(cv2.bitwise_or(hor, ver), np.ones((3, 3), np.uint8))
    n, lab, st, _ = cv2.connectedComponentsWithStats(lines)
    boxes = []
    for i in range(1, n):
        x, y, w, h, a = st[i]
        if 0.8 * lh <= w <= 2.2 * lh and 0.8 * lh <= h <= 2.2 * lh and 0.8 <= w / h <= 1.25:
            # an outline, not a blob: the 4 sides carry most of the component
            if a / (w * h) < 0.6: boxes.append((x, y, w, h))
    # keep boxes that are vertically stacked in one column (a checklist): same x within one box width
    boxes.sort(key=lambda b: b[1]); dens = []
    dbg = img.copy()
    for (x, y, w, h) in boxes:
        m = int(0.18 * w); inner = bw[y + m:y + h - m, x + m:x + w - m]
        d = float(inner.mean() / 255); dens.append(d)
        cv2.rectangle(dbg, (x, y), (x + w, y + h), (0, 0, 255), 4)
    cv2.imwrite(f"{S}/debug2/{base}.boxes.jpg", cv2.resize(dbg, None, fx=0.35, fy=0.35))
    W = img.shape[1]; left = [(b, d) for b, d in zip(boxes, dens) if b[0] < 0.15 * W]
    with_text = 0
    for (x, y, w, h), d in zip(boxes, dens):   # generic filter: a tick box has a printed line starting just right of it
        with_text += any(0 < i["box"][0][0] - (x + w) < 3 * w and i["box"][0][1] - h < y + h / 2 < i["box"][3][1] + h for i in items if len(i["text"]) > 8)
    ld = sorted(d for _, d in left)
    print("   in the left margin: %d, ink share inside min/median/max %.2f/%.2f/%.2f; candidates with a text line just to their right: %d" % (len(left), ld[0], ld[len(ld) // 2], ld[-1], with_text))
    tot += len(boxes)
    print(base, "line height %d px" % lh, "boxes found:", len(boxes), "(14 printed)", "ink share inside, min/median/max: %.2f/%.2f/%.2f" % (min(dens), sorted(dens)[len(dens) // 2], max(dens)) if dens else "")
print("total", tot, "of 84")
