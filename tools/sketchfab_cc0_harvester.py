#!/usr/bin/env python3
"""Download review-only CC0 Sketchfab models. Requires SKETCHFAB_API_TOKEN for file downloads."""
import hashlib, json, os, re, sys, urllib.parse, urllib.request
from pathlib import Path

ROOT=Path("godot/assets/polyhaven_candidates")
MANIFEST=ROOT/"candidate_manifest.json"
TOKEN=os.getenv("SKETCHFAB_API_TOKEN","").strip()
MAX_BYTES=int(os.getenv("MAX_MODEL_BYTES",str(50*1024*1024)))
TARGETS=[
 ("artillery self propelled howitzer cannon",["artillery","howitzer","self propelled howitzer","field gun"]),
 ("multiple launch rocket system MLRS",["multiple launch rocket","mlrs","rocket artillery"]),
 ("military radar mobile radar",["military radar","mobile radar","radar station"]),
 ("surface to air missile launcher",["surface to air missile","sam launcher","missile launcher"]),
 ("military air base air force base",["air base","airbase","air force base"]),
 ("airport air traffic control tower",["control tower","air traffic control tower"]),
 ("naval base naval dockyard",["naval base","naval dockyard","naval shipyard"]),
 ("tugboat harbor tug",["tugboat","tug boat","harbor tug","harbour tug"]),
 ("patrol boat coast guard vessel",["patrol boat","coast guard vessel"]),
 ("passenger ferry ship",["passenger ferry","ferry boat","ferry ship"]),
 ("container crane port gantry crane",["container crane","gantry crane","ship to shore crane"]),
 ("commercial passenger airplane airliner",["passenger airplane","passenger aircraft","commercial airliner","airliner"]),
 ("airport aircraft fuel tanker truck",["airport fuel truck","aircraft refueler","fuel tanker truck"]),
 ("airport baggage tractor tug",["baggage tractor","airport tug","baggage tug"]),
 ("airport fire rescue engine",["airport fire engine","airport crash tender","airport rescue vehicle"]),
 ("police patrol car vehicle",["police car","police vehicle","patrol car"]),
 ("ambulance emergency medical vehicle",["ambulance","emergency medical vehicle"]),
 ("fire engine fire truck vehicle",["fire engine","fire truck"]),
 ("garbage collection refuse truck",["garbage truck","refuse truck","waste collection truck"]),
 ("excavator construction machine",["excavator"]),
 ("bulldozer construction machine",["bulldozer","dozer"]),
 ("dump truck construction vehicle",["dump truck","tipper truck"]),
 ("mobile construction crane",["mobile crane","construction crane"]),
 ("police station building",["police station"]),
 ("fire station building",["fire station"]),
 ("bank building",["bank building"]),
 ("hotel building",["hotel building","hotel"]),
 ("parking garage multi storey car park",["parking garage","parking structure","multi storey car park","parking building"]),
]
def norm(s): return re.sub(r"[^a-z0-9]+"," ",str(s or "").lower()).strip()
def api(url, binary=False):
 req=urllib.request.Request(url,headers={"User-Agent":"HorizonCityWarfareAssetHarvester/1.0","Authorization":"Token "+TOKEN,"Accept":"application/json"})
 with urllib.request.urlopen(req,timeout=60) as r: return r.read() if binary else json.loads(r.read().decode())
def download(url,path):
 req=urllib.request.Request(url,headers={"User-Agent":"HorizonCityWarfareAssetHarvester/1.0","Authorization":"Token "+TOKEN})
 total=0; h=hashlib.sha256(); tmp=path.with_suffix(path.suffix+".part")
 path.parent.mkdir(parents=True,exist_ok=True)
 try:
  with urllib.request.urlopen(req,timeout=120) as r,tmp.open("wb") as f:
   while True:
    b=r.read(1024*1024)
    if not b: break
    total+=len(b)
    if total>MAX_BYTES: raise ValueError("model exceeds 50 MiB limit")
    h.update(b); f.write(b)
  tmp.replace(path)
  return total,h.hexdigest()
 except Exception:
  tmp.unlink(missing_ok=True); raise
def main():
 ROOT.mkdir(parents=True,exist_ok=True)
 data=json.loads(MANIFEST.read_text()) if MANIFEST.exists() else {"source":"Poly Haven + Sketchfab","candidates":[]}
 data["sources"]=["Poly Haven (CC0)","Sketchfab (CC0-filtered; downloadable API; requires token)"]
 if not TOKEN:
  data["sketchfab_last_run"]={"status":"SKIPPED_TOKEN_NOT_CONFIGURED","message":"Add repository Actions secret SKETCHFAB_API_TOKEN to enable Sketchfab downloads."}
  MANIFEST.write_text(json.dumps(data,indent=2,ensure_ascii=False)+"\n")
  print("SKETCHFAB_SKIPPED: add Actions secret SKETCHFAB_API_TOKEN; no unauthenticated or non-CC0 downloads attempted.")
  return 0
 known={x.get("asset_id") for x in data.get("candidates",[])}
 results=[]
 for query,aliases in TARGETS:
  try:
   params=urllib.parse.urlencode({"type":"models","q":query,"downloadable":"true","license":"cc0","count":24})
   hits=api("https://api.sketchfab.com/v3/search?"+params).get("results",[])
   match=None
   for hit in hits:
    name=hit.get("name",""); hay=" "+norm(name)+" "
    if not any(" "+norm(a)+" " in hay for a in aliases): continue
    uid=hit.get("uid")
    if not uid or uid in known: continue
    match=hit; break
   if not match:
    results.append({"query":query,"status":"NO_VERIFIED_CC0_MATCH"}); continue
   uid=match["uid"]
   dl=api("https://api.sketchfab.com/v3/models/"+uid+"/download")
   model=dl.get("glb") or dl.get("gltf")
   if not model or not model.get("url"):
    results.append({"query":query,"uid":uid,"status":"NO_GLB_DOWNLOAD_URL"}); continue
   size,sha=download(model["url"],ROOT/uid/(uid+".glb"))
   lic=match.get("license",{})
   item={"asset_id":"sketchfab_"+uid,"name":match.get("name",uid),"query":query,
    "source_url":"https://sketchfab.com/3d-models/"+uid,
    "source":"Sketchfab","license":"CC0","license_evidence":"Sketchfab search API returned license=cc0; downloadable endpoint supplied model file.",
    "authors":match.get("user",{}),"downloaded_bytes":size,"glb_path":str(ROOT/uid/(uid+".glb")),
    "glb_sha256":sha,"review_status":"UNREVIEWED_NOT_ASSIGNED",
    "glb_status":"DOWNLOADED_GL B_UNREVIEWED".replace(" ",""),
    "thumbnail_status":"PENDING_RENDER_FROM_EXACT_MODEL"}
   data.setdefault("candidates",[]).append(item); known.add(uid)
   results.append({"query":query,"uid":uid,"name":item["name"],"status":"DOWNLOADED_CC0","bytes":size})
   print("DOWNLOADED_CC0",uid,item["name"],size)
  except Exception as e:
   results.append({"query":query,"status":"ERROR","error":str(e)}); print("SKETCHFAB_ERROR",query,e,file=sys.stderr)
 data["sketchfab_last_run"]={"results":results,"downloaded":sum(x["status"]=="DOWNLOADED_CC0" for x in results)}
 MANIFEST.write_text(json.dumps(data,indent=2,ensure_ascii=False)+"\n")
 print(json.dumps(data["sketchfab_last_run"],indent=2))
 return 0
if __name__=="__main__": raise SystemExit(main())
