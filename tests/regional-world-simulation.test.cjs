"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");

function harness() {
  const cities = Array.from({ length: 11 }, (_, i) => ({
    name: "City " + i, biome: ["Coast","Forest","River","Coast","Desert","Mountain","Island","Industrial","Snow","Island","Capital"][i],
    owned: i === 0, level: i + 1, population: 500 + i * 100,
    strength: 80 + i * 10, shield: 10, buildings: [], army: {},
    income: 20, happiness: 70, stock: {}
  }));
  const game = {
    cities, cash: 10000, stock: { food: 100, water: 100, iron: 50 },
    day: 1, hour: 8, regional: null
  };
  const document = {
    readyState: "complete",
    head: { appendChild() {} },
    createElement() { return { textContent: "" }; },
    addEventListener() {}
  };
  const window = {
    game, document,
    tick() {}, world() {}, save() {},
    show() {}, resume() {}, notify() {},
    prompt() { return null; }, city: 0
  };
  const context = {
    window, document, game, city: 0, tick: window.tick, world: window.world,
    save() {}, show() {}, resume() {}, notify() {}, prompt() { return null; },
    console, Math, Number, String, Object, Array, JSON
  };
  vm.runInNewContext(fs.readFileSync("regional-world-simulation.js", "utf8"), context);
  return { api: window.IHRegional, game };
}

test("initializes persistent regional data for all eleven cities", () => {
  const { api, game } = harness();
  assert.equal(api.ensure(), true);
  assert.equal(game.cities.length, 11);
  assert.equal(game.cities.filter(c => c.region && c.region.neighbors.length).length, 11);
  assert.equal(game.regional.version, 1);
  assert.ok(game.cities.slice(1).every(city => city.buildings.length >= 10));
  const seededCounts = game.cities.slice(1).map(city => city.buildings.length);
  api.ensure();
  assert.deepEqual(game.cities.slice(1).map(city => city.buildings.length), seededCounts);
});

test("creates only valid direct-neighbour routes and charges the treasury", () => {
  const { api, game } = harness();
  const before = game.cash;
  const route = api.createRoute(0, 1, "road");
  assert.equal(route.ok, true);
  assert.equal(game.cash, before - 450);
  assert.equal(game.regional.routes.length, 1);
  assert.equal(game.regional.routes[0].capacity, 10);
  assert.equal(game.regional.routes[0].status, "active");
  assert.equal(api.createRoute(0, 1, "road").ok, false);
  assert.equal(api.createRoute(0, 10, "road").ok, false);
  assert.equal(api.createRoute(0, 2, "air").ok, false);
});

test("trade requires a route and delivers cargo only after its journey", () => {
  const { api, game } = harness();
  assert.equal(api.trade(0, 1, "food", 5).ok, false);
  assert.equal(api.createRoute(0, 1, "road").ok, true);
  const before = game.cities[1].region.stock.food;
  const result = api.trade(0, 1, "food", 5);
  assert.equal(result.ok, true);
  assert.equal(result.status, "in_transit");
  assert.equal(game.cities[1].region.stock.food, before);
  assert.equal(game.regional.shipments.length, 1);
  assert.equal(game.regional.totalTrade, 0);
  for (let i = 0; i < 12; i++) api.advance();
  assert.equal(game.regional.shipments.length, 0);
  assert.ok(game.cities[1].region.stock.food >= before + 5);
  assert.equal(game.regional.totalTrade, 5);
  assert.equal(game.regional.routes[0].shipments, 1);
});

test("AI cities run an independent economy without taking ownership", () => {
  const { api, game } = harness();
  const target = game.cities[1];
  const beforeTreasury = target.region.treasury;
  const wasOwned = target.owned;
  api.simulateAI();
  assert.notEqual(target.region.treasury, beforeTreasury);
  assert.equal(target.owned, wasOwned);
  assert.ok(target.region.stability >= 0 && target.region.stability <= 100);
});

test("route creation rejects non-owned origin and invalid trade goods", () => {
  const { api } = harness();
  assert.equal(api.createRoute(1, 2, "road").ok, false);
  assert.equal(api.createRoute(0, 1, "road").ok, true);
  assert.equal(api.trade(0, 1, "unknown", 2).ok, false);
  assert.equal(api.trade(0, 1, "food", 501).ok, false);
});

test("trade enforces route cargo capacity and buyer solvency", () => {
  const { api, game } = harness();
  assert.equal(api.createRoute(0, 1, "road").ok, true);
  assert.equal(api.trade(0, 1, "food", 11).ok, false);
  assert.equal(api.trade(0, 1, "food", 6).ok, true);
  assert.equal(api.trade(0, 1, "food", 5).ok, false);
  api.advance(12);
  game.cities[1].region.treasury = 0;
  assert.equal(api.trade(0, 1, "food", 5).ok, false);
});

test("legacy regional save migration preserves routes, cargo, and history", () => {
  const { api, game } = harness();
  game.regional = {
    version: 0, tick: 19,
    routes: [{id:"R-old",from:0,to:1,mode:"road"}],
    shipments: [{id:"S-old",routeId:"R-old",from:0,to:1,good:"food",amount:3,value:24,remaining:2,status:"in_transit"}],
    history: [{day:2,message:"legacy event"}],
    diplomacy: {treaties:[1]}, totalTrade: 12, worldStability: 71
  };
  game.cities[1].region = { treasury: 1234, stock: {food: 55}, ai: {policy:"industry"} };
  assert.equal(api.ensure(), true);
  assert.equal(game.regional.version, 1);
  assert.equal(game.regional.tick, 19);
  assert.equal(game.regional.routes.length, 1);
  assert.equal(game.regional.shipments.length, 1);
  assert.equal(game.regional.history[0].message, "legacy event");
  assert.equal(game.regional.totalTrade, 12);
  assert.equal(game.cities[1].region.treasury, 1234);
  assert.equal(game.cities[1].region.stock.food, 55);
  assert.equal(game.cities[1].region.stock.water > 0, true);
  assert.equal(game.cities[1].region.ai.policy, "industry");
});

test("sea routes require water-access biomes and route endpoints must be valid", () => {
  const { api, game } = harness();
  assert.equal(api.createRoute(0, 1, "sea").ok, false);
  assert.equal(api.createRoute(-1, 1, "road").ok, false);
  assert.equal(api.createRoute(0, 3, "sea").ok, true);
});

test("AI cities create trade routes and settle inter-city cargo", () => {
  const { api, game } = harness();
  const seller = game.cities[1];
  const buyer = game.cities[2];
  seller.region.stock.food = 200;
  buyer.region.stock.food = 0;
  const sellerBefore = seller.region.treasury;
  const buyerBefore = buyer.region.treasury;
  api.simulateAITrade();
  assert.equal(game.regional.routes.length, 1);
  assert.equal(game.regional.routes[0].owner, "ai");
  assert.equal(game.regional.shipments.length, 1);
  assert.equal(game.regional.shipments[0].payer, "ai");
  assert.ok(seller.region.stock.food < 200);
  assert.ok(buyer.region.treasury < buyerBefore);
  for (let i = 0; i < 12; i++) api.advance();
  assert.equal(game.regional.shipments.length, 0);
  assert.ok(buyer.region.stock.food > 0);
  assert.ok(seller.region.treasury > sellerBefore - 350);
});

test("regional AI economy tracks all game resources and specialty production", () => {
  const { api, game } = harness();
  api.ensure();
  const required = ["food","water","iron","coal","steel","fuel","timber","crops","electronics","machinery","copper","oil","limestone","cement","gold","goods"];
  for (const city of game.cities) {
    for (const resource of required) assert.ok(Object.hasOwn(city.region.stock, resource), city.name + " missing " + resource);
  }
  const portFuel = game.cities[3].region.stock.fuel;
  const quarryStone = game.cities[2].region.stock.limestone;
  api.simulateAI();
  assert.ok(game.cities[3].region.stock.fuel > portFuel);
  assert.ok(game.cities[2].region.stock.limestone > quarryStone);
});

test("AI city districts use catalogue building types and collision-free tiles", () => {
  const { api, game } = harness();
  api.ensure();
  const known = new Set(["hq","road","home","market","farm","water","foodplant","forest","solar","quarry","port","oilfield","refinery","goods","goldmine","ironmine","coalmine","steelmill","wind","base","machines","park","lab","airport","command","riverHydro","desertBazaar","oasisFarm","duneSolar","sandworks","mountainFort","resort","coastResearch","snowLab","shipyard","navalBase","capitalForum","university"]);
  for (const city of game.cities.slice(1)) {
    const tiles = city.buildings.map(b => b.x + "," + b.z);
    assert.equal(new Set(tiles).size, tiles.length, city.name + " has overlapping seeded buildings");
    for (const building of city.buildings) assert.ok(known.has(building.type), city.name + " has unknown building " + building.type);
  }
});

test("AI city expansion uses its own treasury and does not alter player ownership", () => {
  const { api, game } = harness();
  api.ensure();
  const before = game.cities.slice(1).map(city => city.buildings.length);
  for (let i = 0; i < 96; i++) api.advance();
  assert.ok(game.cities.slice(1).some((city, index) => city.buildings.length > before[index]));
  assert.equal(game.cities.filter(city => city.owned).length, 1);
});

test("player can buy AI cargo and credit the AI treasury only on arrival", () => {
  const { api, game } = harness();
  assert.equal(api.createRoute(0, 1, "road").ok, true);
  game.cities[1].region.stock.food = 100;
  const control = harness();
  control.api.ensure();
  for (let i = 0; i < 12; i++) control.api.advance();
  const sellerControlAfter = control.game.cities[1].region.treasury;
  const sellerBefore = game.cities[1].region.treasury;
  const stockBefore = game.stock.food;
  const cashBefore = game.cash;
  const result = api.trade(1, 0, "food", 5);
  assert.equal(result.ok, true);
  assert.equal(result.seller, "City 1");
  assert.equal(result.buyer, "City 0");
  assert.equal(game.stock.food, stockBefore);
  assert.equal(game.cash, cashBefore - result.total);
  assert.equal(game.cities[1].region.treasury, sellerBefore);
  for (let i = 0; i < 12; i++) api.advance();
  assert.equal(game.stock.food, stockBefore + 5);
  assert.ok(Math.abs(game.cities[1].region.treasury - sellerControlAfter - result.total) < 0.0001);
});
