#!/usr/bin/env python3
"""Download review-only CC0 glTF candidates from the official Poly Haven API."""
import hashlib, json, os, re, shutil, sys, urllib.parse, urllib.request
from pathlib import Path, PurePosixPath

API="https://api.polyhaven.com"
UA="IronHorizonAssetHarvester/1.0 (https://github.com/tigerchat001-web/-HORIZON-CITY-WARFARE)"
ROOT=Path("godot/assets/polyhaven_candidates")
MANIFEST=ROOT/"candidate_manifest.json"
MAX_BYTES=int(os.getenv("MAX_MODEL_BYTES",str(40*1024*1024)))
RES=("2k","1k","4k","8k","16k","512")
TARGETS=[
"modern city hall government building","industrial factory manufacturing plant",
"power plant electricity station","oil refinery industrial facility",
"hospital medical building","school university campus building",
"airport terminal passenger airport","seaport harbor dock crane",
"cargo ship container vessel","military helicopter aircraft",
"military tank armored vehicle","railway train station",
"warehouse logistics distribution center","farm barn agricultural machinery",
"wind turbine","solar panel photovoltaic array","water treatment plant",
"lighthouse coastal tower","apartment residential building",
"market shopping center","stadium sports arena"]

def get(url):
    req=urllib.request.Request(url,headers={"User-Agent":UA,"Accept":"application/json"})
    with urllib.request.urlopen(req,timeout=60) as r: return json.loads(r.read().decode())

def safe_path(value):
    p=PurePosixPath(str(value).replace("\\","/"))
    if p.is_absolute() or any(x in ("",".","..") for x in p.parts): raise ValueError("Unsafe path "+str(value))
    return Path(*p.parts)

def choose(files):
    node=files.get("gltf",{})
    for res in list(RES)+[x for x in node if x not in RES]:
        branch=node.get(res,{})
        leaf=branch.get("gltf") if isinstance(branch,dict) else None
        if isinstance(leaf,dict) and leaf.get("url"): return res,leaf
    return None

def flatten(node,prefix=""):
    if isinstance(node,dict) and node.get("url"):
        out=[(prefix or "model.gltf",node)]
        for rel,item in (node.get("include") or {}).items(): out.extend(flatten(item,str(rel)))
        return out
    out=[]
    if isinstance(node,dict):
        for key,val in node.items():
            if key not in ("url","md5","size","include"):
                out.extend(flatten(val,(prefix+"/" if prefix else "")+str(key)))
    return out

def download(url,path,expected):
    path.parent.mkdir(parents=True,exist_ok=True); tmp=path.with_suffix(path.suffix+".part")
    h=hashlib.sha256(); total=0
    try:
        req=urllib.request.Request(url,headers={"User-Agent":UA})
        with urllib.request.urlopen(req,timeout=120) as r,tmp.open("wb") as f:
            while True:
                b=r.read(1024*1024)
                if not b: break
                total+=len(b)
                if total>MAX_BYTES: raise ValueError("File exceeds size safety limit")
                h.update(b); f.write(b)
        if expected and total!=expected: raise ValueError("Downloaded size mismatch")
        tmp.replace(path); return total,h.hexdigest()
    except Exception:
        tmp.unlink(missing_ok=True); raise

def main():
    ROOT.mkdir(parents=True,exist_ok=True)
    data=json.loads(MANIFEST.read_text()) if MANIFEST.exists() else {"source":"Poly Haven","license":"CC0 1.0","candidates":[]}
    known={x["asset_id"] for x in data["candidates"]}
    hashes={x.get("model_sha256") for x in data["candidates"]}
    run=[]; failures=[]
    for query in TARGETS:
        try:
            q=urllib.parse.urlencode({"q":query.lower(),"t":"models","limit":8,"min":0})
            hits=get(API+"/search?"+q).get("results",[])
            chosen=None
            for hit in hits[:8]:
                aid=hit.get("slug")
                if not aid or aid in known: continue
                info=get(API+"/info/"+urllib.parse.quote(aid,safe=""))
                selected=choose(get(API+"/files/"+urllib.parse.quote(aid,safe="")))
                if selected: chosen=(aid,info,selected); break
            if not chosen:
                run.append({"query":query,"status":"no-gltf-candidate"}); continue
            aid,info,(resolution,root)=chosen
            target=ROOT/aid; records=[]; total=0; model_hash=None
            for rel,node in flatten(root):
                dest=target/safe_path(rel)
                size,digest=download(node["url"],dest,node.get("size")); total+=size
                if total>MAX_BYTES: raise ValueError("Asset exceeds total size limit: "+aid)
                if dest.suffix.lower()==".gltf" and model_hash is None:
                    model_hash=digest; json.loads(dest.read_text(encoding="utf-8"))
                records.append({"path":str(dest).replace("\\","/"),"bytes":size,"sha256":digest})
            if model_hash and model_hash in hashes:
                shutil.rmtree(target,ignore_errors=True)
                run.append({"query":query,"asset_id":aid,"status":"duplicate-model-content"}); continue
            item={"asset_id":aid,"name":info.get("name",aid),"query":query,
              "source_url":"https://polyhaven.com/a/"+aid,"license":"CC0 1.0",
              "license_evidence":"Official Poly Haven API README and Terms state assets are CC0, including commercial use.",
              "authors":info.get("authors",{}),"resolution":resolution,"model_sha256":model_hash,
              "downloaded_bytes":total,"files":records,"review_status":"UNREVIEWED_NOT_ASSIGNED",
              "thumbnail_status":"NOT_RENDERED_FROM_MODEL"}
            data["candidates"].append(item); known.add(aid)
            if model_hash: hashes.add(model_hash)
            run.append({"query":query,"asset_id":aid,"status":"downloaded","bytes":total})
            print("DOWNLOADED",aid,total)
        except Exception as e:
            failures.append({"query":query,"error":str(e)}); print("FAILED",query,e,file=sys.stderr)
    data["last_run"]={"results":run,"failures":failures}
    MANIFEST.write_text(json.dumps(data,indent=2,ensure_ascii=False)+"\n")
    print(json.dumps({"downloaded":sum(x["status"]=="downloaded" for x in run),"results":run,"failures":failures},indent=2))
    return 0

if __name__=="__main__": raise SystemExit(main())
