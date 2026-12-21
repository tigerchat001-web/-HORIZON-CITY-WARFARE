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
	var world := {"version": 1, "tick": 0, "technology": 0, "campaign_level": 1, "player_level": 1, "xp": 0, "mayor_completed": [], "routes": [], "shipments": [], "history": [], "total_trade": 0, "world_stability": 78, "cash": 6500, "stock": {"food":800,"water":800,"iron":40,"coal":60,"steel":350,"cement":400,"fuel":250,"electronics":30,"machinery":20,"timber":50,"crops":100,"copper":0,"oil":0,"limestone":0,"gold":0,"goods":0}, "cities": []}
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
				{"type":"market","x":11,"z":12,"level":1,"active":true},
				{"type":"home","x":8,"z":14,"level":1,"active":true},
				{"type":"home","x":9,"z":14,"level":1,"active":true},
				{"type":"solar","x":11,"z":14,"level":1,"active":true},
				{"type":"water","x":12,"z":14,"level":1,"active":true},
				{"type":"farm","x":13,"z":14,"level":1,"active":true},
				{"type":"foodplant","x":14,"z":14,"level":1,"active":true},
				{"type":"ironmine","x":8,"z":17,"level":1,"active":true},
				{"type":"coalmine","x":9,"z":17,"level":1,"active":true},
				{"type":"steelmill","x":10,"z":17,"level":1,"active":true},
				{"type":"base","x":12,"z":17,"level":1,"active":true},
				{"type":"command","x":13,"z":17,"level":1,"active":true}
			]
		elif i > 0:
			var road_type := "road"
			match i:
				3, 6, 9:
					road_type = "road_coastal"
				4:
					road_type = "road_dirt"
				5:
					road_type = "road_mountain"
				7:
					road_type = "road_industrial"
				8:
					road_type = "road_snow"
				10:
					road_type = "road_avenue"
			for road_x in range(7,15):
				city.buildings.append({"type":road_type,"x":road_x,"z":16,"level":1,"active":true})
			for road_z in range(12,16):
				city.buildings.append({"type":road_type,"x":10,"z":road_z,"level":1,"active":true})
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
	if not validate_world(world) or not ["home","farm","solar","road","road_avenue","road_highway","road_dirt","road_bridge","road_mountain","road_snow","road_industrial","road_coastal","runway","market","hospital","port","airport","base"].has(kind):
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
		"road_avenue":{"cash":45,"steel":3,"cement":2},
		"road_highway":{"cash":90,"steel":8,"cement":5},
		"road_dirt":{"cash":8,"steel":0,"cement":0},
		"road_bridge":{"cash":180,"steel":18,"cement":12},
		"road_mountain":{"cash":55,"steel":4,"cement":4},
		"road_snow":{"cash":55,"steel":4,"cement":3},
		"road_industrial":{"cash":65,"steel":10,"cement":5},
		"road_coastal":{"cash":85,"steel":8,"cement":8},
		"runway":{"cash":260,"steel":25,"cement":30},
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

const SQUADS := {
	"infantry":{"cost":180,"food":8,"power":18},
	"armour":{"cost":420,"food":12,"power":42},
	"artillery":{"cost":360,"food":8,"power":34},
	"airwing":{"cost":650,"food":15,"power":58}
}

static func recruit_squad(world: Dictionary, kind: String, amount: int = 1) -> Dictionary:
	if not validate_world(world) or not SQUADS.has(kind) or amount<1 or amount>10:
		return {"ok":false,"reason":"Invalid squad recruitment request."}
	var city: Dictionary = world.cities[0]
	if not city.buildings.any(func(b): return b.type=="base" or b.type=="airBase" or b.type=="navalBase"):
		return {"ok":false,"reason":"Build an Army Base, Air Base or Naval Base first."}
	var squad: Dictionary = SQUADS[kind]
	var cost := int(squad.cost)*amount
	var food := int(squad.food)*amount
	if float(world.cash)<cost or float(world.stock.food)<food or float(world.stock.fuel)<amount*2:
		return {"ok":false,"reason":"Insufficient treasury, food or fuel."}
	world.cash=float(world.cash)-cost
	world.stock.food=float(world.stock.food)-food
	world.stock.fuel=float(world.stock.fuel)-amount*2
	if not city.has("army"): city.army={}
	city.army[kind]=int(city.army.get(kind,0))+amount
	city.region.military=float(city.region.military)+float(squad.power)*amount
	return {"ok":true,"kind":kind,"amount":amount,"power":squad.power*amount}

static func army_power(city: Dictionary, target_biome: String = "") -> float:
	var army: Dictionary = city.get("army",{})
	var power := 0.0
	for kind in SQUADS:
		power += float(army.get(kind,0))*float(SQUADS[kind].power)
	var biome_bonus := 1.0
	if target_biome=="Mountain" and city.biome=="Mountain": biome_bonus=1.12
	if target_biome=="Coast" and int(army.get("airwing",0))>0: biome_bonus=1.08
	var command_count := 0
	var base_count := 0
	for b in city.buildings:
		if b.type=="command": command_count+=1
		if b.type=="base": base_count+=1
	return (power+float(city.region.military)*0.18+command_count*12.0+base_count*8.0)*biome_bonus

static func capture_city(world: Dictionary, target_index: int) -> Dictionary:
	if not validate_world(world) or target_index<=0 or target_index>=11:
		return {"ok":false,"reason":"Invalid target city."}
	var player: Dictionary = world.cities[0]
	var target: Dictionary = world.cities[target_index]
	if target.owned:
		return {"ok":false,"reason":"This city is already under player control."}
	if float(world.cash)<300 or float(world.stock.food)<30 or float(world.stock.fuel)<20:
		return {"ok":false,"reason":"Capture requires $300, 30 food and 20 fuel."}
	var force := army_power(player,str(target.biome))
	var defence := float(target.strength)
	if force<=defence:
		return {"ok":false,"reason":"Army power %d is below enemy defence %d." % [roundi(force),roundi(defence)]}
	world.cash=float(world.cash)-300
	world.stock.food=float(world.stock.food)-30
	world.stock.fuel=float(world.stock.fuel)-20
	var loss := 0.18
	for kind in player.army.keys():
		player.army[kind]=maxi(0,roundi(float(player.army[kind])*(1.0-loss)))
	target.owned=true
	target.region.relation=100
	target.region.threat=0
	target.region.stability=maxf(35.0,float(target.region.stability)-8.0)
	target.population=maxf(50.0,float(target.population)*0.96)
	world.history.append({"day":world.tick,"event":"Captured %s" % target.name})
	return {"ok":true,"city":target.name,"remaining_power":roundi(army_power(player))}

static func research_technology(world: Dictionary) -> Dictionary:
	if not validate_world(world): return {"ok":false,"reason":"World state invalid."}
	var level := int(world.get("technology",0))
	var cost := 30+level*25
	if level>=20: return {"ok":false,"reason":"Technology is at maximum level."}
	if float(world.cash)<cost or float(world.stock.electronics)<1:
		return {"ok":false,"reason":"Research requires $%d and 1 electronics." % cost}
	world.cash=float(world.cash)-cost
	world.stock.electronics=float(world.stock.electronics)-1
	world.technology=level+1
	world.history.append({"day":world.tick,"event":"Technology upgraded to %d" % world.technology})
	return {"ok":true,"technology":world.technology,"cost":cost}

static func advance_ai_expansion(world: Dictionary) -> void:
	if not validate_world(world): return
	var spots := [Vector2i(6,14),Vector2i(7,14),Vector2i(12,14),Vector2i(13,14),Vector2i(14,15),Vector2i(7,17),Vector2i(12,17),Vector2i(13,17),Vector2i(14,17),Vector2i(8,18),Vector2i(10,18),Vector2i(12,18)]
	for i in range(1,world.cities.size()):
		var city: Dictionary = world.cities[i]
		if city.owned or int(world.tick)%3!=0: continue
		var policy: String = city.region.policy
		var choices: Array = ["farm","water","home","solar"]
		if policy=="industry": choices=["ironmine","coalmine","steelmill","wind"]
		elif policy=="trade": choices=["market","port","road","goods"]
		var occupied := {}
		for b in city.buildings: occupied["%d,%d" % [int(b.x),int(b.z)]]=true
		var chosen: Variant = null
		for spot in spots:
			if not occupied.has("%d,%d" % [spot.x,spot.y]):
				chosen=spot
				break
		if chosen==null: continue
		var kind: String = choices[(int(world.tick)+i+city.buildings.size())%choices.size()]
		var cost := 420 if kind=="steelmill" else (750 if kind=="port" else (250 if kind=="ironmine" else 180))
		if float(city.region.treasury)<cost: continue
		city.region.treasury=float(city.region.treasury)-cost
		city.buildings.append({"type":kind,"x":chosen.x,"z":chosen.y,"level":1,"active":true})
		world.history.append({"day":world.tick,"event":"%s expanded with %s" % [city.name,kind]})

static func simulate_ai_trade(world: Dictionary) -> void:
	if not validate_world(world): return
	var bands := {"food":[18,65],"water":[18,65],"fuel":[8,40],"iron":[8,30],"steel":[5,20],"timber":[8,30],"electronics":[2,12],"machinery":[2,10]}
	for i in range(1,world.cities.size()):
		var a: Dictionary = world.cities[i]
		for j in a.region.neighbors:
			if int(j)<=i: continue
			var b: Dictionary = world.cities[int(j)]
			var mode := "sea" if ["Coast","River","Island"].has(a.biome) and ["Coast","River","Island"].has(b.biome) else "road"
			var route: Dictionary = {}
			for candidate in world.routes:
				if (candidate.from==i and candidate.to==j) or (candidate.from==j and candidate.to==i):
					route=candidate
					mode=str(route.mode)
					break
			var goods: Array = bands.keys()
			for good in goods:
				var band: Array = bands[good]
				var stock := float(a.region.stock.get(good,0))
				var need := float(b.region.stock.get(good,0))
				var amount := mini(8,mini(floori(stock-float(band[1])),floori(float(band[0])-need)))
				if amount<=0: continue
				var capacity := int(route.get("capacity",12))
				var pending := 0
				if not route.is_empty():
					for shipment in world.shipments:
						if shipment.route_id==route.id: pending+=int(shipment.amount)
				if pending+amount>capacity: continue
				var value := ceili(float(amount)*float(PRICES[good])*clampf(1.05-float(b.region.relation)/300.0,0.7,1.25))
				if float(b.region.treasury)<value: continue
				a.region.stock[good]=stock-amount
				b.region.treasury=float(b.region.treasury)-value
				var eta := 8 if mode=="sea" else (5 if mode=="rail" else 3)
				world.shipments.append({"id":"AI%d-%d-%d" % [i,j,world.tick],"route_id":str(route.get("id","AI-%d-%d" % [i,j])),"from":i,"to":j,"good":good,"amount":amount,"value":value,"remaining":eta,"status":"in_transit","seller_owned":false})
				break

static func save_world(world: Dictionary, path: String = "user://iron_horizon_native.save") -> bool:
	if not validate_world(world): return false
	var file := FileAccess.open(path,FileAccess.WRITE)
	if file==null: return false
	file.store_string(JSON.stringify(world))
	file.close()
	return true

static func load_world(path: String = "user://iron_horizon_native.save") -> Dictionary:
	if not FileAccess.file_exists(path): return create_world()
	var file := FileAccess.open(path,FileAccess.READ)
	if file==null: return create_world()
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed)!=TYPE_DICTIONARY or not validate_world(parsed): return create_world()
	return parsed

static func mission_catalog() -> Array:
	return [
		{"title":"The First Marketplace","brief":"Build a market to establish a local trade hub.","target":1,"reward_cash":250,"reward_xp":50},
		{"title":"Homes for the People","brief":"Provide at least three homes.","target":3,"reward_cash":350,"reward_xp":60},
		{"title":"Healthy, Green Districts","brief":"Build a hospital and a park.","target":2,"reward_cash":500,"reward_xp":90},
		{"title":"Power the Frontier","brief":"Operate at least two solar or wind power buildings.","target":2,"reward_cash":650,"reward_xp":110},
		{"title":"A Professional Defence Force","brief":"Own an Army Base and recruit two military squads.","target":3,"reward_cash":800,"reward_xp":130},
		{"title":"Research and Readiness","brief":"Complete at least one technology upgrade.","target":1,"reward_cash":1000,"reward_xp":160},
		{"title":"Secure a New City","brief":"Capture a second city for the empire.","target":2,"reward_cash":1400,"reward_xp":200},
		{"title":"Build a Regional Empire","brief":"Capture four cities across different biomes.","target":4,"reward_cash":2200,"reward_xp":260}
	]

static func mission_progress(world: Dictionary) -> Dictionary:
	if not validate_world(world): return {"level":0,"title":"Invalid world","progress":0,"target":1,"complete":false}
	var level := int(world.get("campaign_level",1))
	var missions := mission_catalog()
	if level>missions.size(): return {"level":level,"title":"Campaign complete","progress":1,"target":1,"complete":true}
	var mission: Dictionary = missions[level-1]
	var player: Dictionary = world.cities[0]
	var owned: Array = world.cities.filter(func(city): return city.owned)
	var types: Array = []
	for city in owned:
		for b in city.buildings: types.append(str(b.type))
	var progress := 0
	match level:
		1: progress = int(types.has("market"))
		2: progress = mini(3,types.count("home")+types.count("tower"))
		3: progress = int(types.has("hospital"))+int(types.has("park"))
		4: progress = mini(2,types.count("solar")+types.count("wind")+types.count("duneSolar")+types.count("riverHydro"))
		5:
			var army: Dictionary = player.get("army",{})
			var troops := 0
			for amount in army.values(): troops+=int(amount)
			progress = int(types.has("base"))+mini(2,troops)
		6: progress = int(int(world.get("technology",0))>0)
		7: progress = owned.size()
		8: progress = owned.size()
	return {"level":level,"title":mission.title,"brief":mission.brief,"progress":mini(progress,int(mission.target)),"target":int(mission.target),"complete":progress>=int(mission.target),"reward_cash":int(mission.reward_cash),"reward_xp":int(mission.reward_xp)}

static func claim_mission(world: Dictionary) -> Dictionary:
	var status := mission_progress(world)
	if not status.complete: return {"ok":false,"reason":"Complete the Mayor Tigress objectives first."}
	var level := int(status.level)
	if level>mission_catalog().size(): return {"ok":false,"reason":"All Mayor Tigress missions are complete."}
	if world.mayor_completed.has(level): return {"ok":false,"reason":"This mission reward has already been claimed."}
	world.mayor_completed.append(level)
	world.cash=float(world.cash)+float(status.reward_cash)
	world.xp=int(world.xp)+int(status.reward_xp)
	world.player_level=mini(100,1+floori(float(world.xp)/100.0))
	world.campaign_level=level+1
	world.history.append({"day":world.tick,"event":"Mayor Tigress mission completed: %s" % status.title})
	return {"ok":true,"title":status.title,"reward_cash":status.reward_cash,"player_level":world.player_level}
