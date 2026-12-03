import sys, re, subprocess, unicodedata
def ws(s):
    s = unicodedata.normalize("NFKC", s).replace("`", "")
    s = s.replace("“", '"').replace("”", '"').replace("’", "'").replace("‘", "'")
    return re.sub(r"\s+", " ", s).strip()
pdf, md = sys.argv[1], sys.argv[2]
raw = ws(subprocess.run(["pdftotext", "-raw", pdf, "-"], capture_output=True, text=True).stdout)
lay = ws(subprocess.run(["pdftotext", "-layout", pdf, "-"], capture_output=True, text=True).stdout)
nosp = lambda s: s.replace(" ", "")
hay = raw + " | " + lay
hay_nosp = nosp(hay)
text = open(md, encoding="utf-8").read()
text = text.replace("“", "\u0001").replace("”", "\u0002")   # keep printed curly quotes out of the delimiter scan
blocks = re.findall(r"^### S[\d.]+\n((?:.*\n)*?)(?=^### |^## |\Z)", text, re.M)
n = 0; miss = []
for b in blocks:
    for q in re.findall(r'"([^"\n]+)"', b):
        q = q.replace("\u0001", '"').replace("\u0002", '"')
        w = ws(q)
        if len(w) < 2: continue
        n += 1
        if w in hay: continue
        if nosp(w) in hay_nosp: continue          # same characters, only spacing/line-wrap differs
        miss.append(w)
print("== %s: %d quoted strings inside item blocks, %d not found (case, punctuation, digits and symbols kept)" % (md.split("/")[-1], n, len(miss)))
for m in dict.fromkeys(miss): print("   MISS:", m[:200])
