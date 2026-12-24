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

import json,re,collections,sys
d=json.load(open(sys.argv[1])); out=sys.argv[2]; scratch=sys.argv[3]
titles={"fx-ccr":"FX CCR","jj-ccr":"JJ-CCR","o2ptima-cm":"O2ptima CM","revo":"rEvo","sidewinder":"KISS Sidewinder","symbios":"Halcyon Symbios","checklists":"Checklists: why and how","oxygen-sensors":"Oxygen sensors","loop-and-gas":"Loop and gas checks","scrubber-prebreathe":"Scrubber and pre-breathe"}
def one(s):
    s=s.replace("&amp;","&").replace("&gt;",">").replace("&lt;","<")
    s=s.replace(scratch,"<scratch>")
    return re.sub(r"\s+"," ",s).strip()
tot=0
for a in d:
    r=a["result"]; L=[]; w=L.append
    w("# Evidence: %s"%titles[a["slug"]]); w("")
    w("This file was generated from the result of one research agent. It was not edited by hand.")
    w("")
    w("- Every quote below was found, by script, in the text of the document it is attributed to, as downloaded on 2026-12-01. Quotes that were not found are left out.")
    w("- The statement above each quote is the agent's one-sentence reading of it. The quote is the evidence; the statement is not.")
    w("- The documents themselves are not in the repository. Each source lists its address and the SHA-256 of the downloaded file.")
    w("- \"Lead only\" sources (shops, magazines, mirrors) were used to find documents and carry no claim on their own.")
    w("")
    w("## Sources"); w("")
    for s in r["sources"]:
        sha=(" SHA-256 `%s`."%s["sha256"]) if s.get("sha256") else ""
        w("- **%s**: %s. %s. Revision or date: %s. Kind: %s. <%s>%s"%(s["id"],one(s["title"]),one(s["publisher"]),one(s["revision_or_date"]),s["kind"],one(s["url"]),sha))
    w("")
    byq=collections.OrderedDict()
    for c in r["claims"]:
        if c["quote_found"]:
            m=re.match(r"[A-Z]\d+",c["question"].strip())
            byq.setdefault(m.group(0) if m else "other",[]).append(c)
    w("## Claims"); w("")
    for q,cs in sorted(byq.items(), key=lambda kv:(len(kv[0]),kv[0])):
        w("### %s"%q); w("")
        for c in cs:
            tot+=1
            w("- %s (%s)"%(one(c["statement"]),c["relation"]))
            w("  > %s"%one(c["quote"]))
            w("  >")
            w("  > Source: %s, %s"%(c["source_id"],one(c["locator"])))
        w("")
    w("## Not found"); w("")
    for x in r["not_found"]:
        w("- **%s** Searched: %s"%(one(x["question"]),one(x["searched"])))
    w("")
    w("## Differences from our material, as reported by the agent"); w("")
    for x in r["differences_from_our_material"]: w("- %s"%one(x))
    w("")
    w("## Questions the agent raised for Arnaud"); w("")
    for x in r["questions_for_arnaud"]: w("- %s"%one(x))
    w("")
    w("## Agent's notes"); w("")
    w(r["notes"].replace(scratch,"<scratch>").replace("&amp;","&").replace("&gt;",">").replace("&lt;","<").strip()); w("")
    open("%s/%s.md"%(out,a["slug"]),"w",encoding="utf-8").write("\n".join(L))
print("claims written",tot)
