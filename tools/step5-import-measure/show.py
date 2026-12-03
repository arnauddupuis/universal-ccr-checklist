import json, sys
for p in sys.argv[1:]:
    d = json.load(open(p)); print("==", p.split("/")[-1])
    hdr = [it for it in d["items"] if it["text"].strip() in ("MV",)]
    for it in d["items"]:
        b = it["box"]; t = it["text"]
        if any(c.isdigit() for c in t) and len(t) < 14 or 'Diver' in t or 'Date' in t:
            print("  ", int(b[0][0]), int(b[0][1]), int(b[2][0]), int(b[2][1]), "%.2f" % it["score"], repr(t))
