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

"""Check every claim's quote against the text file of its source. Usage: verify_quotes.py result.json out.json"""
import sys, json, re, os, unicodedata, hashlib
def ws(s):
    s = unicodedata.normalize("NFKC", s)
    for a, b in (("“", '"'), ("”", '"'), ("’", "'"), ("‘", "'"), ("–", "-"), ("—", "-"), ("­", ""), ("ﬁ", "fi"), ("ﬂ", "fl")):
        s = s.replace(a, b)
    return re.sub(r"\s+", " ", s).strip()
def nosp(s): return re.sub(r"\s+", "", s)
data = json.load(open(sys.argv[1]))
base_ok = os.path.realpath(os.path.dirname(sys.argv[1]) + "/research")
out = []
tot = found = 0
for a in data:
    r = a.get("result")
    if not r: out.append({"slug": a["slug"], "failed": True}); continue
    texts = {}
    for s in r["sources"]:
        t = ""
        p = s.get("text_file") or ""
        rp = os.path.realpath(p) if p else ""
        if rp.startswith(base_ok) and os.path.isfile(rp):
            t = open(rp, encoding="utf-8", errors="replace").read()
        lf = os.path.realpath(s.get("local_file") or "")
        s["local_ok"] = lf.startswith(base_ok) and os.path.isfile(lf)
        s["sha256"] = hashlib.sha256(open(lf, "rb").read()).hexdigest() if s["local_ok"] else None
        s["text_chars"] = len(t)
        texts[s["id"]] = ws(t)
    for c in r["claims"]:
        tot += 1
        t = texts.get(c["source_id"], "")
        q = ws(c["quote"])
        c["quote_found"] = bool(q) and (q in t or nosp(q) in nosp(t))
        if not c["quote_found"] and q:
            # hyphenation at line ends: drop "- " inside words in the source
            c["quote_found"] = nosp(q).replace("-", "") in nosp(t).replace("-", "")
            if c["quote_found"]: c["quote_note"] = "found ignoring hyphens"
        found += c["quote_found"]
    out.append(a)
json.dump(out, open(sys.argv[2], "w"), ensure_ascii=False, indent=1)
print("claims", tot, "quotes found", found)
for a in out:
    r = a.get("result")
    if not r: print(a["slug"], "FAILED"); continue
    k = {}
    for s in r["sources"]: k[s["kind"]] = k.get(s["kind"], 0) + 1
    nf = sum(1 for c in r["claims"] if not c["quote_found"])
    print("%-20s sources %s | claims %d, quote not found %d | not_found %d | diffs %d | questions %d" % (a["slug"], k, len(r["claims"]), nf, len(r["not_found"]), len(r["differences_from_our_material"]), len(r["questions_for_arnaud"])))
