#!/usr/bin/env python3
"""Download only semantically matched, review-only CC0 Poly Haven models."""
import hashlib, json, os, re, shutil, sys, urllib.parse, urllib.request
from pathlib import Path, PurePosixPath

API = "https://api.polyhaven.com"
UA = "IronHorizonAssetHarvester/2.0 (https://github.com/tigerchat001-web/-HORIZON-CITY-WARFARE)"
ROOT = Path("godot/assets/polyhaven_candidates")
MANIFEST = ROOT / "candidate_manifest.json"
MAX_BYTES = int(os.getenv("MAX_MODEL_BYTES", str(50 * 1024 * 1024)))
RESOLUTIONS = ("1k", "512", "2k", "4k", "8k", "16k")

# Acceptance is deliberately fail-closed. A search hit must name the requested
# asset class; merely having a downloadable glTF file is never sufficient.
TARGETS = [
    {"query":"city hall government building", "match":["city hall","town hall","municipal building","government building"]},
    {"query":"industrial factory manufacturing plant building", "match":["factory","industrial plant","manufacturing plant"]},
    {"query":"power plant electricity station", "match":["power plant","power station","powerplant","powerstation"]},
    {"query":"oil refinery petrochemical plant", "match":["oil refinery","refinery","petrochemical plant"]},
    {"query":"hospital medical center clinic building", "match":["hospital","medical center","medical centre","clinic building"]},
    {"query":"school university campus building", "match":["school building","university","campus building","school campus"]},
    {"query":"airport passenger terminal building", "match":["airport","airport terminal","terminal building"]},
    {"query":"seaport harbor container terminal shipyard", "match":["seaport","harbor","harbour","container terminal","port terminal","shipyard","dockyard"]},
    {"query":"cargo ship container ship vessel", "match":["cargo ship","container ship","cargo vessel","container vessel"]},
    {"query":"helicopter aircraft", "match":["helicopter"]},
    {"query":"military tank armored vehicle", "match":["military tank","battle tank","armored vehicle","armoured vehicle"]},
    {"query":"railway station train station building", "match":["railway station","train station","rail station","station building"]},
    {"query":"warehouse logistics distribution center building", "match":["warehouse","distribution center","distribution centre","logistics center","logistics centre"]},
    {"query":"farm barn agricultural building", "match":["farm","barn","agricultural building","farm building"]},
    {"query":"wind turbine", "match":["wind turbine","windmill turbine"]},
    {"query":"solar array photovoltaic panels", "match":["solar array","solar panel","photovoltaic array","photovoltaic panel"]},
    {"query":"water treatment wastewater sewage plant", "match":["water treatment","wastewater treatment","sewage treatment"]},
    {"query":"lighthouse coastal navigation tower", "match":["lighthouse"]},
    {"query":"apartment residential building", "match":["apartment","apartments","residential building","apartment building"]},
    {"query":"market shopping center supermarket building", "match":["market hall","market building","shopping center","shopping centre","supermarket"]},
    {"query":"stadium sports arena", "match":["stadium","sports arena"]},
    # Additional missing military assets
    {"query":"artillery self propelled howitzer cannon", "match":["artillery","self propelled howitzer","howitzer","field gun"]},
    {"query":"multiple launch rocket system MLRS", "match":["multiple launch rocket","mlrs","rocket artillery"]},
    {"query":"military radar mobile radar air defense radar", "match":["military radar","mobile radar","air defense radar","radar station"]},
    {"query":"surface to air missile launcher SAM", "match":["surface to air missile","sam launcher","missile launcher"]},
    {"query":"military air base air force base", "match":["air base","airbase","air force base"]},
    {"query":"airport air traffic control tower", "match":["control tower","air traffic control tower"]},
    # Missing naval and port craft/equipment
    {"query":"naval base naval dockyard", "match":["naval base","naval dockyard","naval shipyard"]},
    {"query":"tugboat harbor tug", "match":["tugboat","tug boat","harbor tug","harbour tug"]},
    {"query":"patrol boat coast guard vessel", "match":["patrol boat","coast guard vessel"]},
    {"query":"passenger ferry ship", "match":["passenger ferry","ferry boat","ferry ship"]},
    {"query":"container crane port gantry crane", "match":["container crane","gantry crane","ship to shore crane"]},
    # Airport aircraft and ground services
    {"query":"commercial passenger airplane airliner", "match":["passenger airplane","passenger aircraft","commercial airliner","airliner"]},
    {"query":"airport aircraft fuel tanker truck", "match":["airport fuel truck","aircraft refueler","fuel tanker truck"]},
    {"query":"airport baggage tractor tug", "match":["baggage tractor","airport tug","baggage tug"]},
    {"query":"airport fire rescue engine", "match":["airport fire engine","airport crash tender","airport rescue vehicle"]},
    # City emergency and service fleet
    {"query":"police patrol car vehicle", "match":["police car","police vehicle","patrol car"]},
    {"query":"ambulance emergency medical vehicle", "match":["ambulance","emergency medical vehicle"]},
    {"query":"fire engine fire truck vehicle", "match":["fire engine","fire truck"]},
    {"query":"garbage collection refuse truck", "match":["garbage truck","refuse truck","waste collection truck"]},
    # Construction equipment
    {"query":"excavator construction machine", "match":["excavator"]},
    {"query":"bulldozer construction machine", "match":["bulldozer","dozer"]},
    {"query":"dump truck construction vehicle", "match":["dump truck","tipper truck"]},
    {"query":"mobile construction crane", "match":["mobile crane","construction crane"]},
    # Missing civic buildings
    {"query":"police station building", "match":["police station"]},
    {"query":"fire station building", "match":["fire station"]},
    {"query":"bank building", "match":["bank building","bank"]},
    {"query":"hotel building", "match":["hotel building","hotel"]},
    {"query":"parking garage multi storey car park", "match":["parking garage","parking structure","multi storey car park","parking building"]},
]
REJECT_TOKENS = {
    "desk","chair","table","crate","box","lamp","cliff","mountainside","dandelion",
    "console","football","supplies","hand","drill","press","pot",
    "escape","facade","furniture","prop"
}

def get(url):
    req = urllib.request.Request(url, headers={"User-Agent":UA,"Accept":"application/json"})
    with urllib.request.urlopen(req, timeout=60) as response:
        return json.loads(response.read().decode("utf-8"))

def normalize(value):
    value = re.sub(r"([a-z])([A-Z])", r"\1 \2", str(value or ""))
    return re.sub(r"[^a-z0-9]+", " ", value.lower()).strip()

def relevant(slug, name, target):
    text = " " + normalize(slug + " " + name) + " "
    tokens = set(text.split())
    if tokens & REJECT_TOKENS:
        return False
    for phrase in target["match"]:
        needle = " " + normalize(phrase) + " "
        if needle in text:
            return True
    return False

def safe_path(value):
    path = PurePosixPath(str(value).replace("\\", "/"))
    if path.is_absolute() or any(part in ("", ".", "..") for part in path.parts):
        raise ValueError("Unsafe asset path: " + str(value))
    return Path(*path.parts)

def choose_gltf(files):
    node = files.get("gltf", {})
    for resolution in list(RESOLUTIONS) + [key for key in node if key not in RESOLUTIONS]:
        branch = node.get(resolution, {})
        leaf = branch.get("gltf") if isinstance(branch, dict) else None
        if isinstance(leaf, dict) and leaf.get("url"):
            return resolution, leaf
    return None

def flatten(node, prefix=""):
    if isinstance(node, dict) and node.get("url"):
        output = [(prefix or "model.gltf", node)]
        for relative, item in (node.get("include") or {}).items():
            output.extend(flatten(item, str(relative)))
        return output
    output = []
    if isinstance(node, dict):
        for key, value in node.items():
            if key not in ("url", "md5", "size", "include"):
                output.extend(flatten(value, (prefix + "/" if prefix else "") + str(key)))
    return output

def download(url, path, expected):
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_suffix(path.suffix + ".part")
    digest = hashlib.sha256()
    total = 0
    try:
        request = urllib.request.Request(url, headers={"User-Agent":UA})
        with urllib.request.urlopen(request, timeout=120) as response, temporary.open("wb") as output:
            while True:
                chunk = response.read(1024 * 1024)
                if not chunk:
                    break
                total += len(chunk)
                if total > MAX_BYTES:
                    raise ValueError("File exceeds per-file size limit")
                digest.update(chunk)
                output.write(chunk)
        if expected and total != expected:
            raise ValueError("Downloaded size mismatch")
        temporary.replace(path)
        return total, digest.hexdigest()
    except Exception:
        temporary.unlink(missing_ok=True)
        raise

def geometry_digest(records):
    digest = hashlib.sha256()
    geometry = sorted((item["path"].rsplit("/", 1)[-1], item["sha256"])
                      for item in records
                      if Path(item["path"]).suffix.lower() in (".gltf", ".bin"))
    for name, value in geometry:
        digest.update(name.encode("utf-8"))
        digest.update(value.encode("ascii"))
    return digest.hexdigest() if geometry else None

def main():
    ROOT.mkdir(parents=True, exist_ok=True)
    data = json.loads(MANIFEST.read_text(encoding="utf-8")) if MANIFEST.exists() else {
        "source":"Poly Haven", "license":"CC0 1.0", "candidates":[]
    }
    # Reclassify the earlier fuzzy-search downloads. Keep them for traceability,
    # but prevent conversion or catalogue assignment unless they pass this gate.
    for item in data.get("candidates", []):
        # Recheck every legacy result against all supported asset classes:
        # the earlier search labels themselves were not trustworthy.
        if not any(relevant(item.get("asset_id"), item.get("name"), target) for target in TARGETS):
            item["review_status"] = "REJECTED_AUTOMATED_RELEVANCE_CHECK"
            item["rejection_reason"] = "Asset name/slug does not identify any supported building or vehicle class."
    known = {item["asset_id"] for item in data["candidates"]
             if item.get("review_status") != "REJECTED_AUTOMATED_RELEVANCE_CHECK"}
    geometry_hashes = {item.get("geometry_sha256") for item in data["candidates"]
                       if item.get("review_status") != "REJECTED_AUTOMATED_RELEVANCE_CHECK"}
    results, failures = [], []

    for target in TARGETS:
        query = target["query"]
        try:
            params = urllib.parse.urlencode({"q":query.lower(),"t":"models","limit":20,"min":0})
            hits = get(API + "/search?" + params).get("results", [])
            selected = None
            rejected = []
            for hit in hits:
                asset_id = hit.get("slug")
                if not asset_id or asset_id in known:
                    continue
                info = get(API + "/info/" + urllib.parse.quote(asset_id, safe=""))
                name = info.get("name") or hit.get("name") or asset_id
                if not relevant(asset_id, name, target):
                    rejected.append({"asset_id":asset_id,"name":name})
                    continue
                files = get(API + "/files/" + urllib.parse.quote(asset_id, safe=""))
                choice = choose_gltf(files)
                if choice:
                    selected = (asset_id, info, choice)
                    break
            if not selected:
                results.append({"query":query,"status":"NO_VERIFIED_MATCH","rejected_search_hits":rejected[:8]})
                continue

            asset_id, info, (resolution, root) = selected
            file_nodes = flatten(root)
            predicted = sum(int(node.get("size") or 0) for _, node in file_nodes)
            if predicted > MAX_BYTES:
                results.append({"query":query,"asset_id":asset_id,"status":"SKIPPED_TOTAL_SIZE_LIMIT","predicted_bytes":predicted})
                continue

            folder = ROOT / asset_id
            records, total = [], 0
            for relative, node in file_nodes:
                destination = folder / safe_path(relative)
                size, file_hash = download(node["url"], destination, node.get("size"))
                total += size
                if total > MAX_BYTES:
                    raise ValueError("Asset exceeded total size limit: " + asset_id)
                records.append({"path":str(destination).replace("\\","/"),"bytes":size,"sha256":file_hash})

            model_hash = geometry_digest(records)
            if model_hash and model_hash in geometry_hashes:
                shutil.rmtree(folder, ignore_errors=True)
                results.append({"query":query,"asset_id":asset_id,"status":"DUPLICATE_GEOMETRY"})
                continue
            item = {
                "asset_id":asset_id, "name":info.get("name",asset_id), "query":query,
                "source_url":"https://polyhaven.com/a/" + asset_id,
                "license":"CC0 1.0",
                "license_evidence":"Official Poly Haven API README and Terms state assets are CC0, including commercial use.",
                "authors":info.get("authors",{}), "resolution":resolution,
                "geometry_sha256":model_hash, "downloaded_bytes":total, "files":records,
                "review_status":"UNREVIEWED_NOT_ASSIGNED",
                "glb_status":"PENDING_CONVERSION",
                "thumbnail_status":"PENDING_RENDER_FROM_EXACT_MODEL"
            }
            data["candidates"].append(item)
            known.add(asset_id)
            if model_hash:
                geometry_hashes.add(model_hash)
            results.append({"query":query,"asset_id":asset_id,"status":"DOWNLOADED_VERIFIED_NAME","bytes":total})
            print("DOWNLOADED_VERIFIED_NAME", asset_id, total)
        except Exception as error:
            failures.append({"query":query,"error":str(error)})
            print("FAILED", query, error, file=sys.stderr)

    data["last_run"] = {"results":results,"failures":failures}
    MANIFEST.write_text(json.dumps(data,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
    print(json.dumps({
        "accepted":sum(item["status"]=="DOWNLOADED_VERIFIED_NAME" for item in results),
        "no_verified_match":sum(item["status"]=="NO_VERIFIED_MATCH" for item in results),
        "rejected_old_candidates":sum(item.get("review_status")=="REJECTED_AUTOMATED_RELEVANCE_CHECK" for item in data["candidates"]),
        "failures":failures
    },indent=2))
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
