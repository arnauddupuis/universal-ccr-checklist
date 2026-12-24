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

"""Does the engine's own confidence separate right from wrong readings? (recognition only on cell crops)
Usage: confidence.py <reference.json> <scratch> <result name>"""
import sys, json, re, os
ref = json.load(open(sys.argv[1])); S = sys.argv[2]; name = sys.argv[3]
d = json.load(open(f"{S}/res2/{name}.json"))["cells_reconly"]
def canon(v):
    if not isinstance(v, dict): return ""
    if "value" in v: return v["value"]
    a = v.get("as_written", "")
    if isinstance(a, dict):
        c = [x for x in a.values() if re.fullmatch(r"\d+(\.\d+)?%?", x)]; a = c[0] if c else list(a.values())[0]
    return a
def lenient(t):
    t = re.sub(r"\s+", "", t or "").replace("%", ""); t = re.sub(r"(?<=\d)[-,:·_](?=\d)", ".", t)
    return re.sub(r"^[^\d]+|[^\d]+$", "", t)
right, wrong = [], []
for s in ref["scans"]:
    base = os.path.basename(s["file"])[:-4]
    for r in s["worksheet"]:
        for k in ("mv_air", "written_expected", "mv_o2", "written_linearity"):
            t = canon(r.get(k)); 
            if t == "": continue
            c = d[f"{base}.r{r['row']}.{k}"]
            (right if lenient(c["text"]) == lenient(t) else wrong).append((round(c["score"] or 0, 3), t, c["text"]))
print(name, "right:", len(right), "wrong:", len(wrong))
print(" wrong readings and their confidence:", sorted(wrong))
for thr in (0.90, 0.95, 0.98):
    fw = sum(1 for w in wrong if w[0] < thr); fr = sum(1 for r in right if r[0] < thr)
    print(f" flag if confidence < {thr}: flags {fw}/{len(wrong)} of the wrong readings and {fr}/{len(right)} of the right ones")
# arithmetic cross-check on mV air, where '/ .21' is written: recognised air / 0.21 vs recognised written value
