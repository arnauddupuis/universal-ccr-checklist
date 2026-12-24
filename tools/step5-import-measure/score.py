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

"""Score engine outputs against docs/step-2/scans-reference-readings.json (values confirmed by the owner).
Usage: score.py <reference.json> <scratch> [--detail name]"""
import sys, json, re, os, glob
ref_p, S = sys.argv[1], sys.argv[2]
detail = sys.argv[4] if len(sys.argv) > 4 else None
ref = json.load(open(ref_p))
def canon(v):
    """reference string of a field: the owner-confirmed 'value' when present, else what is written"""
    if not isinstance(v, dict): return ""
    if "value" in v: return v["value"]
    a = v.get("as_written", "")
    if isinstance(a, dict):
        c = [x for x in a.values() if re.fullmatch(r"\d+(\.\d+)?%?", x)]
        a = c[0] if c else list(a.values())[0]
    return a
truth, dates, batts = {}, {}, {}
for s in ref["scans"]:
    base = os.path.basename(s["file"])[:-4]
    d = s["fields"]["date"]["as_written"]; dates[base] = (d, s["fields"]["date"]["value"])
    batts[base] = s["fields"]["battery_voltage"]["value"]
    for r in s["worksheet"]:
        for k in ("mv_air", "written_expected", "mv_o2", "written_linearity"):
            truth[f"{base}.r{r['row']}.{k}"] = canon(r.get(k))
def strict(t): return re.sub(r"\s+", "", t or "")
def lenient(t):
    t = strict(t).replace("%", "")
    t = re.sub(r"(?<=\d)[-,:·_](?=\d)", ".", t)     # a dash or comma between digits is a decimal mark
    return re.sub(r"^[^\d]+|[^\d]+$", "", t)
def digits(t): return re.sub(r"\D", "", t or "")
GROUPS = {"mV air (18)": lambda k: k.endswith("mv_air"), "mV O2 (18)": lambda k: k.endswith("mv_o2"),
          "mV both (36)": lambda k: k.endswith(("mv_air", "mv_o2")),
          "written calc. (29)": lambda k: k.endswith(("written_expected", "written_linearity")) and truth[k] != ""}
def score(pred, label):
    row = [label]
    for g, f in GROUPS.items():
        ks = [k for k in truth if f(k)]
        ex = sum(strict(pred.get(k, "")) == truth[k] for k in ks)
        le = sum(lenient(pred.get(k, "")) == lenient(truth[k]) for k in ks)
        row.append(f"{ex}/{le}")
    ks = [k for k in truth if truth[k] != ""]
    row.append(str(sum(digits(pred.get(k, "")) == digits(truth[k]) for k in ks)) + "/65")
    blanks = [k for k in truth if truth[k] == ""]
    row.append(f"{sum(strict(pred.get(k, '')) == '' for k in blanks)}/{len(blanks)}")
    print("| " + " | ".join(row) + " |")
    if detail and detail == label:
        for k in sorted(truth): 
            p = strict(pred.get(k, "")); ok = "ok " if p == truth[k] else ("len" if lenient(p) == lenient(truth[k]) else "BAD")
            print(f"    {ok} {k:45s} truth={truth[k]!r:9} pred={p!r}")
print("| engine / input | " + " | ".join(GROUPS) + " | digits right, mark ignored | blank cells left blank |")
print("|---|---|---|---|---|---|---|")
def cell_of(grid, cx, cy):
    xs, ys = grid["xs"], grid["ys"]
    for r in range(1, 4):
        for c in range(4):
            if xs[c] <= cx < xs[c + 1] and ys[r] <= cy < ys[r + 1]:
                return f"r{r}." + ["mv_air", "written_expected", "mv_o2", "written_linearity"][c]
for p in sorted(glob.glob(f"{S}/res2/rapid_*.json")):
    d = json.load(open(p)); n = d["name"]
    score({k: v["text"] for k, v in d["cells_reconly"].items()}, f"{n} / cell crop, recognition only")
    score({k: v["text"] for k, v in d["cells_detrec"].items()}, f"{n} / cell crop, detection+recognition")
    pred = {}
    for base, items in d["tables"].items():
        grid = json.load(open(f"{S}/cells2/{base}.grid.json")); per = {}
        for it in items:
            b = it["box"]; cx = sum(q[0] for q in b) / 4; cy = sum(q[1] for q in b) / 4
            c = cell_of(grid, cx, cy)
            if c: per.setdefault(c, []).append((b[0][0], it["text"]))
        for c, lst in per.items(): pred[f"{base}.{c}"] = "".join(t for _, t in sorted(lst))
    score(pred, f"{n} / whole rectified table, boxes assigned to cells")
for p in sorted(glob.glob(f"{S}/res2/tess_psm*.json")):
    d = json.load(open(p)); n = d["name"]
    score({k: v["text"] for k, v in d["cells"].items()}, f"{n} / cell crop")
    score({k: v["text"] for k, v in d["cells_inner_bin"].items()}, f"{n} / cell interior, binarised 2x")
# header date and margin battery voltage, from the full-page runs
print()
print("| engine / full page | date exact as written (6) | date digits right (6) | battery voltage found, lenient (6) | details |")
print("|---|---|---|---|---|")
def yov(a, b):
    a0, a1 = min(q[1] for q in a), max(q[1] for q in a); b0, b1 = min(q[1] for q in b), max(q[1] for q in b)
    return max(0, min(a1, b1) - max(a0, b0)) / max(1, min(a1 - a0, b1 - b0))
def page_fields(items):
    date_txt, batt_txt = "", ""
    lab = next((i for i in items if "Date" in i["text"]), None)
    if lab:
        rest = lab["text"].split("Date", 1)[1].lstrip(":").strip()
        right = sorted((i for i in items if i is not lab and yov(i["box"], lab["box"]) > 0.3 and i["box"][0][0] >= lab["box"][0][0]), key=lambda i: i["box"][0][0])
        date_txt = (rest + "".join(i["text"] for i in right)).strip()
    lab = next((i for i in items if "1.25" in i["text"]), None)
    if lab:
        rest = lab["text"].split("1.25", 1)[1]
        right = sorted((i for i in items if i is not lab and yov(i["box"], lab["box"]) > 0.3 and i["box"][0][0] >= lab["box"][0][0]), key=lambda i: i["box"][0][0])
        batt_txt = rest[2:] + "".join(i["text"] for i in right)
    return date_txt, batt_txt
def page_row(label, pages):
    de = dd = bv = 0; det = []
    for base in sorted(dates):
        dt, bt = page_fields(pages.get(base, []))
        de += strict(dt) == strict(dates[base][0]); dd += digits(dt) == digits(dates[base][0])
        m = re.search(r"\d[.,\-]\s*\d\d", bt); got = re.sub(r"[,\-]", ".", strict(m.group(0))) if m else ""
        bv += got == batts[base]
        det.append(f"{dates[base][0]}→{dt!r}; {batts[base]}→{bt.strip()!r}")
    print(f"| {label} | {de} | {dd} | {bv} | " + " / ".join(det) + " |")
for p in sorted(glob.glob(f"{S}/res2/rapid_*.json")):
    d = json.load(open(p)); page_row(d["name"], d["pages"])
for psm in ("3", "11"):
    pages = {}
    for p in glob.glob(f"{S}/res2/tess_page_psm{psm}.*.json"):
        pages[p.split(".")[-2]] = json.load(open(p))["items"]
    page_row(f"tesseract --psm {psm}", pages)
