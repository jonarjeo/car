#!/usr/bin/env bash
# Usage: post.sh "title" "text" [image-path]
# Adds an entry to feed.json (newest first, keep 30), commits and pushes to car.pdoom.art
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
TITLE="${1:-}"; TEXT="${2:-}"; IMG="${3:-}"
IMGREL=""
if [ -n "$IMG" ]; then
  ext="${IMG##*.}"; name="$(date +%s).${ext}"
  cp "$IMG" "img/$name"; IMGREL="img/$name"
fi
python3 - "$TITLE" "$TEXT" "$IMGREL" <<'PY'
import json,sys,datetime,os
t,x,i=sys.argv[1:4]
d=json.load(open('feed.json'))
e={"id":int(datetime.datetime.now().timestamp()*1000),"time":datetime.datetime.now(datetime.timezone.utc).isoformat(),"title":t,"text":x}
if i: e["image"]=i
d["entries"].insert(0,e); d["entries"]=d["entries"][:30]; d["updated"]=e["id"]
keep={en["image"] for en in d["entries"] if en.get("image")}
for f in os.listdir("img"):
    if "img/"+f not in keep and f!=".gitkeep": os.remove("img/"+f)
json.dump(d,open('feed.json','w'),indent=1)
PY
git add -A
git commit -qm "post: ${TITLE:0:50}"
git pull -q --rebase origin main 2>/dev/null || true
git push -q origin main
git push -q mirror main || true
echo "pushed; visible in ~30-90s at https://jonarjeo.github.io/car/"
