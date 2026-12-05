"""Repair limbgame.yyp after a merge: drop resources whose files no longer exist, add ones that exist on disk
but are missing from the project file. Run from the project folder (GameMaker closed):  python3 _tools/fix_yyp.py"""
import os, re, json, sys
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
p = os.path.join(root, "limbgame.yyp")
txt = open(p).read()
y = json.loads(re.sub(r",(\s*[}\]])", r"\1", txt))
have = {r["id"]["name"]: r["id"]["path"] for r in y["resources"]}
FOLDERS = ("sprites", "objects", "scripts", "tilesets", "rooms", "sounds", "fonts", "shaders", "paths", "timelines")
drop = [n for n, pa in have.items() if not os.path.exists(os.path.join(root, pa))]
add = []
for f in FOLDERS:
    d = os.path.join(root, f)
    if not os.path.isdir(d): continue
    for n in sorted(os.listdir(d)):
        if os.path.exists(os.path.join(d, n, n + ".yy")) and n not in have:
            add.append((n, f"{f}/{n}/{n}.yy"))
print("dropping:", drop); print("adding:", [n for n, _ in add])
lines = txt.split("\n")
out = []
for ln in lines:
    m = re.search(r'"name":\s*"([^"]+)"\s*,\s*"path"', ln)
    if m and m.group(1) in drop and '"id"' in ln: continue
    out.append(ln)
txt = "\n".join(out)
i = txt.index('"resources":[') if '"resources":[' in txt else txt.index('"resources": [')
j = txt.index("\n", i) + 1
ins = "".join(f'    {{"id":{{"name":"{n}","path":"{pa}",}},}},\n' for n, pa in add)
txt = txt[:j] + ins + txt[j:]
json.loads(re.sub(r",(\s*[}\]])", r"\1", txt))   # must still parse
open(p, "w").write(txt)
print("fixed", p)
