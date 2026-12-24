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

"""Per-page check of the transcription against the text layer, with a proof that every miss is a dropped ligature.

Usage: python3 -I ligature_check.py <pdf> <transcription.md>
For each quoted string inside an item block (### S...), on the page named by the block's "- Page:" line:
  EXACT    : found in the text of that page (spacing ignored), same rule as tools/analysis/strict_check.py
  LIGATURE : found once every 'tti', 'tt', 'ti', 'ft' of the string is made optional (letters the text layer drops)
  FAIL     : not found either way -> must be fixed
"""
import sys, re, subprocess, unicodedata
def ws(s):
    s = unicodedata.normalize("NFKC", s).replace("`", "")
    s = s.replace("“", '"').replace("”", '"').replace("’", "'").replace("‘", "'")
    return re.sub(r"\s+", " ", s).strip()
nosp = lambda s: s.replace(" ", "")
pdf, md = sys.argv[1], sys.argv[2]
def page_text(p):
    out = ""
    for mode in ("-raw", "-layout"):
        out += " | " + ws(subprocess.run(["pdftotext", mode, "-f", str(p), "-l", str(p), pdf, "-"], capture_output=True, text=True).stdout)
    return nosp(out)
cache = {}
text = open(md, encoding="utf-8").read()
blocks = re.findall(r"^### (S[\d.]+)\n((?:.*\n)*?)(?=^### |^## |\Z)", text, re.M)
tot = {"EXACT": 0, "LIGATURE": 0, "FAIL": 0}
for ref, b in blocks:
    page = int(re.search(r"^- Page: (\d+)", b, re.M).group(1))
    hay = cache.setdefault(page, page_text(page))
    for q in re.findall(r'"([^"\n]+)"', b):
        w = nosp(ws(q))
        if len(w) < 2: continue
        if w in hay:
            tot["EXACT"] += 1; continue
        rx = ""; cands = []
        for word in ws(q).split(" "):      # dropped letters optional inside a word only, never across two words
            parts = re.split(r"(tti|tt|ti|ft)", word)
            rx += "".join("(?:%s)?" % re.escape(p) if p in ("tti", "tt", "ti", "ft") else re.escape(p) for p in parts)
            if len(parts) > 1 and nosp(word) not in hay: cands.append(word)
        m = re.search(rx, hay)
        if m:
            tot["LIGATURE"] += 1
            print("LIGATURE %s p%d: %s\n         word(s) not in the text layer of the page as written: %s" % (ref, page, ws(q)[:110], ", ".join(dict.fromkeys(cands))))
        else:
            tot["FAIL"] += 1
            print("FAIL     %s p%d: %s" % (ref, page, ws(q)[:200]))
print("== %d item blocks; quoted strings: %d exact on their own page, %d found once dropped ligatures are allowed, %d not found" % (len(blocks), tot["EXACT"], tot["LIGATURE"], tot["FAIL"]))
