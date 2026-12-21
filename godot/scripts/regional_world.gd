class_name RegionalWorld
extends RefCounted
## Native Godot port of the persistent 11-city regional simulation.
## The JavaScript runtime remains unchanged until parity gates pass.

const GOODS := ["food", "water", "iron", "coal", "steel", "fuel", "timber", "crops", "electronics", "machinery", "copper", "oil", "limestone", "cement", "gold", "goods"]
const PRICES := {"food": 8, "water": 2, "iron": 5, "coal": 5, "steel": 15, "fuel": 12, "timber": 5, "crops": 4, "electronics": 25, "machinery": 45, "copper": 8, "oil": 7, "limestone": 4, "cement": 10, "gold": 70, "goods": 20}
const META := [
	{"name":"New Horizon","biome":"Coast","x":18,"y":12,"neighbors":[1,2,3],"mode":"road","specialty":"Capital services"},
	{"name":"Greenvale","biome":"Forest","x":10,"y":20,"neighbors":[0,2,4,5],"mode":"road","specialty":"Agriculture"},
	{"name":"Riverstone","biome":"River","x":23,"y":24,"neighbors":[0,1,3,5],"mode":"road","specialty":"River trade"},
	{"name":"Port Azure","biome":"Coast","x":32,"y":14,"neighbors":[0,2,6,7,9],"mode":"sea","specialty":"Port logistics"},
	{"name":"Golden Dunes","biome":"Desert","x":4,"y":34,"neighbors":[1,5,8],"mode":"road","specialty":"Mining & solar"},
	{"name":"Highland","biome":"Mountain","x":16,"y":37,"neighbors":[1,2,4,6,8],"mode":"road","specialty":"Mountain industry"},
	{"name":"Emerald Island","biome":"Island","x":36,"y":35,"neighbors":[3,5,7,9],"mode":"sea","specialty":"Island tourism"},
	{"name":"Industrial Bay","biome":"Industrial","x":46,"y":24,"neighbors":[3,6,8,9,10],"mode":"rail","specialty":"Heavy industry"},
	{"name":"Frost City","biome":"Snow","x":27,"y":48,"neighbors":[4,5,7,10],"mode":"road","specialty":"Arctic research"},
	{"name":"Ocean Dominion","biome":"Island","x":48,"y":42,"neighbors":[3,6,7,10],"mode":"sea","specialty":"Ocean shipping"},
	{"name":"Imperial Capital","biome":"Capital","x":39,"y":7,"neighbors":[7,8,9],"mode":"rail","specialty":"Federal capital"}
]
const DISTRICTS := [
	["farm","water","foodplant","forest","solar"],
	["quarry","riverHydro","farm","market","port"],
	["port","oilfield","refinery","goods","solar"],
	["goldmine","desertBazaar","oasisFarm","duneSolar","sandworks"],
	["ironmine","coalmine","steelmill","mountainFort","wind"],
	["port","farm","resort","coastResearch","water"],
	["ironmine","coalmine","steelmill","machines","base"],
	["snowLab","wind","water","lab","base"],
	["port","shipyard","refinery","airport","navalBase"],
	["capitalForum","command","solar","market","university"]
]
const DISTRICT_COORDS := [Vector2i(7,15),Vector2i(12,15),Vector2i(8,17),Vector2i(9,17),Vector2i(11,17)]

static func create_world() -> Dictionary:
	var world := {"version": 1, "tick": 0, "routes": [], "shipments": [], "history": [], "total_trade": 0, "world_stability": 78, "cash": 6500, "stock": {"food":800,"water":800,"iron":40,"coal":60,"steel":350,"cement":400,"fuel":250,"electronics":30,"machinery":20,"timber":50,"crops":100,"copper":0,"oil":0,"limestone":0,"gold":0,"goods":0}, "cities": []}
	for i in range(META.size()):
		var meta: Dictionary = META[i]
		var stock := {"food":90+i*7,"water":120+i*5,"iron":30,"coal":24,"steel":12,"fuel":35,"timber":25,"crops":45,"electronics":8,"machinery":5,"copper":15,"oil":20,"limestone":20,"cement":10,"gold":5,"goods":10}
		var city := {"name":meta.name,"biome":meta.biome,"owned":i==0,"level":i+1,"population":40 if i==0 else 250+i*100,"strength":0 if i==0 else 80+i*65,"happiness":85.0,"buildings":[],"region":{"x":meta.x,"y":meta.y,"neighbors":meta.neighbors.duplicate(),"mode":meta.mode,"specialty":meta.specialty,"treasury":1200 if i==0 else 1800+i*230,"income":0.0,"expenses":0.0,"stability":76+(i*7)%19,"relation":100 if i==0 else 25+i*3,"stock":stock,"trade_volume":0,"policy":["balanced","industry","trade"][i%3],"military":45+i*8,"threat":0.0}}
		if i == 0:
			city.buildings = [
				{"type":"hq","x":10,"z":11,"level":1,"active":true},
				{"type":"road","x":8,"z":12,"level":1,"active":true},
				{"type":"road","x":9,"z":12,"level":1,"active":true},
				{"type":"road","x":10,"z":12,"level":1,"active":true},
				{"type":"home","x":8,"z":14,"level":1,"active":true},
				{"type":"home","x":9,"z":14,"level":1,"active":true},
				{"type":"solar","x":11,"z":14,"level":1,"active":true},
				{"type":"water","x":12,"z":14,"level":1,"active":true},
				{"type":"farm","x":13,"z":14,"level":1,"active":true},
				{"type":"foodplant","x":14,"z":14,"level":1,"active":true},
				{"type":"ironmine","x":8,"z":17,"level":1,"active":true},
				{"type":"coalmine","x":9,"z":17,"level":1,"active":true},
				{"type":"steelmill","x":10,"z":17,"level":1,"active":true}
			]
		elif i > 0:
			for road_x in range(7,15):
				city.buildings.append({"type":"road","x":road_x,"z":16,"level":1,"active":true})
			for road_z in range(12,16):
				city.buildings.append({"type":"road","x":10,"z":road_z,"level":1,"active":true})
			city.buildings.append({"type":"hq","x":10,"z":11,"level":1,"active":true})
			city.buildings.append({"type":"home","x":8,"z":15,"level":1,"active":true})
			city.buildings.append({"type":"market","x":9,"z":15,"level":1,"active":true})
			city.buildings.append({"type":"home","x":11,"z":15,"level":1,"active":true})
			for j in range(DISTRICTS[i-1].size()):
				var p: Vector2i = DISTRICT_COORDS[j]
				city.buildings.append({"type":DISTRICTS[i-1][j],"x":p.x,"z":p.y,"level":1,"active":true})
		world.cities.append(city)
	return world

static func validate_world(world: Dictionary) -> bool:
	if not world.has("cities") or world.cities.size() != 11:
		return false
	for i in range(world.cities.size()):
		var region: Dictionary = world.cities[i].get("region", {})
		if region.get("neighbors", []).is_empty() or not region.has("stock"):
			return false
	return true

static func simulate_day(world: Dictionary) -> void:
	if not validate_world(world):
		return
	for city in world.cities:
		var region: Dictionary = city.region
		var stock: Dictionary = region.stock
		var population := float(city.population)
		if city.owned:
			region.income = float(city.get("income", 0.0))
			region.expenses = city.buildings.size() * 0.025
			region.treasury = maxf(0.0, float(region.treasury) + region.income * 0.02 - region.expenses)
			continue
		var policy: String = region.policy
		var building_types: Array = []
		for building in city.buildings:
			building_types.append(building.type)
		var count := {}
		for kind in building_types:
			count[kind] = int(count.get(kind, 0)) + 1
		var food_made := maxf(0.4, population / 34.0 * (1.0 if policy == "balanced" else 0.9)) + int(count.get("farm",0))*2.5 + int(count.get("foodplant",0))*1.4
		var water_made := maxf(0.6, population / 28.0) + int(count.get("water",0))*3.0
		var industrial := (0.8 + float(city.level)*0.12) * (1.8 if policy == "industry" else 1.0)
		stock.food = clampf(float(stock.food)+food_made-population*0.022,0,9999)
		stock.water = clampf(float(stock.water)+water_made-population*0.028,0,9999)
		stock.fuel = clampf(float(stock.fuel)+0.5+int(count.get("refinery",0))*4.0+int(count.get("oilfield",0))*1.5+industrial*0.15-population*0.0005,0,9999)
		stock.iron = clampf(float(stock.iron)+int(count.get("ironmine",0))*1.5+int(count.get("coppermin",0))*1.5+industrial*0.12,0,9999)
		stock.coal = clampf(float(stock.coal)+int(count.get("coalmine",0))*1.5,0,9999)
		stock.steel = clampf(float(stock.steel)+int(count.get("steelmill",0))*0.8,0,9999)
		stock.timber = clampf(float(stock.timber)+int(count.get("forest",0))*1.2,0,9999)
		stock.electronics = clampf(float(stock.electronics)+int(count.get("electronics",0))*0.4,0,9999)
		stock.machinery = clampf(float(stock.machinery)+int(count.get("machines",0))*0.3,0,9999)
		stock.copper = clampf(float(stock.copper)+int(count.get("coppermin",0))*1.2,0,9999)
		stock.oil = clampf(float(stock.oil)+int(count.get("oilfield",0))*1.2,0,9999)
		stock.limestone = clampf(float(stock.limestone)+int(count.get("quarry",0))*1.5,0,9999)
		stock.cement = clampf(float(stock.cement)+int(count.get("cement",0))*1.2,0,9999)
		stock.gold = clampf(float(stock.gold)+int(count.get("goldmine",0))*0.3,0,9999)
		stock.goods = clampf(float(stock.goods)+int(count.get("goods",0))*1.2,0,9999)
		stock.crops = clampf(float(stock.crops)+food_made*0.45,0,9999)
		var trade_bonus := 1.35 if policy == "trade" else 1.0
		region.income = population*(0.035+float(city.level)*0.0015) + (trade_bonus*(8.0+float(city.level)*1.4) if stock.food>20 and stock.water>20 else 2.0)
		region.expenses = population*0.012 + 8.0 + float(city.level)*1.8 + float(region.military)*0.035
		region.treasury = clampf(float(region.treasury)+float(region.income)-float(region.expenses),0,10000000)
		var shortage := int(stock.food<8)+int(stock.water<8)+int(stock.fuel<4)
		region.stability = clampf(float(region.stability)+( -1.1*shortage if shortage>0 else 0.12)-(0.3 if float(region.threat)>60 else 0.0),0,100)
		city.happiness = clampf(float(city.happiness)+(-0.18*shortage if shortage>0 else 0.06),5,100)
		city.population = maxf(50.0,population+(-0.025 if shortage>0 else maxf(0.01,population*float(region.stability)/10000.0)))
		region.military = clampf(float(region.military)+(0.025 if float(region.treasury)>5000 else -0.01),10,300)
		region.threat = clampf(float(region.threat)+(0.08 if float(region.stability)<35 else -0.04),0,100)
		city.strength = maxf(15.0,float(region.military)+float(city.get("shield",10))*0.6)
	var stability_total := 0.0
	for city in world.cities:
		stability_total += float(city.region.stability)
	world.world_stability = roundi(stability_total/11.0)
	world.tick = int(world.tick)+1

static func create_route(world: Dictionary, from_index: int, to_index: int, mode: String = "") -> Dictionary:
	if not validate_world(world) or from_index<0 or from_index>=11 or to_index<0 or to_index>=11 or from_index==to_index:
		return {"ok":false,"reason":"Invalid city selection."}
	var origin: Dictionary = world.cities[from_index]
	var target: Dictionary = world.cities[to_index]
	if not origin.region.neighbors.has(to_index):
		return {"ok":false,"reason":"Cities are not directly connected."}
	if not origin.owned:
		return {"ok":false,"reason":"You must own the origin city."}
	for route in world.routes:
		if (route.from==from_index and route.to==to_index) or (route.from==to_index and route.to==from_index):
			return {"ok":false,"reason":"Route already exists."}
	var selected := mode if mode!="" else str(origin.region.mode)
	if not ["road","rail","sea"].has(selected):
		return {"ok":false,"reason":"Unsupported route mode."}
	if not target.owned and float(target.region.relation)<5:
		return {"ok":false,"reason":"Improve diplomatic relations first."}
	if selected=="sea" and (not ["Coast","River","Island"].has(origin.biome) or not ["Coast","River","Island"].has(target.biome)):
		return {"ok":false,"reason":"Sea routes require waterfront cities."}
	var cost := 900 if selected=="sea" else (700 if selected=="rail" else 450)
	if float(world.cash)<cost:
		return {"ok":false,"reason":"Insufficient treasury."}
	world.cash = float(world.cash)-cost
	var route := {"id":"R%d" % (world.routes.size()+1),"from":from_index,"to":to_index,"mode":selected,"status":"active","capacity":24 if selected=="sea" else (18 if selected=="rail" else 10),"revenue":0.0}
	world.routes.append(route)
	return {"ok":true,"route":route,"cost":cost}

static func dispatch_trade(world: Dictionary, from_index: int, to_index: int, good: String, amount: int) -> Dictionary:
	if not validate_world(world) or from_index<0 or from_index>=11 or to_index<0 or to_index>=11 or from_index==to_index or not PRICES.has(good) or amount<1 or amount>500:
		return {"ok":false,"reason":"Invalid shipment details."}
	var route: Dictionary = {}
	for candidate in world.routes:
		if (candidate.from==from_index and candidate.to==to_index) or (candidate.from==to_index and candidate.to==from_index):
			route=candidate
			break
	if route.is_empty() or route.status!="active":
		return {"ok":false,"reason":"No active transport route."}
	var seller: Dictionary = world.cities[from_index]
	var buyer: Dictionary = world.cities[to_index]
	if seller.owned==buyer.owned:
		return {"ok":false,"reason":"Trade requires one player city and one AI city."}
	var pending := 0
	for shipment in world.shipments:
		if shipment.route_id==route.id:
			pending += int(shipment.amount)
	if amount+pending>int(route.capacity):
		return {"ok":false,"reason":"Route capacity exceeded."}
	var available := float(world.stock.get(good,0))+float(seller.region.stock.get(good,0)) if seller.owned else float(seller.region.stock.get(good,0))
	if available<amount:
		return {"ok":false,"reason":"Insufficient seller inventory."}
	var value := ceili(float(amount)*float(PRICES[good])*clampf(1.15-float(buyer.region.relation)/250.0,0.65,1.3))
	if (float(world.cash)<value if buyer.owned else float(buyer.region.treasury)<value):
		return {"ok":false,"reason":"Buyer treasury cannot cover shipment."}
	if seller.owned:
		var player_stock := float(world.stock.get(good,0))
		var from_player := minf(player_stock,float(amount))
		world.stock[good]=player_stock-from_player
		seller.region.stock[good]=float(seller.region.stock.get(good,0))-(float(amount)-from_player)
	else:
		seller.region.stock[good]=float(seller.region.stock.get(good,0))-amount
	if buyer.owned:
		world.cash=float(world.cash)-value
	else:
		buyer.region.treasury=float(buyer.region.treasury)-value
	var eta := 8 if route.mode=="sea" else (5 if route.mode=="rail" else 3)
	world.shipments.append({"id":"S%d-%d" % [world.shipments.size()+1,world.tick],"route_id":route.id,"from":from_index,"to":to_index,"good":good,"amount":amount,"value":value,"remaining":eta,"status":"in_transit","seller_owned":seller.owned})
	return {"ok":true,"value":value,"eta":eta,"good":good,"amount":amount}

static func advance_shipments(world: Dictionary) -> void:
	var arrived: Array = []
	for shipment in world.shipments:
		shipment.remaining = int(shipment.remaining)-1
		if int(shipment.remaining)<=0:
			var destination: Dictionary = world.cities[int(shipment.to)]
			destination.region.stock[shipment.good]=float(destination.region.stock.get(shipment.good,0))+float(shipment.amount)
			shipment.status="delivered"
			arrived.append(shipment)
	for shipment in arrived:
		world.shipments.erase(shipment)
		world.total_trade=int(world.total_trade)+int(shipment.value)

static func build_player_building(world: Dictionary, kind: String, x: int, z: int) -> Dictionary:
	if not validate_world(world) or not ["home","farm","solar","road","market","hospital","port","airport","base"].has(kind):
		return {"ok":false,"reason":"Unsupported building type."}
	if x<0 or x>=26 or z<0 or z>=26:
		return {"ok":false,"reason":"Building coordinates are outside the city grid."}
	var player: Dictionary = world.cities[0]
	for existing in player.buildings:
		if int(existing.x)==x and int(existing.z)==z:
			return {"ok":false,"reason":"That tile is already occupied."}
	var costs := {
		"home":{"cash":120,"steel":2,"cement":3},
		"farm":{"cash":170,"steel":1,"cement":2},
		"solar":{"cash":350,"steel":10,"cement":5},
		"road":{"cash":15,"steel":0,"cement":0},
		"market":{"cash":280,"steel":8,"cement":12},
		"hospital":{"cash":380,"steel":15,"cement":15},
		"port":{"cash":750,"steel":35,"cement":40},
		"airport":{"cash":1200,"steel":65,"cement":75},
		"base":{"cash":550,"steel":25,"cement":20}
	}
	var cost: Dictionary = costs[kind]
	if float(world.cash)<float(cost.cash) or float(world.stock.steel)<float(cost.steel) or float(world.stock.cement)<float(cost.cement):
		return {"ok":false,"reason":"Central treasury or construction materials are insufficient."}
	world.cash=float(world.cash)-float(cost.cash)
	world.stock.steel=float(world.stock.steel)-float(cost.steel)
	world.stock.cement=float(world.stock.cement)-float(cost.cement)
	player.buildings.append({"type":kind,"x":x,"z":z,"level":1,"active":true})
	return {"ok":true,"kind":kind,"x":x,"z":z,"cash_remaining":world.cash}
