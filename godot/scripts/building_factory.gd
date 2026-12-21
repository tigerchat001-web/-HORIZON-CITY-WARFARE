class_name BuildingFactory
extends RefCounted
## Builds distinct, multi-part building silhouettes. Each building type has its
## own composition; shared helpers only create primitive mesh components.

const STONE := Color("#9aa9ad")
const GLASS := Color("#4f91ad")
const ROOF := Color("#354e5c")
const CONCRETE := Color("#687b80")
const METAL := Color("#87999c")
const GREEN := Color("#527b55")
const RED := Color("#b94d43")
const WHITE := Color("#e2e5df")
const YELLOW := Color("#d6ad55")

static func build(kind: String, level: int = 1) -> Node3D:
	var root := Node3D.new()
	root.name = "Building_" + kind
	root.set_meta("building_type", kind)
	root.set_meta("model_recipe", "iron_horizon_" + kind)
	var scale_factor := 1.0 + clampi(level - 1, 0, 4) * 0.08

	if kind in ["home", "house", "shelter"]:
		_add_box(root, "HouseBody", Vector3(0, 0.65, 0), Vector3(1.35, 1.3, 1.15), Color("#d6c5a4"))
		_add_box(root, "FrontGableRoof", Vector3(0, 1.48, 0), Vector3(1.58, 0.16, 1.38), ROOF, Vector3(0, 0, deg_to_rad(0)))
		_add_box(root, "Porch", Vector3(0, 0.25, 0.82), Vector3(0.72, 0.12, 0.48), CONCRETE)
		_add_box(root, "FrontDoor", Vector3(0, 0.42, 0.585), Vector3(0.22, 0.72, 0.035), ROOF)
		_add_box(root, "WindowLeft", Vector3(-0.42, 0.85, 0.585), Vector3(0.28, 0.32, 0.035), GLASS)
		_add_box(root, "WindowRight", Vector3(0.42, 0.85, 0.585), Vector3(0.28, 0.32, 0.035), GLASS)
		_add_box(root, "Chimney", Vector3(0.43, 1.78, -0.25), Vector3(0.2, 0.55, 0.2), RED)
	elif kind in ["tower", "apartment", "business", "hotel"]:
		_add_box(root, "RetailPodium", Vector3(0, 0.28, 0), Vector3(1.9, 0.56, 1.65), CONCRETE)
		_add_box(root, "TowerCore", Vector3(0, 1.65, 0), Vector3(1.12, 2.65 * scale_factor, 1.05), Color("#718b99"))
		for floor in range(1, 8):
			var y := 0.55 + float(floor) * 0.32
			_add_box(root, "GlassBand_%02d" % floor, Vector3(0, y, 0.535), Vector3(0.96, 0.12, 0.025), GLASS)
		_add_box(root, "RoofCrown", Vector3(0, 3.15 * scale_factor, 0), Vector3(1.28, 0.22, 1.2), ROOF)
		_add_box(root, "EntranceCanopy", Vector3(0, 0.68, 0.92), Vector3(0.82, 0.12, 0.35), YELLOW)
	elif kind in ["hospital", "medical", "clinic", "ambulance"]:
		_add_box(root, "MainWard", Vector3(0, 0.72, 0), Vector3(1.7, 1.44, 1.1), WHITE)
		_add_box(root, "EastWard", Vector3(1.05, 0.48, -0.05), Vector3(0.62, 0.96, 0.92), Color("#cbd9dd"))
		_add_box(root, "WestWard", Vector3(-1.05, 0.48, -0.05), Vector3(0.62, 0.96, 0.92), Color("#cbd9dd"))
		_add_box(root, "EmergencyCanopy", Vector3(0, 0.28, 0.78), Vector3(0.95, 0.12, 0.48), RED)
		_add_box(root, "MedicalCrossVertical", Vector3(0, 1.62, 0.57), Vector3(0.16, 0.48, 0.06), RED)
		_add_box(root, "MedicalCrossHorizontal", Vector3(0, 1.62, 0.57), Vector3(0.48, 0.16, 0.06), RED)
		_add_box(root, "AmbulanceGarage", Vector3(1.08, 0.22, 0.52), Vector3(0.56, 0.44, 0.55), ROOF)
	elif kind in ["steelmill", "factory", "vehicleFactory", "electronics", "machines", "cement", "goods"]:
		_add_box(root, "ProductionHallA", Vector3(-0.62, 0.48, 0), Vector3(1.05, 0.96, 1.35), Color("#87979a"))
		_add_box(root, "ProductionHallB", Vector3(0.58, 0.36, -0.08), Vector3(1.12, 0.72, 1.1), Color("#9babad"))
		_add_box(root, "LoadingBay", Vector3(0.55, 0.24, 0.72), Vector3(0.72, 0.48, 0.35), ROOF)
		_add_cylinder(root, "Smokestack", Vector3(-0.85, 1.45, -0.35), 0.14, 1.0, RED)
		_add_cylinder(root, "VentStack", Vector3(-0.35, 1.12, -0.48), 0.1, 0.48, METAL)
		_add_box(root, "PipeBridge", Vector3(0.15, 0.92, -0.62), Vector3(1.25, 0.1, 0.12), YELLOW)
		_add_box(root, "OfficeBlock", Vector3(0.95, 0.48, -0.72), Vector3(0.42, 0.96, 0.42), GLASS)
	elif kind in ["warehouse", "market"]:
		for bay in range(3):
			var x := -0.72 + float(bay) * 0.72
			_add_box(root, "StorageBay_%d" % bay, Vector3(x, 0.48, 0), Vector3(0.66, 0.96, 1.22), Color("#a3a69b"))
			_add_box(root, "RollupDoor_%d" % bay, Vector3(x, 0.34, 0.625), Vector3(0.46, 0.55, 0.035), ROOF)
		_add_box(root, "Canopy", Vector3(0, 1.02, 0), Vector3(2.35, 0.12, 1.42), RED)
		_add_box(root, "DispatchOffice", Vector3(1.22, 0.35, -0.42), Vector3(0.5, 0.7, 0.55), GLASS)
	elif kind in ["farm", "forest"]:
		_add_box(root, "Farmhouse", Vector3(-0.72, 0.42, -0.45), Vector3(0.72, 0.84, 0.7), Color("#d4c29b"))
		_add_box(root, "Barn", Vector3(0.55, 0.48, -0.4), Vector3(1.0, 0.96, 0.9), RED)
		_add_cylinder(root, "GrainSilo", Vector3(0.98, 0.9, 0.45), 0.27, 1.8, METAL)
		for row in range(4):
			_add_box(root, "CropRow_%d" % row, Vector3(-0.65 + row * 0.36, 0.08, 0.72), Vector3(0.12, 0.16, 0.68), GREEN)
	elif kind in ["airport", "airBase"]:
		_add_box(root, "PassengerTerminal", Vector3(0, 0.42, 0), Vector3(2.1, 0.84, 0.82), WHITE)
		_add_box(root, "GlassConcourse", Vector3(0, 0.48, 0.43), Vector3(1.72, 0.56, 0.08), GLASS)
		_add_box(root, "ControlTowerShaft", Vector3(1.18, 1.12, -0.22), Vector3(0.26, 1.45, 0.26), CONCRETE)
		_add_box(root, "ControlCab", Vector3(1.18, 1.92, -0.22), Vector3(0.52, 0.34, 0.52), GLASS)
		_add_box(root, "Hangar", Vector3(-1.25, 0.38, -0.85), Vector3(0.95, 0.76, 1.0), ROOF)
		_add_box(root, "Runway", Vector3(0, 0.025, 1.55), Vector3(3.5, 0.05, 0.45), Color("#343d42"))
	elif kind in ["port", "shipyard", "shipTerminal", "navalBase"]:
		_add_box(root, "PassengerOrCargoHall", Vector3(-0.72, 0.42, -0.25), Vector3(1.2, 0.84, 0.95), WHITE)
		_add_box(root, "Quay", Vector3(0.42, 0.12, 0.85), Vector3(2.5, 0.24, 0.8), CONCRETE)
		_add_box(root, "CraneMast", Vector3(0.9, 1.0, 0.25), Vector3(0.12, 1.8, 0.12), YELLOW)
		_add_box(root, "CraneBoom", Vector3(0.35, 1.85, 0.25), Vector3(1.2, 0.12, 0.12), YELLOW)
		_add_box(root, "CraneBrace", Vector3(0.65, 1.28, 0.25), Vector3(0.1, 1.0, 0.1), YELLOW)
		_add_box(root, "ContainerRed", Vector3(-0.45, 0.38, 0.72), Vector3(0.52, 0.52, 0.42), RED)
		_add_box(root, "ContainerBlue", Vector3(-1.0, 0.38, 0.72), Vector3(0.48, 0.52, 0.42), GLASS)
	elif kind in ["stadium"]:
		_add_cylinder(root, "StadiumBowl", Vector3(0, 0.32, 0), 1.45, 0.62, Color("#8d9c9d"))
		_add_cylinder(root, "Pitch", Vector3(0, 0.66, 0), 0.95, 0.04, GREEN)
		_add_box(root, "WestStand", Vector3(-1.1, 0.82, 0), Vector3(0.35, 0.72, 1.9), ROOF)
		_add_box(root, "EastStand", Vector3(1.1, 0.82, 0), Vector3(0.35, 0.72, 1.9), ROOF)
		_add_box(root, "RoofCanopy", Vector3(0, 1.3, 0), Vector3(2.45, 0.12, 0.35), WHITE)
	elif kind in ["power", "backupPower", "reservoir", "sewage", "recycling"]:
		_add_box(root, "UtilityHall", Vector3(-0.55, 0.42, 0), Vector3(1.0, 0.84, 1.0), CONCRETE)
		_add_cylinder(root, "TankA", Vector3(0.55, 0.72, -0.35), 0.36, 1.4, GLASS)
		_add_cylinder(root, "TankB", Vector3(0.55, 0.58, 0.48), 0.28, 1.1, METAL)
		_add_box(root, "PipeRun", Vector3(-0.05, 0.82, 0.6), Vector3(1.3, 0.1, 0.1), YELLOW)
		_add_cylinder(root, "Vent", Vector3(-0.9, 1.08, -0.3), 0.12, 0.48, ROOF)
	elif kind in ["ironmine", "coalmine", "coppermin", "goldmine", "quarry", "oilfield"]:
		_add_box(root, "ProcessingShed", Vector3(-0.55, 0.35, 0), Vector3(1.0, 0.7, 0.9), CONCRETE)
		_add_box(root, "HeadframeLeft", Vector3(0.45, 0.85, -0.3), Vector3(0.12, 1.7, 0.12), METAL)
		_add_box(root, "HeadframeRight", Vector3(0.95, 0.85, -0.3), Vector3(0.12, 1.7, 0.12), METAL)
		_add_box(root, "HeadframeTop", Vector3(0.7, 1.7, -0.3), Vector3(0.72, 0.12, 0.12), YELLOW)
		_add_box(root, "Conveyor", Vector3(0.3, 0.42, 0.62), Vector3(1.5, 0.12, 0.22), ROOF)
	elif kind in ["police", "policeHQ", "fire", "rescue"]:
		_add_box(root, "OperationsWing", Vector3(-0.35, 0.42, 0), Vector3(1.25, 0.84, 1.0), Color("#9eafb3"))
		_add_box(root, "GarageWing", Vector3(0.75, 0.34, 0), Vector3(0.8, 0.68, 1.05), ROOF)
		for bay in range(2):
			_add_box(root, "VehicleBay_%d" % bay, Vector3(0.48 + bay * 0.52, 0.28, 0.54), Vector3(0.36, 0.48, 0.04), GLASS)
		_add_box(root, "ServiceSign", Vector3(-0.35, 1.0, 0.52), Vector3(0.42, 0.12, 0.04), RED if kind == "fire" else GLASS)
	else:
		_add_box(root, "MainBlock", Vector3(0, 0.48, 0), Vector3(1.15, 0.96, 1.0), STONE)
		_add_box(root, "EntrancePortico", Vector3(0, 0.28, 0.62), Vector3(0.72, 0.56, 0.2), CONCRETE)
		_add_box(root, "LeftAnnex", Vector3(-0.82, 0.3, -0.1), Vector3(0.48, 0.6, 0.72), WHITE)
		_add_box(root, "RightAnnex", Vector3(0.82, 0.3, -0.1), Vector3(0.48, 0.6, 0.72), WHITE)
		_add_box(root, "RoofFeature", Vector3(0, 1.05, 0), Vector3(0.62, 0.18, 0.62), ROOF)

	root.scale = Vector3.ONE * scale_factor
	return root

static func _add_box(parent: Node3D, node_name: String, position: Vector3, size: Vector3, color: Color, rotation: Vector3 = Vector3.ZERO) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	mesh.material = material
	instance.mesh = mesh
	instance.position = position
	instance.rotation = rotation
	parent.add_child(instance)

static func _add_cylinder(parent: Node3D, node_name: String, position: Vector3, radius: float, height: float, color: Color) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.92
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.72
	mesh.material = material
	instance.mesh = mesh
	instance.position = position
	parent.add_child(instance)
