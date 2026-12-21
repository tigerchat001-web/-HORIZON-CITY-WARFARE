extends SceneTree

const FACTORY = preload("res://scripts/building_factory.gd")
const TYPES := [
	"hq", "road", "road_avenue", "road_highway", "road_dirt", "road_bridge", "road_snow", "road_industrial", "road_coastal", "road_mountain", "runway", "rail", "station", "bus", "home", "tower", "apartment", "market", "park",
	"hospital", "medical", "clinic", "ambulance", "stadium",
	"ironmine", "coalmine", "coppermin", "goldmine", "oilfield", "quarry", "forest",
	"steelmill", "cement", "refinery", "electronics", "machines", "vehicleFactory", "coalplant", "defence", "command", "lab",
	"goods", "foodplant", "farm", "water", "solar", "wind", "backupPower", "reservoir",
	"drainage", "sewage", "recycling", "landfill",
	"police", "policeHQ", "fire", "rescue", "shelter", "disaster", "base", "airBase", "navalBase",
	"kindergarten", "primary", "secondary", "college", "university", "library",
	"court", "parliament", "bank", "post", "hotel", "resort", "mall", "cinema", "museum", "business",
	"desertBazaar", "oasisFarm", "duneSolar", "sandworks", "riverHydro", "mountainFort", "coastResearch", "snowLab", "capitalForum",
	"warehouse", "shipyard", "shipTerminal", "airport", "port"
]

func _initialize() -> void:
	var seen_signatures: Dictionary = {}
	for kind in TYPES:
		var model: Node3D = FACTORY.build(kind, 1)
		if model.get_child_count() < 3:
			push_error("%s must be a multi-part model; found %d components" % [kind, model.get_child_count()])
			quit(1)
			return
		var signature := _geometry_signature(model)
		if seen_signatures.has(signature):
			push_error("Duplicate building geometry: %s matches %s" % [kind, seen_signatures[signature]])
			quit(1)
			return
		seen_signatures[signature] = kind
		model.free()
	print("PASS: %d building types have multi-part, distinct geometry signatures" % TYPES.size())
	quit(0)

func _geometry_signature(model: Node3D) -> String:
	var parts: Array[String] = []
	for child in model.get_children():
		if child is MeshInstance3D:
			var mesh: Mesh = child.mesh
			var shape := mesh.get_class()
			var dimensions := ""
			if mesh is BoxMesh:
				dimensions = str(mesh.size)
			elif mesh is CylinderMesh:
				dimensions = "%s/%s/%s" % [mesh.top_radius, mesh.bottom_radius, mesh.height]
			var material_signature := ""
			if mesh.material is StandardMaterial3D:
				material_signature = str(mesh.material.albedo_color)
			parts.append("%s:%s:%s:%s:%s" % [shape, dimensions, child.position, child.rotation, material_signature])
	parts.sort()
	return "|".join(parts)
