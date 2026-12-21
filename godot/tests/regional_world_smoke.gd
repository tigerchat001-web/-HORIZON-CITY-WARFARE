extends SceneTree

const WORLD = preload("res://scripts/regional_world.gd")

func _initialize() -> void:
	var state: Dictionary = WORLD.create_world()
	assert(WORLD.validate_world(state), "World must initialize with eleven complete cities")
	assert(state.cities.size() == 11)
	assert(state.cities[0].owned)
	assert(not state.cities[1].owned)
	var initial_cash: float = state.cash
	var initial_steel: float = state.stock.steel
	var build_result: Dictionary = WORLD.build_player_building(state, "home", 5, 5)
	assert(build_result.ok, "Player must be able to construct a house in an empty tile")
	assert(state.cash == initial_cash - 120, "Building costs must be charged to the central treasury")
	assert(state.stock.steel == initial_steel - 2, "Building must consume central construction materials")
	var duplicate_build: Dictionary = WORLD.build_player_building(state, "farm", 5, 5)
	assert(not duplicate_build.ok, "Occupied city tiles must reject a second building")
	var route: Dictionary = WORLD.create_route(state, 0, 1, "road")
	assert(route.ok, "Player must be able to connect the adjacent first AI city")
	assert(state.cash < initial_cash, "Route construction must debit the central treasury")
	var shipment: Dictionary = WORLD.dispatch_trade(state, 1, 0, "food", 5)
	assert(shipment.ok, "AI city should be able to ship available food to player city")
	assert(state.shipments.size() == 1, "Dispatch must reserve cargo in an in-transit shipment")
	for _i in range(shipment.eta):
		WORLD.advance_shipments(state)
	assert(state.shipments.is_empty(), "Delivered cargo must leave the in-transit queue")
	assert(int(state.total_trade) == int(shipment.value), "Delivered value must be recorded")
	var before: float = state.cities[1].region.treasury
	WORLD.simulate_day(state)
	assert(state.tick == 1, "Native regional simulation tick must advance")
	assert(state.cities[1].region.treasury != before, "AI treasury must respond to income and upkeep")
	print("PASS: native 11-city state, player construction, central treasury, route cost, cargo reservation, delivery, trade ledger and AI economy")
	quit(0)
