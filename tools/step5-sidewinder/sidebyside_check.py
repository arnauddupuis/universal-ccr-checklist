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

"""Check every quoted string of side-by-side.md against its source.

Usage: python3 -I sidebyside_check.py <pdf> <side-by-side.md> <kiss-predive-checklist.md> <repo root>
Rules:
  - a line that starts with "- **p. N** —" : every quoted string of the line is searched in the text of PDF page N
    (spacing and hyphens ignored; the ligatures the text layer drops, tti/tt/ti/ft, may be missing)   -> MANUAL pN
  - any other quoted string is searched, in this order, in: the Protec transcription, the KISS transcription,
    REQUIREMENTS.md, then the whole manual (same tolerance)                                          -> PROTEC / KISS / REQ / MANUAL any page
  - anything else is printed as NOT FOUND
"""
import sys, re, subprocess, unicodedata
pdf, md, kiss_md, root = sys.argv[1:5]
def ws(s):
    s = unicodedata.normalize("NFKC", s).replace("`", "")
    s = s.replace("“", '"').replace("”", '"').replace("’", "'").replace("‘", "'")
    s = s.replace("‐", "-").replace("‑", "-")
    return re.sub(r"\s+", " ", s).strip()
def key(s):  # no spaces, no hyphens
    return ws(s).replace(" ", "").replace("-", "")
def pdftext(first=None, last=None):
    out = ""
    for mode in ("-raw", "-layout"):
        cmd = ["pdftotext", mode] + (["-f", str(first), "-l", str(last)] if first else []) + [pdf, "-"]
        out += " | " + subprocess.run(cmd, capture_output=True, text=True).stdout
    return key(out)
LIG = ("tti", "tt", "ti", "ft")
def lig_rx(q):
    # the dropped letters are made optional inside each word only, never across two words
    out = ""
    for word in ws(q).replace("-", "").split(" "):
        parts = re.split(r"(tti|tt|ti|ft)", word)
        out += "".join("(?:%s)?" % re.escape(p) if p in LIG else re.escape(p) for p in parts)
    return out
def in_manual(q, hay):
    if key(q) in hay: return "exact"
    return "ligature" if re.search(lig_rx(q), hay) else None
pages = {}
whole = pdftext()
protec = key(open(root + "/docs/step-1/templates/sidewinder.md", encoding="utf-8").read())
kiss = key(open(kiss_md, encoding="utf-8").read())
req = key(open(root + "/REQUIREMENTS.md", encoding="utf-8").read())
text = open(md, encoding="utf-8").read().replace("“", "\u0001").replace("”", "\u0002")
count = {}
def add(c): count[c] = count.get(c, 0) + 1
for n, line in enumerate(text.split("\n"), 1):
    if line.count('"') % 2:
        print("ODD NUMBER OF QUOTE MARKS line %d: %s" % (n, line[:100]))
    m = re.match(r"- \*\*p\. (\d+)\*\* — ", line)
    for q in re.findall(r'"([^"\n]+)"', line):
        q = q.replace("\u0001", "“").replace("\u0002", "”")
        k = key(q)
        if len(k) < 2: continue
        if m:
            p = int(m.group(1))
            hay = pages.setdefault(p, pdftext(p, p))
            r = in_manual(q, hay)
            if r:
                add("MANUAL on its page (%s)" % r); continue
            print("NOT ON PAGE %d, line %d: %s" % (p, n, ws(q)[:160]))
        if k in protec: add("PROTEC transcription"); continue
        if k in kiss: add("KISS transcription"); continue
        if k in req: add("REQUIREMENTS.md"); continue
        r = in_manual(q, whole)
        if r: add("MANUAL any page (%s)" % r); continue
        add("NOT FOUND")
        print("NOT FOUND line %d: %s" % (n, ws(q)[:160]))
print("== quoted strings by source:")
for c in sorted(count): print("   %4d  %s" % (count[c], c))
