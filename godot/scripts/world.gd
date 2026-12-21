extends Node3D

const BUILDING_FACTORY = preload("res://scripts/building_factory.gd")

const SHOWCASE_TYPES := [
	"home", "tower", "hospital", "steelmill", "warehouse",
	"farm", "airport", "port", "stadium", "power",
	"ironmine", "police", "university", "bank", "hotel"
]

func _ready() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
	light.light_energy = 1.25
	add_child(light)

	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#9bb6c4")
	env.ambient_light_energy = 0.55
	environment.environment = env
	add_child(environment)

	for index in range(SHOWCASE_TYPES.size()):
		var kind: String = SHOWCASE_TYPES[index]
		var building: Node3D = BUILDING_FACTORY.build(kind, 2)
		var column := index % 5
		var row := floori(float(index) / 5.0)
		building.position = Vector3(float(column) * 4.0 - 8.0, 0.0, float(row) * 4.2 - 4.2)
		add_child(building)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 13.0, 19.0)
	add_child(camera)
	camera.look_at_from_position(camera.position, Vector3(0.0, 0.5, 0.0), Vector3.UP)
	camera.current = true
	camera.fov = 48.0
