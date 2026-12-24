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

"""Second step of the orientation test: in each of the 4 rotations, share of confident text boxes that are wider than tall."""
import sys, glob, os, cv2, re, numpy as np
from rapidocr import RapidOCR
S = sys.argv[1]
eng = RapidOCR(params={"Global.log_level": "error", "Global.model_root_dir": f"{S}/downloads/rapidocr_models"})
ok = 0
for p in sorted(glob.glob(f"{S}/img/*.small.png")):
    img = cv2.imread(p); res = {}
    for name, code in (("upright", None), ("cw90", cv2.ROTATE_90_CLOCKWISE), ("180", cv2.ROTATE_180), ("ccw90", cv2.ROTATE_90_COUNTERCLOCKWISE)):
        im = img if code is None else cv2.rotate(img, code)
        r = eng(im, use_det=True, use_cls=False, use_rec=True)
        good = wide = 0
        if r.txts:
            for b, t, s in zip(r.boxes, r.txts, r.scores):
                if s >= 0.9 and len(re.findall(r"[A-Za-z]", t)) >= 4:
                    good += 1
                    w = np.linalg.norm(b[1] - b[0]); h = np.linalg.norm(b[3] - b[0]); wide += w > h
        res[name] = (good, wide)
    best = max(res, key=lambda k: res[k][1]); ok += best == "upright"
    print(os.path.basename(p)[:22], res, "->", best)
print("orientation found with (confident items that are wider than tall): %d/6" % ok)
