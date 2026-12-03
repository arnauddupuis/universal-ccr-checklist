import json,re,sys
d=json.load(open(sys.argv[1]))
slugs=sys.argv[2].split(","); pat=re.compile(sys.argv[3],re.I); mx=int(sys.argv[4]) if len(sys.argv)>4 else 40
n=0
for a in d:
    if a["slug"] not in slugs and slugs!=["all"]: continue
    r=a["result"]; src={s["id"]:s for s in r["sources"]}
    for c in r["claims"]:
        if not c["quote_found"]: continue
        if pat.search(c["statement"]+" "+c["quote"]):
            s=src[c["source_id"]]
            n+=1
            if n>mx: continue
            print("[%s|%s] %s"%(a["slug"],c["question"],c["statement"][:260]))
            print("    Q: \"%s\""%re.sub(r"\s+"," ",c["quote"])[:520])
            print("    SRC: %s — %s, %s (%s) %s | %s"%(s["publisher"][:40],s["title"][:70],s["revision_or_date"][:50],s["kind"],c["locator"][:60],s["url"][:110]))
print("matches:",n)
