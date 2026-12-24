"""Convert verified-name candidate glTF files to GLB and render exact-model review previews.
Run with: blender --background --python tools/convert_candidates_to_glb.py
"""
import hashlib, json
from pathlib import Path
import bpy
from mathutils import Vector

ROOT = Path("godot/assets/polyhaven_candidates")
manifest_path = ROOT / "candidate_manifest.json"
if not manifest_path.exists():
    print("No candidate manifest; nothing to convert.")
    raise SystemExit(0)

manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
failures = []
converted = 0

for item in manifest.get("candidates", []):
    if item.get("review_status") == "REJECTED_AUTOMATED_RELEVANCE_CHECK":
        item["glb_status"] = "REJECTED_NOT_CONVERTED"
        item["thumbnail_status"] = "REJECTED_NOT_RENDERED"
        continue

    folder = ROOT / item["asset_id"]
    # Accept source GLTF or already-binary GLB (e.g. Sketchfab CC0).
    source = next(iter(sorted(folder.glob("*.gltf"))), None)
    if source is None:
        source = next(iter(sorted(folder.glob("*.glb"))), None)
    if source is None:
        item["glb_status"] = "NO_ROOT_GLTF_OR_GLB"
        continue

    output = folder / (item["asset_id"] + "_review.glb")
    preview = folder / (item["asset_id"] + "_preview.png")
    try:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(source.resolve()))
        meshes = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
        if not meshes:
            raise RuntimeError("Imported glTF contains no mesh objects")

        bpy.ops.export_scene.gltf(filepath=str(output.resolve()), export_format="GLB", export_apply=True)
        if not output.exists() or output.stat().st_size < 1024:
            raise RuntimeError("Blender did not produce a valid-sized GLB")
        glb_hash = hashlib.sha256(output.read_bytes()).hexdigest()

        # Render the same imported scene/model; never use a generic substitute.
        corners = [obj.matrix_world @ Vector(corner) for obj in meshes for corner in obj.bound_box]
        minimum = Vector((min(v.x for v in corners), min(v.y for v in corners), min(v.z for v in corners)))
        maximum = Vector((max(v.x for v in corners), max(v.y for v in corners), max(v.z for v in corners)))
        center = (minimum + maximum) * 0.5
        extent = maximum - minimum
        largest = max(extent.x, extent.y, extent.z, 0.1)

        camera_data = bpy.data.cameras.new("ReviewCamera")
        camera = bpy.data.objects.new("ReviewCamera", camera_data)
        bpy.context.collection.objects.link(camera)
        camera.location = center + Vector((1.8, -2.4, 1.55)) * largest
        direction = center - camera.location
        camera.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
        camera_data.type = "ORTHO"
        camera_data.ortho_scale = largest * 1.85
        bpy.context.scene.camera = camera

        light_data = bpy.data.lights.new("ReviewKey", type="AREA")
        light = bpy.data.objects.new("ReviewKey", light_data)
        bpy.context.collection.objects.link(light)
        light.location = center + Vector((0.5, -1.2, 2.0)) * largest
        light_data.energy = 1800
        light_data.shape = "DISK"
        light_data.size = largest * 1.2

        scene = bpy.context.scene
        scene.render.resolution_x = 512
        scene.render.resolution_y = 512
        scene.render.resolution_percentage = 100
        scene.render.image_settings.file_format = "PNG"
        scene.render.film_transparent = False
        scene.render.filepath = str(preview.resolve())
        # Select an engine supported by the installed Blender (3.x or 4.x).
        available_engines = set(bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items.keys())
        if "BLENDER_EEVEE_NEXT" in available_engines:
            scene.render.engine = "BLENDER_EEVEE_NEXT"
        elif "BLENDER_EEVEE" in available_engines:
            scene.render.engine = "BLENDER_EEVEE"
        elif "CYCLES" in available_engines:
            scene.render.engine = "CYCLES"
            scene.cycles.samples = 16
        else:
            scene.render.engine = "BLENDER_WORKBENCH"
        bpy.ops.render.render(write_still=True)

        if not preview.exists() or preview.stat().st_size < 1024:
            raise RuntimeError("Exact-model preview render was not created")
        item["glb_path"] = str(output).replace("\\", "/")
        item["glb_sha256"] = glb_hash
        item["glb_bytes"] = output.stat().st_size
        item["glb_mesh_count"] = len(meshes)
        item["glb_status"] = "CONVERTED_UNREVIEWED"
        item["thumbnail_path"] = str(preview).replace("\\", "/")
        item["thumbnail_sha256"] = hashlib.sha256(preview.read_bytes()).hexdigest()
        item["thumbnail_status"] = "RENDERED_FROM_EXACT_GLB_UNREVIEWED"
        converted += 1
        print("CONVERTED_AND_RENDERED", item["asset_id"], len(meshes), output.stat().st_size)
    except Exception as error:
        failures.append({"asset_id":item["asset_id"],"error":str(error)})
        item["glb_status"] = "CONVERSION_OR_RENDER_FAILED"
        item["glb_error"] = str(error)

manifest["conversion_failures"] = failures
manifest["conversion_summary"] = {"converted_and_rendered":converted,"failures":len(failures)}
manifest_path.write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
print(json.dumps(manifest["conversion_summary"],indent=2))
