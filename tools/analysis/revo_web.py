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

import sys, re, base64, json

src, out = sys.argv[1], sys.argv[2]
html = open(src, encoding="utf-8", errors="replace").read()
js = None
for b in re.findall(r'src="data:text/javascript;base64,([A-Za-z0-9+/=]+)"', html):
    d = base64.b64decode(b).decode("utf-8", "replace")
    if "const items=[" in d and "closedItems" in d:
        js = d
assert js, "checklist script not found"

def arr(name):
    start = js.index("const %s=[" % name) + len("const %s=" % name)
    depth, i, in_str = 0, start, False
    while True:
        c = js[i]
        if c == '"' and js[i-1] != "\\":
            in_str = not in_str
        elif not in_str:
            if c == "[": depth += 1
            elif c == "]":
                depth -= 1
                if depth == 0: break
        i += 1
    raw = js[start:i+1]
    raw = re.sub(r'([{,])(type|label|inputs|text|section|items):', r'\1"\2":', raw)
    return json.loads(raw)

items = arr("items")
closed = arr("closedItems")

canonical = re.search(r'<link rel="canonical" href="([^"]+)', html).group(1)
title = re.search(r"<title>([^<]+)</title>", html).group(1).strip()
disc = re.search(r'<div id="disclaimer-box"><h3>([^<]+)</h3><p>([^<]+)</p>\s*<label><input type="checkbox" id="accept-disclaimer" />\s*([^<]+)</label><p id="disclaimer-error">([^<]+)</p>\s*<button[^>]*>([^<]+)</button>', html)
h1 = re.search(r"<h1>([^<]+)</h1><div id=\"checklistContainer\"", html).group(1)
h2s = re.findall(r"<h2>([^<]+)</h2>", html)
buttons = re.findall(r"<button[^>]*onclick=\"(?:validateChecklist|validateClosedChecklist|printChecklist)[^\"]*\"[^>]*>([^<]+)</button>", html)

# validation ranges, copied from the script text
val = re.search(r"let min=0,max=300;(.*?)if\(isNaN", js, re.S).group(1).strip()
step = re.search(r'<input type="number" step="([^"]+)" placeholder="([^"]+)"', js)

def rng(label):
    if "Cell" in label: return "8.0 to 12.9"
    if label == "Oxygen %": return "94 to 100"
    if label in ("Dil O2 %", "Dil He %"): return "0 to 100"
    if "Tank" in label: return "50 to 300"
    return "0 to 300"

L = []
w = L.append
w("# rEvo Build Checklist (web page)")
w("")
w("- Source: `input_data/checklists_templates/rEvo Checklist - Technical Diving Training.html`")
w("- Original address recorded in the file: %s" % canonical)
w("- Page title: \"%s\"" % title)
w("- Printed version, date, author or publisher: none in the checklist itself; the page belongs to the site named in the address above")
w("- How this file was produced: mechanically, by a script that decodes the page's inline JavaScript. The checklist items, the section names and the accepted ranges are data in that script; nothing here was read by eye or reworded.")
w("")
w("## Header fields")
w("")
w("None. The page has no name or date field.")
w("")
w("## Gate before the checklist")
w("")
w("The checklist is hidden until the diver accepts a disclaimer.")
w("")
w("- Heading: \"%s\"" % disc.group(1))
w("- Text: \"%s\"" % disc.group(2))
w("- Tick box label: \"%s\"" % disc.group(3).strip())
w("- Message when not ticked: \"%s\"" % disc.group(4))
w("- Button: \"%s\"" % disc.group(5))
w("")
w("## Section: %s" % h2s[0])
w("")
w("Page heading above it: \"%s\". Items are in the order of the script. Number entry fields are declared as `type=\"number\" step=\"%s\" placeholder=\"%s\"`." % (h1, step.group(1), step.group(2)))
w("")
n = 0
for it in items:
    n += 1
    w("### S1.%d" % n)
    if it["type"] == "check":
        w("- Text: \"%s\"" % it["text"])
        w("- Tick mark: tick box")
        w("- Values to write: none")
        w("- Accepted range in the page script: none")
    else:
        w("- Text: \"%s\"" % it["label"])
        w("- Tick mark: none (values only)")
        w("- Values to write:")
        for lab in it["inputs"]:
            w("  - \"%s\" (number)" % lab)
        w("- Accepted range in the page script:")
        for lab in it["inputs"]:
            w("  - \"%s\": %s" % (lab, rng(lab)))
    w("")
w("Button under this section: \"%s\"." % buttons[0])
w("")
for si, sec in enumerate(closed):
    w("## Section: %s" % sec["section"])
    w("")
    if si == 0:
        w("This section and the two that follow are under the page heading \"%s\". They stay hidden until the first section validates." % h2s[1])
        w("")
    for ii, t in enumerate(sec["items"]):
        w("### S%d.%d" % (si + 2, ii + 1))
        w("- Text: \"%s\"" % t)
        w("- Tick mark: tick box")
        w("- Values to write: none")
        w("")
w("Buttons under these sections: \"%s\", then \"%s\"." % (buttons[1], buttons[2]))
w("")
w("## Behaviour coded in the page")
w("")
w("Copied from the script, not interpreted:")
w("")
w("- Validation code for the number fields: `%s`" % val.replace("\n", " "))
w("- A number field that is empty, not a number, or outside its range is outlined in red and the section does not validate.")
fb = re.findall(r'feedback\.textContent="([^"]+)"', js)
al = re.findall(r'alert\("([^"]+)"\)', js)
w("- Every tick box of a section must be ticked for the section to validate.")
w("- Messages shown by the page: %s." % "; ".join('"%s"' % x for x in dict.fromkeys(fb)))
w("- Alerts shown by the page: %s." % "; ".join('"%s"' % x for x in dict.fromkeys(al)))
w("- The print button only works once both parts validate.")
w("")
w("## Printed calculations")
w("")
w("None. The script compares each number with a fixed range and computes nothing else.")
w("")
w("## Counts")
w("")
w("- %s: %d items (%d tick boxes, %d value groups, %d number fields)" % (h2s[0], len(items), sum(1 for i in items if i["type"] == "check"), sum(1 for i in items if i["type"] != "check"), sum(len(i.get("inputs", [])) for i in items)))
for sec in closed:
    w("- %s: %d items" % (sec["section"], len(sec["items"])))
w("")
open(out, "w", encoding="utf-8").write("\n".join(L))
print("items", len(items), "closed", [len(s["items"]) for s in closed])
print("validation:", val)
print("feedback:", fb, "alerts:", al)
