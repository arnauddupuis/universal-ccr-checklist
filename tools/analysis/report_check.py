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
