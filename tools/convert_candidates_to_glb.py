"""Run with Blender: blender --background --python tools/convert_candidates_to_glb.py"""
import hashlib, json, sys
from pathlib import Path
import bpy

manifest_path=Path("godot/assets/polyhaven_candidates/candidate_manifest.json")
if not manifest_path.exists():
    print("No candidate manifest; nothing to convert.")
    raise SystemExit(0)
manifest=json.loads(manifest_path.read_text(encoding="utf-8"))
failures=[]
for item in manifest.get("candidates",[]):
    folder=Path("godot/assets/polyhaven_candidates")/item["asset_id"]
    source=next(iter(sorted(folder.glob("*.gltf"))),None)
    if source is None:
        item["glb_status"]="NO_ROOT_GLTF"
        continue
    output=folder/(item["asset_id"]+".glb")
    if output.exists():
        item["glb_path"]=str(output).replace("\\","/")
        item["glb_sha256"]=hashlib.sha256(output.read_bytes()).hexdigest()
        item["glb_status"]="CONVERTED"
        continue
    try:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(source.resolve()))
        bpy.ops.export_scene.gltf(filepath=str(output.resolve()),export_format="GLB",export_apply=True)
        if not output.exists() or output.stat().st_size < 1024:
            raise RuntimeError("Blender did not produce a valid-sized GLB")
        digest=hashlib.sha256(output.read_bytes()).hexdigest()
        item["glb_path"]=str(output).replace("\\","/")
        item["glb_sha256"]=digest
        item["glb_bytes"]=output.stat().st_size
        item["glb_status"]="CONVERTED_UNREVIEWED"
        print("CONVERTED",item["asset_id"],output.stat().st_size)
    except Exception as exc:
        failures.append({"asset_id":item["asset_id"],"error":str(exc)})
        item["glb_status"]="CONVERSION_FAILED"
        item["glb_error"]=str(exc)
manifest["conversion_failures"]=failures
manifest_path.write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
print(json.dumps({"converted":sum(x.get("glb_status") in ("CONVERTED","CONVERTED_UNREVIEWED") for x in manifest.get("candidates",[])),"failures":failures},indent=2))
