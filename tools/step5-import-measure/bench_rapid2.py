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

"""RapidOCR (PaddleOCR PP-OCR models, ONNX Runtime CPU) on (a) the 72 cell crops, (b) the 6 rectified tables, (c) the 6 full pages.
Usage: bench_rapid.py <name> <scratch> <det_version> <det_type> <det_lang> <rec_version> <rec_type> <rec_lang>"""
import sys, json, glob, time, os
from rapidocr import RapidOCR
name, S, dv, dt, dl, rv, rt, rl = sys.argv[1:9]
params = {"Global.log_level": "error", "Global.model_root_dir": f"{S}/downloads/rapidocr_models",
          "Det.ocr_version": dv, "Det.model_type": dt, "Det.lang_type": dl,
          "Rec.ocr_version": rv, "Rec.model_type": rt, "Rec.lang_type": rl}
from rapidocr.utils.typings import OCRVersion, ModelType, LangDet, LangRec
params["Det.ocr_version"] = OCRVersion(dv); params["Det.model_type"] = ModelType(dt); params["Det.lang_type"] = LangDet(dl)
params["Rec.ocr_version"] = OCRVersion(rv); params["Rec.model_type"] = ModelType(rt); params["Rec.lang_type"] = LangRec(rl)
eng = RapidOCR(params=params)
out = {"name": name, "cells_detrec": {}, "cells_reconly": {}, "tables": {}, "pages": {}, "seconds": {}}
def items(r):
    if r is None or getattr(r, "txts", None) is None: return []
    boxes = getattr(r, "boxes", None)
    res = []
    for i, t in enumerate(r.txts):
        b = [[float(x), float(y)] for x, y in boxes[i]] if boxes is not None else None
        res.append({"text": t, "score": float(r.scores[i]), "box": b})
    return res
t0 = time.time()
for p in sorted(glob.glob(f"{S}/cells2/*.r?.*.png")):
    k = os.path.basename(p)[:-4]
    its = items(eng(p, use_det=True, use_cls=True, use_rec=True))
    its.sort(key=lambda i: i["box"][0][0] if i["box"] else 0)
    out["cells_detrec"][k] = {"text": "".join(i["text"] for i in its), "parts": its}
    r = eng(p, use_det=False, use_cls=False, use_rec=True)
    out["cells_reconly"][k] = {"text": "".join(r.txts) if r.txts else "", "score": float(r.scores[0]) if r.scores else None}
out["seconds"]["cells"] = time.time() - t0
t0 = time.time()
for p in sorted(glob.glob(f"{S}/cells2/*.table.png")):
    out["tables"][os.path.basename(p)[:-10]] = items(eng(p, use_det=True, use_cls=True, use_rec=True))
out["seconds"]["tables"] = time.time() - t0
t0 = time.time()
for p in sorted(glob.glob(f"{S}/img/*.full.png")):
    out["pages"][os.path.basename(p)[:-9]] = items(eng(p, use_det=True, use_cls=True, use_rec=True))
out["seconds"]["pages"] = time.time() - t0
json.dump(out, open(f"{S}/res2/{name}.json", "w"), ensure_ascii=False, indent=1)
print(name, out["seconds"])
