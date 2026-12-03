"""Can the sheet orientation be found without a dedicated model? Run det+rec on the 4 rotations of each
(1800 px) photo and compare a simple score: number of recognised items with score >= 0.9 and >= 4 letters."""
import sys, glob, os, cv2, re
from rapidocr import RapidOCR
S = sys.argv[1]
eng = RapidOCR(params={"Global.log_level": "error", "Global.model_root_dir": f"{S}/downloads/rapidocr_models"})
ok = 0
for p in sorted(glob.glob(f"{S}/img/*.small.png")):
    img = cv2.imread(p); scores = {}
    for name, code in (("upright", None), ("cw90", cv2.ROTATE_90_CLOCKWISE), ("180", cv2.ROTATE_180), ("ccw90", cv2.ROTATE_90_COUNTERCLOCKWISE)):
        im = img if code is None else cv2.rotate(img, code)
        r = eng(im, use_det=True, use_cls=False, use_rec=True)
        n = 0
        if r.txts:
            n = sum(1 for t, s in zip(r.txts, r.scores) if s >= 0.9 and len(re.findall(r"[A-Za-z]", t)) >= 4)
        scores[name] = n
    best = max(scores, key=scores.get); ok += best == "upright"
    print(os.path.basename(p)[:22], scores, "->", best)
print("orientation found: %d/6" % ok)
