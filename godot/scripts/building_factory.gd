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

	if kind == "hq":
		_add_box(root, "CityHallBase", Vector3(0, 0.35, 0), Vector3(1.8, 0.7, 1.35), WHITE)
		_add_box(root, "CouncilTower", Vector3(0, 1.05, -0.15), Vector3(0.78, 0.7, 0.78), Color("#b9b5a7"))
		_add_cylinder(root, "ClockDome", Vector3(0, 1.55, -0.15), 0.3, 0.32, YELLOW)
		_add_box(root, "CityHallSteps", Vector3(0, 0.12, 0.8), Vector3(1.0, 0.24, 0.35), CONCRETE)
	elif kind == "park":
		_add_box(root, "ParkGround", Vector3(0, 0.04, 0), Vector3(2.2, 0.08, 2.0), GREEN)
		_add_box(root, "Pond", Vector3(0.55, 0.1, 0.35), Vector3(0.8, 0.08, 0.55), GLASS)
		_add_box(root, "BenchSeat", Vector3(-0.6, 0.2, 0.4), Vector3(0.65, 0.08, 0.18), ROOF)
		_add_cylinder(root, "TreeTrunk", Vector3(-0.7, 0.45, -0.55), 0.1, 0.9, Color("#70513a"))
		_add_cylinder(root, "TreeCanopy", Vector3(-0.7, 1.0, -0.55), 0.42, 0.65, GREEN)
	elif kind == "foodplant":
		_add_box(root, "FoodProcessingHall", Vector3(-0.45, 0.4, 0), Vector3(1.2, 0.8, 1.0), WHITE)
		_add_box(root, "ColdStorage", Vector3(0.85, 0.34, -0.3), Vector3(0.62, 0.68, 0.72), GLASS)
		_add_cylinder(root, "MixingTank", Vector3(0.85, 0.68, 0.55), 0.25, 1.35, METAL)
		_add_box(root, "LoadingDock", Vector3(-0.35, 0.2, 0.7), Vector3(0.9, 0.4, 0.3), YELLOW)
	elif kind == "base":
		_add_box(root, "MilitaryHQ", Vector3(-0.5, 0.48, 0), Vector3(1.1, 0.96, 1.0), ROOF)
		_add_box(root, "Barracks", Vector3(0.8, 0.3, -0.4), Vector3(0.7, 0.6, 0.7), CONCRETE)
		_add_box(root, "WatchTower", Vector3(0.95, 0.95, 0.65), Vector3(0.18, 1.9, 0.18), METAL)
		_add_box(root, "RadarPlatform", Vector3(0.95, 1.95, 0.65), Vector3(0.65, 0.1, 0.65), YELLOW)
	elif kind == "forest":
		_add_box(root, "ForestryWorkshop", Vector3(-0.65, 0.28, 0), Vector3(0.75, 0.56, 0.75), ROOF)
		for tree in range(4):
			var x := -0.55 + float(tree % 2) * 1.1
			var z := -0.65 + float(tree / 2) * 1.2
			_add_cylinder(root, "TimberTrunk_%d" % tree, Vector3(x, 0.45, z), 0.09, 0.9, Color("#70513a"))
			_add_cylinder(root, "TimberCanopy_%d" % tree, Vector3(x, 1.0, z), 0.3, 0.6, GREEN)
	elif kind == "road":
		_add_box(root, "AsphaltCarriageway", Vector3(0, 0.06, 0), Vector3(3.0, 0.12, 0.72), Color("#343d42"))
		_add_box(root, "LeftRaisedCurb", Vector3(0, 0.12, -0.43), Vector3(3.0, 0.16, 0.12), CONCRETE)
		_add_box(root, "RightRaisedCurb", Vector3(0, 0.12, 0.43), Vector3(3.0, 0.16, 0.12), CONCRETE)
		_add_box(root, "LeftSidewalk", Vector3(0, 0.08, -0.62), Vector3(3.0, 0.08, 0.24), WHITE)
		_add_box(root, "RightSidewalk", Vector3(0, 0.08, 0.62), Vector3(3.0, 0.08, 0.24), WHITE)
		for marker in range(5):
			_add_box(root, "CenterLaneMark_%d" % marker, Vector3(-1.18 + marker * 0.58, 0.13, 0), Vector3(0.3, 0.025, 0.035), YELLOW)
	elif kind == "road_avenue":
		_add_box(root, "AvenueAsphalt", Vector3(0, 0.05, 0), Vector3(3.0, 0.1, 1.0), Color("#303a40"))
		_add_box(root, "AvenueMedian", Vector3(0, 0.12, 0), Vector3(3.0, 0.12, 0.12), GREEN)
		for side in [-1, 1]:
			_add_box(root, "AvenueCurb_%d" % side, Vector3(0, 0.13, side * 0.56), Vector3(3.0, 0.16, 0.1), CONCRETE)
			_add_box(root, "AvenueWalk_%d" % side, Vector3(0, 0.08, side * 0.72), Vector3(3.0, 0.08, 0.2), WHITE)
			_add_box(root, "AvenueLane_%d" % side, Vector3(0, 0.12, side * 0.27), Vector3(2.8, 0.025, 0.025), YELLOW)
		for lamp in range(3):
			var x := -1.15 + lamp * 1.15
			_add_cylinder(root, "AvenueLampPost_%d" % lamp, Vector3(x, 0.55, -0.88), 0.035, 1.1, METAL)
			_add_box(root, "AvenueLampHead_%d" % lamp, Vector3(x, 1.1, -0.88), Vector3(0.22, 0.06, 0.12), YELLOW)
	elif kind == "road_highway":
		_add_box(root, "HighwayDeck", Vector3(0, 0.12, 0), Vector3(3.2, 0.24, 1.15), Color("#30373d"))
		for side in [-1, 1]:
			_add_box(root, "HighwayShoulder_%d" % side, Vector3(0, 0.25, side * 0.53), Vector3(3.2, 0.04, 0.08), YELLOW)
			_add_box(root, "HighwayBarrier_%d" % side, Vector3(0, 0.42, side * 0.68), Vector3(3.2, 0.32, 0.08), METAL)
		for marker in range(7):
			_add_box(root, "HighwayDash_%d" % marker, Vector3(-1.35 + marker * 0.45, 0.255, 0), Vector3(0.22, 0.018, 0.035), WHITE)
	elif kind == "road_dirt":
		_add_box(root, "DirtTrackBed", Vector3(0, 0.04, 0), Vector3(3.0, 0.08, 0.95), Color("#9b7952"))
		for rut in [-1, 1]:
			_add_box(root, "WheelRut_%d" % rut, Vector3(0, 0.09, rut * 0.22), Vector3(3.0, 0.025, 0.12), Color("#70583f"))
		for stone in range(5):
			_add_cylinder(root, "RoadStone_%d" % stone, Vector3(-1.1 + stone * 0.55, 0.1, 0.38), 0.055, 0.045, CONCRETE)
	elif kind == "road_bridge":
		_add_box(root, "BridgeDeck", Vector3(0, 0.34, 0), Vector3(3.0, 0.24, 0.95), Color("#59666b"))
		for side in [-1, 1]:
			_add_box(root, "BridgeGirder_%d" % side, Vector3(0, 0.15, side * 0.4), Vector3(3.0, 0.3, 0.1), METAL)
			_add_box(root, "BridgeRail_%d" % side, Vector3(0, 0.65, side * 0.48), Vector3(3.0, 0.08, 0.08), YELLOW)
		for pier in range(3):
			_add_box(root, "BridgePier_%d" % pier, Vector3(-1.0 + pier, -0.2, 0), Vector3(0.18, 0.85, 0.72), CONCRETE)
	elif kind == "road_snow":
		_add_box(root, "SnowRoadBase", Vector3(0, 0.06, 0), Vector3(3.0, 0.12, 0.9), Color("#53616b"))
		_add_box(root, "SnowPackedLane", Vector3(0, 0.13, 0), Vector3(2.9, 0.025, 0.62), Color("#dbe5e9"))
		for side in [-1, 1]:
			_add_box(root, "SnowBank_%d" % side, Vector3(0, 0.18, side * 0.52), Vector3(3.0, 0.18, 0.18), WHITE)
			_add_box(root, "SnowMarker_%d" % side, Vector3(-1.2, 0.55, side * 0.63), Vector3(0.05, 0.8, 0.05), RED)
	elif kind == "road_mountain":
		_add_box(root, "MountainRoadCut", Vector3(0, 0.05, 0), Vector3(3.0, 0.1, 0.95), Color("#555b5e"))
		for side in [-1, 1]:
			_add_box(root, "MountainRetainingWall_%d" % side, Vector3(0, 0.35, side * 0.58), Vector3(3.0, 0.62, 0.12), Color("#827d72"))
			_add_box(root, "MountainSafetyRail_%d" % side, Vector3(0, 0.72, side * 0.68), Vector3(3.0, 0.08, 0.08), YELLOW)
		_add_box(root, "MountainCenterLine", Vector3(0, 0.12, 0), Vector3(2.8, 0.025, 0.035), WHITE)
	elif kind == "road_industrial":
		_add_box(root, "IndustrialRoadSlab", Vector3(0, 0.07, 0), Vector3(3.0, 0.14, 1.0), Color("#343a3d"))
		for side in [-1, 1]:
			_add_box(root, "IndustrialDrain_%d" % side, Vector3(0, 0.16, side * 0.56), Vector3(3.0, 0.04, 0.1), METAL)
			_add_box(root, "IndustrialKerb_%d" % side, Vector3(0, 0.17, side * 0.66), Vector3(3.0, 0.18, 0.08), YELLOW)
		_add_box(root, "HeavyAxleLane", Vector3(0, 0.16, 0), Vector3(2.9, 0.02, 0.035), WHITE)
	elif kind == "road_coastal":
		_add_box(root, "CoastalRoadSurface", Vector3(0, 0.06, 0), Vector3(3.0, 0.12, 0.9), Color("#505b60"))
		_add_box(root, "CoastalSeawall", Vector3(0, 0.24, 0.62), Vector3(3.0, 0.35, 0.12), CONCRETE)
		_add_box(root, "CoastalWalkway", Vector3(0, 0.1, -0.62), Vector3(3.0, 0.08, 0.24), WHITE)
		for post in range(5):
			_add_cylinder(root, "SeawallPost_%d" % post, Vector3(-1.25 + post * 0.62, 0.48, 0.62), 0.035, 0.48, YELLOW)
	elif kind == "runway":
		_add_box(root, "RunwayConcrete", Vector3(0, 0.035, 0), Vector3(3.4, 0.07, 1.3), Color("#454d52"))
		for edge in [-1, 1]:
			_add_box(root, "RunwayEdge_%d" % edge, Vector3(0, 0.08, edge * 0.58), Vector3(3.2, 0.025, 0.025), WHITE)
		for marker in range(9):
			_add_box(root, "RunwayCenter_%d" % marker, Vector3(-1.45 + marker * 0.36, 0.08, 0), Vector3(0.2, 0.025, 0.055), WHITE)
	elif kind == "rail":
		_add_box(root, "RailBed", Vector3(0, 0.04, 0), Vector3(3.0, 0.08, 0.65), Color("#5c5147"))
		_add_box(root, "RailLeft", Vector3(0, 0.12, -0.18), Vector3(3.0, 0.08, 0.06), METAL)
		_add_box(root, "RailRight", Vector3(0, 0.12, 0.18), Vector3(3.0, 0.08, 0.06), METAL)
		for tie in range(7):
			_add_box(root, "Sleeper_%d" % tie, Vector3(-1.3 + tie * 0.43, 0.1, 0), Vector3(0.12, 0.08, 0.55), ROOF)
	elif kind == "apartment":
		_add_box(root, "ApartmentBase", Vector3(0, 0.28, 0), Vector3(1.55, 0.56, 1.3), CONCRETE)
		_add_box(root, "ResidentialBlockA", Vector3(-0.42, 1.1, 0), Vector3(0.62, 1.65, 1.0), Color("#c6b9a1"))
		_add_box(root, "ResidentialBlockB", Vector3(0.42, 1.1, 0), Vector3(0.62, 1.65, 1.0), Color("#aebfc1"))
		_add_box(root, "SharedBalcony", Vector3(0, 1.3, 0.55), Vector3(1.35, 0.12, 0.08), GLASS)
	elif kind == "hotel":
		_add_box(root, "HotelPodium", Vector3(0, 0.3, 0), Vector3(1.9, 0.6, 1.55), CONCRETE)
		_add_box(root, "GuestTower", Vector3(0, 1.55, -0.12), Vector3(1.15, 2.5, 1.0), Color("#d5c7ad"))
		_add_box(root, "BalconyStack", Vector3(0, 1.5, 0.4), Vector3(1.22, 1.8, 0.08), GLASS)
		_add_box(root, "LobbyGlass", Vector3(0, 0.55, 0.79), Vector3(1.35, 0.45, 0.04), GLASS)
		_add_box(root, "RestaurantWing", Vector3(-1.15, 0.38, -0.2), Vector3(0.55, 0.76, 0.85), WHITE)
		_add_box(root, "Pool", Vector3(1.0, 0.08, 0.85), Vector3(0.8, 0.08, 0.55), Color("#368eb0"))
	elif kind == "refinery":
		_add_box(root, "ProcessHall", Vector3(-0.6, 0.42, 0), Vector3(1.1, 0.84, 1.0), CONCRETE)
		_add_cylinder(root, "CrudeTank", Vector3(0.65, 0.58, -0.45), 0.42, 1.16, METAL)
		_add_cylinder(root, "DistillationColumn", Vector3(0.55, 1.35, 0.45), 0.18, 2.5, YELLOW)
		_add_box(root, "PipeRack", Vector3(-0.1, 0.92, 0.48), Vector3(1.4, 0.1, 0.12), RED)
		_add_box(root, "ControlRoom", Vector3(-1.15, 0.38, -0.55), Vector3(0.42, 0.76, 0.45), GLASS)
	elif kind == "cement":
		_add_box(root, "KilnHouse", Vector3(-0.6, 0.4, 0), Vector3(1.0, 0.8, 1.1), CONCRETE)
		_add_cylinder(root, "RotaryKiln", Vector3(0.35, 0.65, 0.2), 0.32, 1.8, METAL)
		_add_cylinder(root, "SiloOne", Vector3(0.8, 0.85, -0.65), 0.26, 1.7, WHITE)
		_add_cylinder(root, "SiloTwo", Vector3(1.3, 0.85, -0.65), 0.26, 1.7, WHITE)
		_add_cylinder(root, "DustStack", Vector3(-0.95, 1.35, -0.35), 0.12, 1.2, ROOF)
	elif kind == "electronics":
		_add_box(root, "Cleanroom", Vector3(0, 0.42, 0), Vector3(1.8, 0.84, 1.35), Color("#c8d8d9"))
		_add_box(root, "GlassFacade", Vector3(0, 0.48, 0.69), Vector3(1.35, 0.55, 0.04), GLASS)
		_add_box(root, "ServerWing", Vector3(-1.15, 0.3, -0.3), Vector3(0.48, 0.6, 0.72), ROOF)
		for unit in range(3):
			_add_box(root, "HVAC_%d" % unit, Vector3(-0.55 + unit * 0.55, 0.96, -0.35), Vector3(0.3, 0.22, 0.3), METAL)
	elif kind == "machines":
		_add_box(root, "AssemblyHall", Vector3(-0.4, 0.48, 0), Vector3(1.6, 0.96, 1.25), Color("#87979a"))
		_add_box(root, "PartsStore", Vector3(0.85, 0.34, -0.55), Vector3(0.7, 0.68, 0.55), RED)
		_add_box(root, "GantryRail", Vector3(-0.35, 1.08, 0.0), Vector3(1.9, 0.12, 0.12), YELLOW)
		_add_box(root, "GantryLegA", Vector3(-1.1, 0.75, 0), Vector3(0.12, 0.75, 0.12), YELLOW)
		_add_box(root, "GantryLegB", Vector3(0.4, 0.75, 0), Vector3(0.12, 0.75, 0.12), YELLOW)
	elif kind == "vehicleFactory":
		_add_box(root, "VehicleAssembly", Vector3(-0.55, 0.42, 0), Vector3(1.25, 0.84, 1.2), ROOF)
		_add_box(root, "PaintShop", Vector3(0.75, 0.32, -0.35), Vector3(0.7, 0.64, 0.72), Color("#d2d7d1"))
		_add_box(root, "TestTrack", Vector3(0.2, 0.04, 1.0), Vector3(2.8, 0.06, 0.42), Color("#343d42"))
		_add_box(root, "Showroom", Vector3(0.95, 0.35, -0.95), Vector3(0.48, 0.7, 0.45), GLASS)
	elif kind == "goods":
		_add_box(root, "ConsumerGoodsHall", Vector3(0, 0.4, 0), Vector3(1.4, 0.8, 1.1), Color("#b9aa91"))
		_add_box(root, "PackagingWing", Vector3(0.95, 0.28, -0.25), Vector3(0.55, 0.56, 0.7), YELLOW)
		_add_box(root, "DispatchDock", Vector3(-0.35, 0.2, 0.68), Vector3(0.85, 0.4, 0.28), ROOF)
	elif kind == "market":
		_add_box(root, "MarketHall", Vector3(0, 0.38, 0), Vector3(1.7, 0.76, 1.25), Color("#e0d6bd"))
		_add_box(root, "AwningFront", Vector3(0, 0.78, 0.7), Vector3(1.9, 0.16, 0.25), RED)
		_add_box(root, "ProduceWing", Vector3(-1.05, 0.26, -0.2), Vector3(0.48, 0.52, 0.75), GREEN)
		_add_box(root, "SignBoard", Vector3(0, 0.96, 0.67), Vector3(0.7, 0.2, 0.05), YELLOW)
	elif kind == "university":
		_add_box(root, "LectureHall", Vector3(0, 0.55, 0), Vector3(1.7, 1.1, 1.25), Color("#c9b99b"))
		_add_box(root, "LibraryTower", Vector3(-1.05, 0.85, -0.2), Vector3(0.55, 1.7, 0.72), ROOF)
		_add_box(root, "ScienceWing", Vector3(1.05, 0.38, -0.25), Vector3(0.6, 0.76, 0.85), GLASS)
		_add_box(root, "CampusCanopy", Vector3(0, 1.18, 0.65), Vector3(1.1, 0.12, 0.25), WHITE)
	elif kind == "college":
		_add_box(root, "TeachingBlock", Vector3(-0.35, 0.42, 0), Vector3(1.25, 0.84, 1.0), Color("#c9b99b"))
		_add_box(root, "ClassroomWing", Vector3(0.75, 0.32, -0.15), Vector3(0.65, 0.64, 0.8), WHITE)
		_add_box(root, "EntranceHall", Vector3(0, 0.3, 0.62), Vector3(0.62, 0.6, 0.22), ROOF)
		_add_box(root, "ClockTower", Vector3(-0.75, 1.0, -0.25), Vector3(0.24, 1.0, 0.24), YELLOW)
	elif kind == "secondary":
		_add_box(root, "HighSchoolBlock", Vector3(0, 0.5, 0), Vector3(1.6, 1.0, 1.15), Color("#bcae91"))
		_add_box(root, "ScienceLab", Vector3(1.0, 0.34, -0.2), Vector3(0.55, 0.68, 0.78), GLASS)
		_add_box(root, "SportsHall", Vector3(-1.0, 0.34, -0.2), Vector3(0.55, 0.68, 0.85), ROOF)
		_add_box(root, "AssemblyCanopy", Vector3(0, 1.08, 0.68), Vector3(0.9, 0.12, 0.2), YELLOW)
	elif kind == "primary":
		_add_box(root, "PrimaryClassroom", Vector3(0, 0.34, 0), Vector3(1.35, 0.68, 1.0), Color("#d5c39c"))
		_add_box(root, "PlayroomWing", Vector3(0.82, 0.28, -0.15), Vector3(0.48, 0.56, 0.72), RED)
		_add_box(root, "Playground", Vector3(-0.75, 0.08, 0.75), Vector3(0.9, 0.16, 0.6), GREEN)
		_add_box(root, "FlagPole", Vector3(-0.85, 0.8, -0.35), Vector3(0.06, 1.6, 0.06), METAL)
	elif kind == "kindergarten":
		_add_box(root, "KindergartenHall", Vector3(0, 0.32, 0), Vector3(1.2, 0.64, 0.9), Color("#e0b96f"))
		_add_box(root, "ActivityRoom", Vector3(0.82, 0.26, -0.1), Vector3(0.48, 0.52, 0.68), WHITE)
		_add_box(root, "CoveredPlayArea", Vector3(0, 0.55, 0.75), Vector3(1.35, 0.12, 0.4), RED)
		_add_cylinder(root, "PlayTower", Vector3(-0.82, 0.48, -0.2), 0.22, 0.96, YELLOW)
	elif kind == "library":
		_add_box(root, "LibraryReadingHall", Vector3(0, 0.42, 0), Vector3(1.4, 0.84, 1.0), Color("#a98f70"))
		_add_box(root, "BookStackTower", Vector3(-0.88, 0.7, -0.2), Vector3(0.42, 1.4, 0.6), ROOF)
		_add_box(root, "GlassReadingRoom", Vector3(0.82, 0.32, 0), Vector3(0.48, 0.64, 0.8), GLASS)
		_add_box(root, "EntranceSteps", Vector3(0, 0.1, 0.62), Vector3(0.8, 0.2, 0.3), CONCRETE)
	elif kind == "bank":
		_add_box(root, "BankBase", Vector3(0, 0.35, 0), Vector3(1.8, 0.7, 1.35), WHITE)
		for col in range(4):
			_add_box(root, "BankColumn_%d" % col, Vector3(-0.65 + col * 0.43, 0.85, 0.72), Vector3(0.12, 1.0, 0.12), STONE)
		_add_box(root, "VaultWing", Vector3(0.95, 0.42, -0.2), Vector3(0.55, 0.84, 0.85), ROOF)
		_add_box(root, "BankRoof", Vector3(0, 1.42, 0), Vector3(2.0, 0.16, 1.5), YELLOW)
	elif kind == "parliament":
		_add_box(root, "CivicLeftWing", Vector3(-0.85, 0.42, 0), Vector3(0.72, 0.84, 1.2), WHITE)
		_add_box(root, "CivicChamber", Vector3(0, 0.62, -0.1), Vector3(1.0, 1.24, 1.0), Color("#d8d5c9"))
		_add_box(root, "CivicRightWing", Vector3(0.85, 0.42, 0), Vector3(0.72, 0.84, 1.2), WHITE)
		_add_cylinder(root, "Dome", Vector3(0, 1.35, -0.1), 0.42, 0.55, YELLOW)
		_add_box(root, "FrontSteps", Vector3(0, 0.12, 0.82), Vector3(1.25, 0.24, 0.38), CONCRETE)
	elif kind == "court":
		_add_box(root, "CourtHall", Vector3(0, 0.42, 0), Vector3(1.6, 0.84, 1.2), WHITE)
		_add_box(root, "CourtSteps", Vector3(0, 0.12, 0.78), Vector3(1.0, 0.24, 0.35), CONCRETE)
		for col in range(3):
			_add_box(root, "CourtColumn_%d" % col, Vector3(-0.5 + col * 0.5, 0.85, 0.62), Vector3(0.1, 0.85, 0.1), YELLOW)
		_add_box(root, "CourtClock", Vector3(0, 1.12, -0.3), Vector3(0.42, 0.28, 0.08), ROOF)
	elif kind == "cinema":
		_add_box(root, "PublicHall", Vector3(0, 0.42, 0), Vector3(1.6, 0.84, 1.2), Color("#c8c5b8"))
		_add_box(root, "FeatureFacade", Vector3(0, 0.58, 0.63), Vector3(1.1, 0.55, 0.05), GLASS)
		_add_box(root, "AuditoriumWing", Vector3(0.95, 0.34, -0.15), Vector3(0.65, 0.68, 0.9), ROOF if kind == "cinema" else YELLOW)
		_add_box(root, "EntryMarquee", Vector3(0, 1.02, 0.68), Vector3(0.9, 0.12, 0.08), RED)
	elif kind == "resort":
		_add_box(root, "Reception", Vector3(0, 0.35, -0.45), Vector3(1.2, 0.7, 0.8), WHITE)
		for villa in range(3):
			_add_box(root, "BeachVilla_%d" % villa, Vector3(-1.0 + villa * 1.0, 0.28, 0.55), Vector3(0.72, 0.56, 0.62), Color("#d7c7a5"))
		_add_box(root, "SwimmingPool", Vector3(0.9, 0.08, -0.75), Vector3(1.0, 0.08, 0.55), Color("#348fb0"))
		_add_box(root, "BeachDeck", Vector3(-0.95, 0.08, -0.72), Vector3(0.85, 0.08, 0.5), YELLOW)
	elif kind == "fire":
		_add_box(root, "FireOperations", Vector3(-0.45, 0.42, 0), Vector3(1.15, 0.84, 1.0), RED)
		_add_box(root, "FireGarage", Vector3(0.75, 0.38, 0), Vector3(0.82, 0.76, 1.05), WHITE)
		_add_box(root, "GarageDoor", Vector3(0.75, 0.32, 0.55), Vector3(0.58, 0.58, 0.04), ROOF)
		_add_box(root, "TrainingTower", Vector3(-1.0, 0.9, -0.35), Vector3(0.28, 1.8, 0.28), YELLOW)
	elif kind == "clinic":
		_add_box(root, "ClinicBlock", Vector3(0, 0.36, 0), Vector3(1.35, 0.72, 1.0), WHITE)
		_add_box(root, "ReceptionWing", Vector3(-0.82, 0.25, 0.0), Vector3(0.38, 0.5, 0.72), GLASS)
		_add_box(root, "MedicalSign", Vector3(0, 0.82, 0.54), Vector3(0.38, 0.12, 0.05), RED)
	elif kind == "navalBase":
		_add_box(root, "CommandBuilding", Vector3(-0.65, 0.48, -0.2), Vector3(1.1, 0.96, 0.9), ROOF)
		_add_box(root, "RadarMast", Vector3(0.35, 1.0, -0.2), Vector3(0.12, 2.0, 0.12), METAL)
		_add_cylinder(root, "RadarDish", Vector3(0.35, 2.05, -0.2), 0.38, 0.08, YELLOW)
		_add_box(root, "Pier", Vector3(0.55, 0.12, 0.9), Vector3(2.0, 0.24, 0.65), CONCRETE)
	elif kind == "shipyard":
		_add_box(root, "DryDock", Vector3(0, 0.12, 0.5), Vector3(2.4, 0.24, 1.3), Color("#496b7a"))
		_add_box(root, "FabricationHall", Vector3(-0.65, 0.5, -0.55), Vector3(1.0, 1.0, 0.9), ROOF)
		_add_box(root, "ShipCraneMast", Vector3(0.9, 1.0, -0.4), Vector3(0.14, 2.0, 0.14), YELLOW)
		_add_box(root, "ShipCraneArm", Vector3(0.3, 1.92, -0.4), Vector3(1.3, 0.14, 0.14), YELLOW)
	elif kind == "power":
		_add_box(root, "TurbineHall", Vector3(-0.55, 0.48, 0), Vector3(1.1, 0.96, 1.2), CONCRETE)
		for tower in range(2):
			_add_cylinder(root, "CoolingTower_%d" % tower, Vector3(0.65 + tower * 0.65, 0.72, -0.2), 0.38, 1.44, Color("#d1d4ce"))
		_add_cylinder(root, "ExhaustStack", Vector3(-0.9, 1.28, -0.5), 0.14, 1.1, ROOF)
	elif kind == "airport":
		_add_box(root, "PassengerTerminal", Vector3(0, 0.42, 0), Vector3(2.1, 0.84, 0.82), WHITE)
		_add_box(root, "GlassConcourse", Vector3(0, 0.48, 0.43), Vector3(1.72, 0.56, 0.08), GLASS)
		_add_box(root, "ControlTowerShaft", Vector3(1.18, 1.12, -0.22), Vector3(0.26, 1.45, 0.26), CONCRETE)
		_add_box(root, "ControlCab", Vector3(1.18, 1.92, -0.22), Vector3(0.52, 0.34, 0.52), GLASS)
		_add_box(root, "Hangar", Vector3(-1.25, 0.38, -0.85), Vector3(0.95, 0.76, 1.0), ROOF)
		_add_box(root, "Runway", Vector3(0, 0.025, 1.55), Vector3(3.5, 0.05, 0.45), Color("#343d42"))
	elif kind == "business":
		_add_box(root, "CorporatePodium", Vector3(0, 0.3, 0), Vector3(1.8, 0.6, 1.5), CONCRETE)
		_add_box(root, "GlassOfficeSpire", Vector3(0, 1.55, 0), Vector3(0.92, 2.5, 0.92), GLASS)
		_add_box(root, "SkyLobby", Vector3(0, 1.45, 0.48), Vector3(1.02, 0.28, 0.05), YELLOW)
		_add_box(root, "Antenna", Vector3(0, 2.95, 0), Vector3(0.08, 0.8, 0.08), METAL)
	elif kind == "shelter":
		_add_box(root, "ShelterMain", Vector3(0, 0.35, 0), Vector3(1.5, 0.7, 1.0), Color("#b7aa8b"))
		_add_box(root, "CoveredEntrance", Vector3(0, 0.62, 0.65), Vector3(0.9, 0.12, 0.35), ROOF)
		_add_box(root, "SleepingWing", Vector3(-0.95, 0.28, -0.15), Vector3(0.45, 0.56, 0.7), WHITE)
		_add_box(root, "WaterTank", Vector3(0.9, 0.72, -0.4), Vector3(0.38, 0.8, 0.38), METAL)
	elif kind == "policeHQ":
		_add_box(root, "CommandTower", Vector3(0, 0.85, -0.2), Vector3(0.78, 1.7, 0.8), Color("#45677f"))
		_add_box(root, "DispatchWing", Vector3(-0.9, 0.34, 0), Vector3(0.72, 0.68, 1.0), WHITE)
		_add_box(root, "GarageWing", Vector3(0.9, 0.3, 0.2), Vector3(0.7, 0.6, 1.1), ROOF)
		_add_box(root, "BlueBeacon", Vector3(0, 1.82, -0.2), Vector3(0.22, 0.12, 0.22), GLASS)
	elif kind == "rescue":
		_add_box(root, "RescueDispatch", Vector3(-0.4, 0.38, 0), Vector3(1.0, 0.76, 0.9), WHITE)
		_add_box(root, "Helipad", Vector3(0.85, 0.08, -0.35), Vector3(1.1, 0.12, 1.1), CONCRETE)
		_add_box(root, "RescueTower", Vector3(0.85, 0.55, -0.35), Vector3(0.18, 0.82, 0.18), RED)
		_add_box(root, "RescueCrossbar", Vector3(0.85, 0.98, -0.35), Vector3(0.55, 0.08, 0.08), RED)
	elif kind == "ambulance":
		_add_box(root, "AmbulanceGarage", Vector3(0, 0.34, 0), Vector3(1.7, 0.68, 1.1), WHITE)
		_add_box(root, "VehicleDoorA", Vector3(-0.42, 0.3, 0.58), Vector3(0.52, 0.54, 0.04), RED)
		_add_box(root, "VehicleDoorB", Vector3(0.42, 0.3, 0.58), Vector3(0.52, 0.54, 0.04), RED)
		_add_box(root, "DispatchOffice", Vector3(0.95, 0.45, -0.3), Vector3(0.5, 0.9, 0.6), GLASS)
	elif kind == "medical":
		_add_box(root, "MedicalTower", Vector3(0, 0.95, 0), Vector3(1.0, 1.9, 1.0), WHITE)
		_add_box(root, "SurgeryWing", Vector3(-0.9, 0.42, 0), Vector3(0.7, 0.84, 1.2), Color("#c9dadd"))
		_add_box(root, "ResearchWing", Vector3(0.9, 0.42, 0), Vector3(0.7, 0.84, 1.2), GLASS)
		_add_box(root, "MedicalCross", Vector3(0, 1.98, 0.53), Vector3(0.48, 0.12, 0.05), RED)
	elif kind == "pharmacy":
		_add_box(root, "PharmacyShop", Vector3(0, 0.32, 0), Vector3(1.25, 0.64, 0.9), WHITE)
		_add_box(root, "GreenSign", Vector3(0, 0.72, 0.48), Vector3(0.85, 0.16, 0.05), GREEN)
		_add_box(root, "DispensaryWing", Vector3(0.82, 0.25, -0.2), Vector3(0.38, 0.5, 0.55), GLASS)
	elif kind == "disaster":
		_add_box(root, "EmergencyOperations", Vector3(-0.45, 0.4, 0), Vector3(1.2, 0.8, 1.0), ROOF)
		_add_box(root, "WarningTower", Vector3(0.72, 1.0, -0.3), Vector3(0.18, 2.0, 0.18), RED)
		_add_box(root, "AntennaCrossbar", Vector3(0.72, 1.72, -0.3), Vector3(0.75, 0.1, 0.1), YELLOW)
		_add_box(root, "ShelterAnnex", Vector3(0.85, 0.28, 0.65), Vector3(0.62, 0.56, 0.65), WHITE)
	elif kind == "mall":
		_add_box(root, "MallAtrium", Vector3(0, 0.48, 0), Vector3(1.8, 0.96, 1.35), WHITE)
		_add_box(root, "AtriumGlass", Vector3(0, 1.0, 0), Vector3(0.82, 0.08, 1.42), GLASS)
		_add_box(root, "RetailEastWing", Vector3(1.05, 0.32, 0), Vector3(0.62, 0.64, 1.0), Color("#b7a68f"))
		_add_box(root, "RetailWestWing", Vector3(-1.05, 0.32, 0), Vector3(0.62, 0.64, 1.0), Color("#b7a68f"))
	elif kind == "cinema":
		_add_box(root, "Auditorium", Vector3(0, 0.48, -0.1), Vector3(1.8, 0.96, 1.3), ROOF)
		_add_box(root, "ScreenTower", Vector3(0, 0.85, 0.62), Vector3(1.1, 0.62, 0.06), GLASS)
		_add_box(root, "TicketLobby", Vector3(0, 0.24, 0.9), Vector3(0.9, 0.48, 0.35), RED)
		_add_box(root, "Marquee", Vector3(0, 1.2, 0.9), Vector3(1.2, 0.16, 0.1), YELLOW)
	elif kind == "museum":
		_add_box(root, "GalleryHall", Vector3(0, 0.45, 0), Vector3(1.7, 0.9, 1.2), Color("#d4d0c3"))
		_add_box(root, "GlassAtrium", Vector3(0, 0.88, 0), Vector3(0.9, 0.12, 1.35), GLASS)
		_add_box(root, "SculptureWing", Vector3(-1.05, 0.32, -0.2), Vector3(0.55, 0.64, 0.8), WHITE)
		_add_cylinder(root, "Monument", Vector3(0.95, 0.55, 0.45), 0.2, 1.1, YELLOW)
	elif kind == "post":
		_add_box(root, "PostOffice", Vector3(0, 0.34, 0), Vector3(1.2, 0.68, 0.9), Color("#d7c8a6"))
		_add_box(root, "SortingAnnex", Vector3(0.8, 0.28, -0.15), Vector3(0.55, 0.56, 0.72), WHITE)
		_add_box(root, "PostSign", Vector3(0, 0.76, 0.5), Vector3(0.5, 0.14, 0.05), RED)
	elif kind == "drainage":
		_add_box(root, "PumpHouse", Vector3(-0.55, 0.32, 0), Vector3(0.9, 0.64, 0.9), CONCRETE)
		_add_cylinder(root, "DrainPipeA", Vector3(0.45, 0.28, 0.1), 0.18, 1.2, METAL)
		_add_cylinder(root, "DrainPipeB", Vector3(0.95, 0.28, 0.1), 0.18, 1.2, METAL)
		_add_box(root, "Channel", Vector3(0.2, 0.08, 0.82), Vector3(1.7, 0.16, 0.28), Color("#496e80"))
	elif kind == "reservoir":
		_add_cylinder(root, "WaterTank", Vector3(0, 0.85, 0), 0.68, 1.7, GLASS)
		_add_cylinder(root, "TankRoof", Vector3(0, 1.75, 0), 0.72, 0.12, WHITE)
		_add_box(root, "PumpStation", Vector3(1.0, 0.3, 0), Vector3(0.6, 0.6, 0.7), CONCRETE)
		_add_box(root, "OutletPipe", Vector3(0.72, 0.48, 0.4), Vector3(0.9, 0.12, 0.12), YELLOW)
	elif kind == "sewage":
		_add_box(root, "TreatmentHall", Vector3(-0.65, 0.36, 0), Vector3(0.9, 0.72, 0.9), CONCRETE)
		_add_cylinder(root, "ClarifierOne", Vector3(0.55, 0.18, -0.4), 0.52, 0.36, Color("#668f91"))
		_add_cylinder(root, "ClarifierTwo", Vector3(0.55, 0.18, 0.65), 0.42, 0.36, Color("#668f91"))
		_add_box(root, "PipeBridge", Vector3(-0.05, 0.65, 0.2), Vector3(1.5, 0.1, 0.1), YELLOW)
	elif kind == "recycling":
		_add_box(root, "SortingPlant", Vector3(-0.4, 0.4, 0), Vector3(1.1, 0.8, 1.0), GREEN)
		_add_box(root, "Conveyor", Vector3(0.75, 0.3, 0.5), Vector3(1.0, 0.12, 0.22), METAL)
		_add_box(root, "BaleStackA", Vector3(0.8, 0.2, -0.45), Vector3(0.42, 0.4, 0.42), YELLOW)
		_add_box(root, "BaleStackB", Vector3(1.2, 0.2, -0.45), Vector3(0.42, 0.4, 0.42), RED)
	elif kind == "landfill":
		_add_box(root, "WasteMound", Vector3(0, 0.22, 0), Vector3(1.8, 0.44, 1.3), GREEN)
		_add_box(root, "SortingShed", Vector3(-0.85, 0.4, -0.5), Vector3(0.65, 0.8, 0.65), ROOF)
		_add_cylinder(root, "GasVentA", Vector3(0.55, 0.55, 0.25), 0.08, 1.1, METAL)
		_add_cylinder(root, "GasVentB", Vector3(0.95, 0.5, -0.35), 0.08, 1.0, METAL)
	elif kind == "shipTerminal":
		_add_box(root, "PassengerConcourse", Vector3(-0.45, 0.42, -0.25), Vector3(1.4, 0.84, 1.0), WHITE)
		_add_box(root, "GlassFront", Vector3(-0.45, 0.48, 0.28), Vector3(1.1, 0.55, 0.05), GLASS)
		_add_box(root, "BoardingPier", Vector3(0.8, 0.18, 0.7), Vector3(1.6, 0.36, 0.55), CONCRETE)
		_add_box(root, "Gangway", Vector3(0.9, 0.45, 0.98), Vector3(0.85, 0.08, 0.12), YELLOW)
	elif kind == "airBase":
		_add_box(root, "HangarA", Vector3(-0.7, 0.4, 0), Vector3(1.2, 0.8, 1.1), ROOF)
		_add_box(root, "HangarDoor", Vector3(-0.7, 0.36, 0.58), Vector3(0.85, 0.68, 0.04), GLASS)
		_add_box(root, "CommandTower", Vector3(0.65, 0.9, -0.25), Vector3(0.32, 1.8, 0.32), CONCRETE)
		_add_box(root, "RadarCab", Vector3(0.65, 1.85, -0.25), Vector3(0.62, 0.22, 0.62), GLASS)
		_add_box(root, "MilitaryApron", Vector3(0.1, 0.04, 1.15), Vector3(2.8, 0.08, 0.75), Color("#343d42"))
	elif kind == "backupPower":
		_add_box(root, "GeneratorRoom", Vector3(-0.4, 0.34, 0), Vector3(0.9, 0.68, 0.9), ROOF)
		_add_box(root, "FuelTank", Vector3(0.65, 0.35, -0.25), Vector3(0.75, 0.7, 0.6), METAL)
		_add_cylinder(root, "Exhaust", Vector3(-0.65, 0.9, -0.25), 0.1, 0.9, RED)
		_add_box(root, "Transformer", Vector3(0.7, 0.28, 0.65), Vector3(0.42, 0.56, 0.42), YELLOW)
	elif kind == "solar":
		_add_box(root, "InverterBuilding", Vector3(-0.9, 0.28, -0.35), Vector3(0.55, 0.56, 0.65), WHITE)
		for row in range(2):
			_add_box(root, "SolarArray_%d" % row, Vector3(0.25, 0.2, -0.35 + row * 0.8), Vector3(1.25, 0.08, 0.55), Color("#245c82"), Vector3(deg_to_rad(-18), 0, 0))
	elif kind == "water":
		_add_cylinder(root, "WaterTowerLegCore", Vector3(0, 0.95, 0), 0.12, 1.9, METAL)
		_add_cylinder(root, "ElevatedTank", Vector3(0, 2.0, 0), 0.65, 0.65, GLASS)
		_add_box(root, "PumpHouse", Vector3(0.85, 0.25, 0), Vector3(0.55, 0.5, 0.6), CONCRETE)
	elif kind in ["home", "house"]:
		_add_box(root, "HouseBody", Vector3(0, 0.65, 0), Vector3(1.35, 1.3, 1.15), Color("#d6c5a4"))
		_add_box(root, "FrontGableRoof", Vector3(0, 1.48, 0), Vector3(1.58, 0.16, 1.38), ROOF, Vector3(0, 0, deg_to_rad(0)))
		_add_box(root, "Porch", Vector3(0, 0.25, 0.82), Vector3(0.72, 0.12, 0.48), CONCRETE)
		_add_box(root, "FrontDoor", Vector3(0, 0.42, 0.585), Vector3(0.22, 0.72, 0.035), ROOF)
		_add_box(root, "WindowLeft", Vector3(-0.42, 0.85, 0.585), Vector3(0.28, 0.32, 0.035), GLASS)
		_add_box(root, "WindowRight", Vector3(0.42, 0.85, 0.585), Vector3(0.28, 0.32, 0.035), GLASS)
		_add_box(root, "Chimney", Vector3(0.43, 1.78, -0.25), Vector3(0.2, 0.55, 0.2), RED)
	elif kind == "tower":
		_add_box(root, "RetailPodium", Vector3(0, 0.28, 0), Vector3(1.9, 0.56, 1.65), CONCRETE)
		_add_box(root, "TowerCore", Vector3(0, 1.65, 0), Vector3(1.12, 2.65 * scale_factor, 1.05), Color("#718b99"))
		for floor in range(1, 8):
			var y := 0.55 + float(floor) * 0.32
			_add_box(root, "GlassBand_%02d" % floor, Vector3(0, y, 0.535), Vector3(0.96, 0.12, 0.025), GLASS)
		_add_box(root, "RoofCrown", Vector3(0, 3.15 * scale_factor, 0), Vector3(1.28, 0.22, 1.2), ROOF)
		_add_box(root, "EntranceCanopy", Vector3(0, 0.68, 0.92), Vector3(0.82, 0.12, 0.35), YELLOW)
	elif kind == "hospital":
		_add_box(root, "MainWard", Vector3(0, 0.72, 0), Vector3(1.7, 1.44, 1.1), WHITE)
		_add_box(root, "EastWard", Vector3(1.05, 0.48, -0.05), Vector3(0.62, 0.96, 0.92), Color("#cbd9dd"))
		_add_box(root, "WestWard", Vector3(-1.05, 0.48, -0.05), Vector3(0.62, 0.96, 0.92), Color("#cbd9dd"))
		_add_box(root, "EmergencyCanopy", Vector3(0, 0.28, 0.78), Vector3(0.95, 0.12, 0.48), RED)
		_add_box(root, "MedicalCrossVertical", Vector3(0, 1.62, 0.57), Vector3(0.16, 0.48, 0.06), RED)
		_add_box(root, "MedicalCrossHorizontal", Vector3(0, 1.62, 0.57), Vector3(0.48, 0.16, 0.06), RED)
		_add_box(root, "AmbulanceGarage", Vector3(1.08, 0.22, 0.52), Vector3(0.56, 0.44, 0.55), ROOF)
	elif kind == "steelmill":
		_add_box(root, "ProductionHallA", Vector3(-0.62, 0.48, 0), Vector3(1.05, 0.96, 1.35), Color("#87979a"))
		_add_box(root, "ProductionHallB", Vector3(0.58, 0.36, -0.08), Vector3(1.12, 0.72, 1.1), Color("#9babad"))
		_add_box(root, "LoadingBay", Vector3(0.55, 0.24, 0.72), Vector3(0.72, 0.48, 0.35), ROOF)
		_add_cylinder(root, "Smokestack", Vector3(-0.85, 1.45, -0.35), 0.14, 1.0, RED)
		_add_cylinder(root, "VentStack", Vector3(-0.35, 1.12, -0.48), 0.1, 0.48, METAL)
		_add_box(root, "PipeBridge", Vector3(0.15, 0.92, -0.62), Vector3(1.25, 0.1, 0.12), YELLOW)
		_add_box(root, "OfficeBlock", Vector3(0.95, 0.48, -0.72), Vector3(0.42, 0.96, 0.42), GLASS)
	elif kind == "warehouse":
		for bay in range(3):
			var x := -0.72 + float(bay) * 0.72
			_add_box(root, "StorageBay_%d" % bay, Vector3(x, 0.48, 0), Vector3(0.66, 0.96, 1.22), Color("#a3a69b"))
			_add_box(root, "RollupDoor_%d" % bay, Vector3(x, 0.34, 0.625), Vector3(0.46, 0.55, 0.035), ROOF)
		_add_box(root, "Canopy", Vector3(0, 1.02, 0), Vector3(2.35, 0.12, 1.42), RED)
		_add_box(root, "DispatchOffice", Vector3(1.22, 0.35, -0.42), Vector3(0.5, 0.7, 0.55), GLASS)
	elif kind == "farm":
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
	elif kind in ["backupPower", "reservoir", "sewage", "recycling"]:
		_add_box(root, "UtilityHall", Vector3(-0.55, 0.42, 0), Vector3(1.0, 0.84, 1.0), CONCRETE)
		_add_cylinder(root, "TankA", Vector3(0.55, 0.72, -0.35), 0.36, 1.4, GLASS)
		_add_cylinder(root, "TankB", Vector3(0.55, 0.58, 0.48), 0.28, 1.1, METAL)
		_add_box(root, "PipeRun", Vector3(-0.05, 0.82, 0.6), Vector3(1.3, 0.1, 0.1), YELLOW)
		_add_cylinder(root, "Vent", Vector3(-0.9, 1.08, -0.3), 0.12, 0.48, ROOF)
	elif kind == "ironmine":
		_add_box(root, "OreCrusherHouse", Vector3(-0.65, 0.42, 0), Vector3(1.05, 0.84, 1.0), CONCRETE)
		_add_box(root, "OreShaftTower", Vector3(0.55, 0.95, -0.3), Vector3(0.16, 1.9, 0.16), METAL)
		_add_box(root, "HeadframeBeam", Vector3(0.55, 1.92, -0.3), Vector3(0.9, 0.14, 0.16), YELLOW)
		_add_cylinder(root, "OreHoistWheel", Vector3(0.55, 1.95, -0.3), 0.32, 0.12, RED)
		_add_box(root, "IronOreConveyor", Vector3(0.1, 0.4, 0.68), Vector3(1.8, 0.12, 0.24), ROOF)
	elif kind == "coalmine":
		_add_box(root, "CoalWashery", Vector3(-0.55, 0.38, 0), Vector3(1.2, 0.76, 1.15), Color("#4d5558"))
		_add_box(root, "CoalTippleTower", Vector3(0.75, 0.85, -0.35), Vector3(0.55, 1.7, 0.55), ROOF)
		_add_box(root, "TippleChute", Vector3(0.75, 0.28, 0.45), Vector3(0.7, 0.12, 0.8), METAL, Vector3(deg_to_rad(-24), 0, 0))
		_add_cylinder(root, "CoalSilo", Vector3(-0.95, 0.85, -0.62), 0.32, 1.7, Color("#34383a"))
		_add_box(root, "CoalBunker", Vector3(0.1, 0.2, 0.82), Vector3(0.85, 0.4, 0.42), Color("#292d2f"))
	elif kind == "coppermin":
		_add_box(root, "CopperConcentrator", Vector3(-0.6, 0.4, 0), Vector3(1.2, 0.8, 1.0), Color("#a56d4c"))
		_add_cylinder(root, "FlotationCellA", Vector3(0.55, 0.35, -0.45), 0.34, 0.7, GLASS)
		_add_cylinder(root, "FlotationCellB", Vector3(1.15, 0.35, -0.45), 0.34, 0.7, GLASS)
		_add_box(root, "CopperPipeBridge", Vector3(0.75, 0.92, 0.1), Vector3(1.3, 0.12, 0.12), RED)
		_add_box(root, "ConcentrateShed", Vector3(0.2, 0.28, 0.75), Vector3(0.8, 0.56, 0.4), YELLOW)
	elif kind == "goldmine":
		_add_box(root, "GoldMill", Vector3(-0.6, 0.4, 0), Vector3(1.1, 0.8, 1.0), YELLOW)
		_add_cylinder(root, "BallMillDrum", Vector3(0.55, 0.48, 0.1), 0.42, 1.25, METAL)
		_add_box(root, "LeachTankA", Vector3(0.95, 0.78, -0.62), Vector3(0.42, 1.1, 0.42), Color("#b18b36"))
		_add_box(root, "LeachTankB", Vector3(1.35, 0.78, -0.62), Vector3(0.42, 1.1, 0.42), Color("#b18b36"))
		_add_box(root, "GoldOreFeed", Vector3(0.1, 0.18, 0.75), Vector3(1.6, 0.12, 0.2), ROOF)
	elif kind == "quarry":
		_add_box(root, "StoneCrusher", Vector3(-0.55, 0.42, 0), Vector3(1.0, 0.84, 0.9), CONCRETE)
		_add_box(root, "AggregateScreener", Vector3(0.7, 0.62, -0.35), Vector3(1.1, 0.18, 0.9), YELLOW, Vector3(deg_to_rad(-12), 0, 0))
		_add_cylinder(root, "RockStockpileA", Vector3(-0.75, 0.18, 0.85), 0.42, 0.36, Color("#887b68"))
		_add_cylinder(root, "RockStockpileB", Vector3(0.15, 0.18, 0.85), 0.32, 0.36, Color("#9a8a72"))
		_add_box(root, "QuarryConveyor", Vector3(0.95, 0.3, 0.6), Vector3(1.3, 0.12, 0.2), ROOF)
	elif kind == "oilfield":
		_add_box(root, "PumpControlCabin", Vector3(-0.75, 0.3, 0), Vector3(0.8, 0.6, 0.8), WHITE)
		_add_box(root, "DerrickMast", Vector3(0.55, 0.95, -0.2), Vector3(0.12, 1.9, 0.12), RED)
		_add_box(root, "DerrickCrossbeam", Vector3(0.55, 1.75, -0.2), Vector3(0.85, 0.12, 0.12), METAL)
		_add_box(root, "PumpJackBase", Vector3(0.65, 0.16, 0.75), Vector3(1.0, 0.24, 0.35), CONCRETE)
		_add_box(root, "PumpJackBeam", Vector3(0.65, 0.85, 0.75), Vector3(1.25, 0.12, 0.12), YELLOW, Vector3(0, 0, deg_to_rad(-18)))
	elif kind == "police":
		_add_box(root, "OperationsWing", Vector3(-0.35, 0.42, 0), Vector3(1.25, 0.84, 1.0), Color("#9eafb3"))
		_add_box(root, "GarageWing", Vector3(0.75, 0.34, 0), Vector3(0.8, 0.68, 1.05), ROOF)
		for bay in range(2):
			_add_box(root, "VehicleBay_%d" % bay, Vector3(0.48 + bay * 0.52, 0.28, 0.54), Vector3(0.36, 0.48, 0.04), GLASS)
		_add_box(root, "ServiceSign", Vector3(-0.35, 1.0, 0.52), Vector3(0.42, 0.12, 0.04), RED if kind == "fire" else GLASS)
	elif kind == "wind":
		_add_box(root, "TurbineFoundation", Vector3(0, 0.12, 0), Vector3(0.7, 0.24, 0.7), CONCRETE)
		_add_cylinder(root, "WindTower", Vector3(0, 1.1, 0), 0.12, 2.2, WHITE)
		_add_cylinder(root, "RotorHub", Vector3(0, 2.25, 0), 0.2, 0.28, YELLOW)
		_add_box(root, "RotorBladeNorth", Vector3(0, 2.85, 0), Vector3(0.12, 1.0, 0.08), WHITE)
		_add_box(root, "RotorBladeEast", Vector3(0.48, 2.0, 0), Vector3(1.0, 0.12, 0.08), WHITE)
		_add_box(root, "RotorBladeWest", Vector3(-0.48, 2.0, 0), Vector3(1.0, 0.12, 0.08), WHITE)
	elif kind == "station":
		_add_box(root, "RailConcourse", Vector3(0, 0.38, 0), Vector3(2.0, 0.76, 0.8), WHITE)
		_add_box(root, "PlatformCanopy", Vector3(0, 0.92, 0), Vector3(2.4, 0.12, 1.1), ROOF)
		_add_box(root, "PlatformEdge", Vector3(0, 0.12, 0.9), Vector3(2.8, 0.12, 0.16), YELLOW)
		_add_box(root, "StationClock", Vector3(0, 1.05, 0.42), Vector3(0.28, 0.28, 0.08), GLASS)
	elif kind == "bus":
		_add_box(root, "BusDepotHall", Vector3(-0.45, 0.38, 0), Vector3(1.25, 0.76, 1.0), ROOF)
		_add_box(root, "BusBayA", Vector3(0.65, 0.28, -0.45), Vector3(0.85, 0.56, 0.5), YELLOW)
		_add_box(root, "BusBayB", Vector3(0.65, 0.28, 0.45), Vector3(0.85, 0.56, 0.5), YELLOW)
		_add_box(root, "DispatchTower", Vector3(-1.1, 0.75, -0.35), Vector3(0.32, 1.5, 0.32), GLASS)
	elif kind == "coalplant":
		_add_box(root, "BoilerHouse", Vector3(-0.55, 0.45, 0), Vector3(1.1, 0.9, 1.15), CONCRETE)
		_add_cylinder(root, "SmokestackA", Vector3(0.45, 1.15, -0.45), 0.18, 2.3, ROOF)
		_add_cylinder(root, "SmokestackB", Vector3(0.95, 0.95, -0.45), 0.14, 1.9, METAL)
		_add_box(root, "CoalConveyor", Vector3(0.2, 0.35, 0.78), Vector3(1.7, 0.14, 0.22), YELLOW)
	elif kind == "defence":
		_add_cylinder(root, "ShieldControlBunker", Vector3(0, 0.35, 0), 0.72, 0.7, ROOF)
		_add_cylinder(root, "ShieldEmitter", Vector3(0, 1.0, 0), 0.22, 1.3, GLASS)
		_add_box(root, "RadarArmEast", Vector3(0.72, 1.25, 0), Vector3(0.9, 0.1, 0.12), YELLOW)
		_add_box(root, "RadarArmNorth", Vector3(0, 1.25, -0.72), Vector3(0.12, 0.1, 0.9), YELLOW)
	elif kind == "command":
		_add_box(root, "CommandOperations", Vector3(0, 0.48, 0), Vector3(1.35, 0.96, 1.15), ROOF)
		_add_box(root, "SignalTower", Vector3(-0.8, 1.15, -0.35), Vector3(0.12, 2.3, 0.12), METAL)
		_add_cylinder(root, "SatelliteDish", Vector3(-0.8, 2.25, -0.35), 0.42, 0.1, GLASS)
		_add_box(root, "AntennaArray", Vector3(0.75, 1.2, -0.3), Vector3(0.55, 0.12, 0.55), YELLOW)
	elif kind == "lab":
		_add_box(root, "ResearchCore", Vector3(0, 0.48, 0), Vector3(1.25, 0.96, 1.0), WHITE)
		_add_box(root, "CleanLabWing", Vector3(-0.9, 0.32, -0.2), Vector3(0.55, 0.64, 0.8), GLASS)
		_add_cylinder(root, "ExperimentVessel", Vector3(0.82, 0.65, -0.45), 0.26, 1.3, YELLOW)
		_add_box(root, "SolarInstrumentDeck", Vector3(0.75, 0.95, 0.45), Vector3(0.8, 0.08, 0.55), METAL)
	elif kind == "desertBazaar":
		_add_box(root, "BazaarMarketCourt", Vector3(0, 0.3, 0), Vector3(1.8, 0.6, 1.25), Color("#c6a36b"))
		_add_box(root, "BazaarCanopyA", Vector3(-0.55, 0.85, 0), Vector3(0.72, 0.12, 1.5), RED)
		_add_box(root, "BazaarCanopyB", Vector3(0.55, 0.85, 0), Vector3(0.72, 0.12, 1.5), YELLOW)
		_add_cylinder(root, "BazaarMinaret", Vector3(1.05, 0.95, -0.5), 0.14, 1.9, WHITE)
	elif kind == "oasisFarm":
		_add_box(root, "OasisIrrigationPlot", Vector3(0, 0.06, 0), Vector3(2.1, 0.12, 1.6), GREEN)
		_add_box(root, "Farmhouse", Vector3(-0.85, 0.32, -0.55), Vector3(0.65, 0.64, 0.6), WHITE)
		_add_cylinder(root, "WaterSilo", Vector3(0.85, 0.52, -0.5), 0.28, 1.04, GLASS)
		_add_box(root, "IrrigationChannel", Vector3(0, 0.14, 0.68), Vector3(2.0, 0.08, 0.12), YELLOW)
	elif kind == "duneSolar":
		_add_box(root, "SolarFieldBase", Vector3(0, 0.05, 0), Vector3(2.2, 0.1, 1.7), Color("#b89a66"))
		for panel in range(4):
			_add_box(root, "SolarPanel_%d" % panel, Vector3(-0.72 + float(panel % 2) * 1.42, 0.48, -0.38 + float(panel / 2) * 0.72), Vector3(0.62, 0.08, 0.52), Color("#24578d"), Vector3(deg_to_rad(-18), 0, 0))
		_add_cylinder(root, "InverterTower", Vector3(0, 0.48, 0.72), 0.18, 0.9, YELLOW)
	elif kind == "sandworks":
		_add_box(root, "SandstoneCuttingHall", Vector3(-0.55, 0.38, 0), Vector3(1.1, 0.76, 1.0), Color("#c7a477"))
		_add_cylinder(root, "AggregateSilo", Vector3(0.72, 0.68, -0.4), 0.34, 1.36, WHITE)
		_add_box(root, "StoneSawFrame", Vector3(0.7, 0.75, 0.48), Vector3(0.8, 0.12, 0.12), METAL)
		_add_box(root, "LoadingRamp", Vector3(-0.1, 0.18, 0.82), Vector3(1.5, 0.18, 0.35), YELLOW)
	elif kind == "riverHydro":
		_add_box(root, "HydroDamWall", Vector3(0, 0.5, -0.2), Vector3(2.2, 1.0, 0.35), CONCRETE)
		_add_box(root, "WaterSpillway", Vector3(0, 0.16, 0.45), Vector3(1.8, 0.18, 0.85), GLASS)
		_add_cylinder(root, "TurbineHousing", Vector3(-0.72, 0.52, 0.72), 0.3, 1.0, METAL)
		_add_box(root, "GeneratorRoom", Vector3(0.78, 0.35, 0.65), Vector3(0.65, 0.7, 0.65), YELLOW)
	elif kind == "mountainFort":
		_add_box(root, "FortKeep", Vector3(0, 0.62, 0), Vector3(1.2, 1.24, 1.1), ROOF)
		_add_box(root, "BattlementNorth", Vector3(0, 1.35, -0.62), Vector3(1.5, 0.28, 0.18), STONE)
		_add_box(root, "BattlementWest", Vector3(-0.68, 1.35, 0), Vector3(0.18, 0.28, 1.3), STONE)
		_add_cylinder(root, "FortWatchTurret", Vector3(0.82, 0.72, -0.42), 0.25, 1.44, YELLOW)
	elif kind == "coastResearch":
		_add_box(root, "MarineResearchWing", Vector3(-0.45, 0.42, 0), Vector3(1.25, 0.84, 1.0), GLASS)
		_add_box(root, "WaveTank", Vector3(0.85, 0.32, 0.45), Vector3(0.8, 0.64, 0.8), Color("#368eb0"))
		_add_cylinder(root, "SensorMast", Vector3(0.72, 1.05, -0.45), 0.1, 2.1, YELLOW)
		_add_box(root, "DockingPlatform", Vector3(0, 0.12, 0.9), Vector3(1.8, 0.24, 0.45), CONCRETE)
	elif kind == "snowLab":
		_add_box(root, "ArcticLabPod", Vector3(0, 0.42, 0), Vector3(1.45, 0.84, 1.15), WHITE)
		_add_box(root, "InsulatedRoof", Vector3(0, 0.92, 0), Vector3(1.7, 0.16, 1.35), GLASS)
		_add_cylinder(root, "WeatherMast", Vector3(-0.85, 1.0, -0.4), 0.1, 2.0, METAL)
		_add_box(root, "SnowRadar", Vector3(0.8, 1.12, -0.35), Vector3(0.6, 0.12, 0.6), YELLOW)
	elif kind == "capitalForum":
		_add_box(root, "ForumTerrace", Vector3(0, 0.12, 0), Vector3(2.3, 0.24, 1.8), CONCRETE)
		_add_box(root, "ForumHall", Vector3(0, 0.68, -0.1), Vector3(1.5, 1.12, 1.25), WHITE)
		_add_cylinder(root, "ForumDome", Vector3(0, 1.42, -0.1), 0.52, 0.52, YELLOW)
		for column in range(4):
			_add_box(root, "ForumColumn_%d" % column, Vector3(-0.62 + float(column) * 0.42, 0.78, 0.62), Vector3(0.1, 0.95, 0.1), STONE)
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
