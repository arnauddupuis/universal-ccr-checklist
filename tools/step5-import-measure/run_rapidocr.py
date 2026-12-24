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

"""Run RapidOCR (PP-OCR ONNX models on onnxruntime, CPU) on an image; dump boxes+text+score as JSON."""
import sys, json, time
from rapidocr import RapidOCR
img, out = sys.argv[1], sys.argv[2]
params = {}
for kv in sys.argv[3:]:
    k, v = kv.split("=", 1)
    try: v = json.loads(v)
    except Exception: pass
    params[k] = v
eng = RapidOCR(params=params) if params else RapidOCR()
t = time.time()
r = eng(img)
dt = time.time() - t
res = []
if r.boxes is not None:
    for b, txt, sc in zip(r.boxes, r.txts, r.scores):
        res.append({"box": [[float(x), float(y)] for x, y in b], "text": txt, "score": float(sc)})
json.dump({"image": img, "seconds": dt, "items": res}, open(out, "w"), ensure_ascii=False, indent=1)
print(img.split("/")[-1], "items:", len(res), "sec: %.1f" % dt)
