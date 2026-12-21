extends Node3D

const BUILDING_FACTORY = preload("res://scripts/building_factory.gd")
const REGIONAL_WORLD = preload("res://scripts/regional_world.gd")

@export var seconds_per_simulation_day: float = 60.0
var regional_state: Dictionary = {}
var simulation_clock := 0.0
var hud_label: Label

func _ready() -> void:
	regional_state = REGIONAL_WORLD.create_world()
	if not REGIONAL_WORLD.validate_world(regional_state):
		push_error("Native regional world failed its 11-city initialization.")
		return
	_setup_environment()
	_build_world_map()
	_setup_hud()
	print("Native Iron Horizon initialized: %d cities, %d regional routes." % [regional_state.cities.size(), regional_state.routes.size()])

func _process(delta: float) -> void:
	simulation_clock += delta
	if simulation_clock >= seconds_per_simulation_day:
		simulation_clock -= seconds_per_simulation_day
		REGIONAL_WORLD.advance_shipments(regional_state)
		REGIONAL_WORLD.simulate_day(regional_state)
		_update_hud()

func _setup_environment() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
	light.light_energy = 1.35
	add_child(light)

	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#9bb6c4")
	env.ambient_light_energy = 0.65
	environment.environment = env
	add_child(environment)

	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(74.0, 66.0)
	ground.mesh = ground_mesh
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color("#526b55")
	ground_material.roughness = 1.0
	ground.material_override = ground_material
	ground.position = Vector3(0.0, -0.18, 0.0)
	add_child(ground)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 39.0, 48.0)
	add_child(camera)
	camera.look_at_from_position(camera.position, Vector3(0.0, 0.0, 0.0), Vector3.UP)
	camera.current = true
	camera.fov = 48.0

func _build_world_map() -> void:
	for index in range(regional_state.cities.size()):
		var city: Dictionary = regional_state.cities[index]
		var region: Dictionary = city.region
		var city_root := Node3D.new()
		city_root.name = "City_%02d_%s" % [index + 1, city.name.replace(" ", "_")]
		var city_position := Vector3((float(region.x) - 26.0) * 0.95, 0.0, (float(region.y) - 27.0) * 0.95)
		city_root.position = city_position
		add_child(city_root)

		var district := MeshInstance3D.new()
		var district_mesh := BoxMesh.new()
		district_mesh.size = Vector3(8.2, 0.18, 7.0)
		district.mesh = district_mesh
		var district_material := StandardMaterial3D.new()
		district_material.albedo_color = Color("#387b70") if city.owned else Color("#647a83")
		district.material_override = district_material
		district.position = Vector3(0.0, 0.0, 0.0)
		city_root.add_child(district)

		var name_tag := Label3D.new()
		name_tag.text = "%s%s" % [city.name, " · PLAYER" if city.owned else " · AI"]
		name_tag.font_size = 34
		name_tag.outline_size = 6
		name_tag.position = Vector3(0.0, 2.8, -3.8)
		name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		city_root.add_child(name_tag)

		var displayed := mini(8, city.buildings.size())
		for building_index in range(displayed):
			var entry: Dictionary = city.buildings[building_index]
			var model: Node3D = BUILDING_FACTORY.build(str(entry.type), int(entry.level))
			var local_x := float(int(entry.x) - 10) * 0.42
			var local_z := float(int(entry.z) - 15) * 0.42
			model.position = Vector3(local_x, 0.12, local_z)
			model.scale = Vector3.ONE * 0.48
			city_root.add_child(model)

func _setup_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud_label = Label.new()
	hud_label.position = Vector2(18.0, 16.0)
	hud_label.add_theme_font_size_override("font_size", 18)
	hud_label.add_theme_color_override("font_color", Color("#e8f5f4"))
	hud_label.add_theme_color_override("font_shadow_color", Color("#101b25"))
	hud_label.add_theme_constant_override("shadow_offset_x", 2)
	hud_label.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(hud_label)
	_update_hud()

func _update_hud() -> void:
	if hud_label == null:
		return
	var player_cash := int(regional_state.cash)
	var stability := int(regional_state.world_stability)
	hud_label.text = "IRON HORIZON  |  11 CITIES  |  TREASURY $%s  |  WORLD STABILITY %d%%  |  DAY %d" % [str(player_cash), stability, int(regional_state.tick) + 1]
