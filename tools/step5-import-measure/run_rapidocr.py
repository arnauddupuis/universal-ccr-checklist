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
