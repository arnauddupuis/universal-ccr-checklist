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

import json,re,sys,glob,unicodedata
def ws(s):
    s=unicodedata.normalize("NFKC",s)
    for a,b in (("“",'"'),("”",'"'),("’","'"),("‘","'"),("–","-"),("—","-"),("&gt;",">"),("&lt;","<"),("&amp;","&")): s=s.replace(a,b)
    return re.sub(r"\s+"," ",s).strip().lower()
d=json.load(open(sys.argv[1]))
quotes=" || ".join(ws(c["quote"]) for a in d for c in a["result"]["claims"] if c["quote_found"])
ours=" || ".join(ws(open(f,encoding="utf-8").read()) for f in glob.glob("docs/step-1/templates/*.md")+["REQUIREMENTS.md"])
rep=open(sys.argv[2],encoding="utf-8").read()
rep2=rep.replace("“","\u0001").replace("”","\u0002")
qs=[q.replace("\u0001",'"').replace("\u0002",'"') for q in re.findall(r'"([^"\n]{6,})"',rep2)]
miss=[]
for q in qs:
    w=ws(q).rstrip(".,;:")
    if w in quotes: continue
    if w in ours: continue
    miss.append(q)
print("quoted strings:",len(qs),"not found in a verified quote or in our own material:",len(miss))
for m in miss: print("  MISS:",m[:160])
