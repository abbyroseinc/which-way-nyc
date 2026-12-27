#!/usr/bin/env bash
# Points the app at your live server:  bash server/connect.sh https://which-way-live.YOURNAME.workers.dev
set -euo pipefail; cd "$(dirname "$0")/.."; U=${1:-}
[[ $U =~ ^https://[a-z0-9.-]+$ ]] || { echo "Give the https address with nothing after it."; exit 1; }
python3 - "$U" <<'PY'
import json,re,sys
u=sys.argv[1];json.dump({'url':u},open('app/live.json','w'))
f='app/index.html';s=open(f).read();old=json.loads(open('server/.connected').read())['url'] if __import__('os').path.exists('server/.connected') else ''
if old: s=s.replace(' '+old,'')
s,n=re.subn(r"(connect-src [^;]*?)(;)",lambda m:m[1]+' '+u+m[2],s,count=1);assert n==1;open(f,'w').write(s);json.dump({'url':u},open('server/.connected','w'))
PY
echo "Connected. Now commit and push."
