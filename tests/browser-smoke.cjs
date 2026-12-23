"use strict";
const http = require("node:http");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const { chromium } = require("playwright");

const root = path.resolve(__dirname, "..");
const mime = {
  ".html": "text/html; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".json": "application/json; charset=utf-8"
};

async function main() {
  const server = http.createServer((req, res) => {
    let pathname;
    try { pathname = decodeURIComponent(new URL(req.url, "http://127.0.0.1").pathname); }
    catch { res.writeHead(400).end(); return; }
    const file = path.resolve(root, "." + pathname);
    if (!file.startsWith(root + path.sep) && file !== root) {
      res.writeHead(403).end(); return;
    }
    fs.stat(file, (error, stat) => {
      if (error || !stat.isFile()) { res.writeHead(404).end("Not found"); return; }
      res.writeHead(200, { "content-type": mime[path.extname(file)] || "application/octet-stream" });
      fs.createReadStream(file).pipe(res);
    });
  });

  await new Promise(resolve => server.listen(0, "127.0.0.1", resolve));
  const address = server.address();
  const html = fs.readFileSync(path.join(root, "index.html"), "utf8");
  const inlineScripts = Array.from(html.matchAll(/<script\b(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/gi));
  for (let i = 0; i < inlineScripts.length; i++) {
    try { new vm.Script(inlineScripts[i][1], { filename: "index.html:inline-script-" + (i + 1) }); }
    catch (error) { throw new Error("Inline JavaScript syntax failure: " + (error.stack || error.message)); }
  }
  let browser;
  try {
    browser = await chromium.launch({
      headless: true,
      args: [
        "--use-gl=angle", "--use-angle=swiftshader", "--enable-webgl",
        "--ignore-gpu-blocklist", "--disable-dev-shm-usage"
      ]
    });
    const page = await browser.newPage({ viewport: { width: 1280, height: 800 } });
    const pageErrors = [];
    const pageConsoleErrors = [];
    const failedRequests = [];
    const scriptResponses = [];
    page.on("console", message => { if (message.type() === "error") pageConsoleErrors.push(message.text()); });
    page.on("pageerror", error => pageErrors.push(error.stack || error.message));
    page.on("requestfailed", request => failedRequests.push({ url: request.url(), error: request.failure()?.errorText }));
    page.on("response", response => {
      if (/\\.js(?:\\?|$)/.test(response.url())) scriptResponses.push({ url: response.url(), status: response.status() });
    });
    await page.goto("http://127.0.0.1:" + address.port + "/index.html", { waitUntil: "domcontentloaded" });
    try {
      await page.waitForFunction(() => !!window.IHRegional, null, { timeout: 10000 });
    } catch (error) {
      const diagnostics = await page.evaluate(() => ({
        readyState: document.readyState,
        scripts: Array.from(document.scripts).map(script => ({ src: script.src, type: script.type })),
        regionalType: typeof window.IHRegional,
        gameType: typeof game,
        cityCount: typeof game !== "undefined" && game?.cities ? game.cities.length : null,
        regionalInstalled: window.__IHRegionalInstalled === true
      }));
      throw new Error("Regional script failed to initialize: " + JSON.stringify({
        diagnostics, pageErrors, pageConsoleErrors, failedRequests, scriptResponses,
        waitError: error.message
      }));
    }
    const ready = await page.evaluate(() => {
      let cityCount = null;
      try { cityCount = typeof game !== "undefined" && game && Array.isArray(game.cities) ? game.cities.length : null; }
      catch (error) { return { cityCount, stateError: error.message, regionalType: typeof window.IHRegional }; }
      try { return { cityCount, ensured: window.IHRegional.ensure(), gameOnWindow: !!window.game, readyState: document.readyState }; }
      catch (error) { return { cityCount, ensureError: error.stack || error.message, gameOnWindow: !!window.game, readyState: document.readyState }; }
    });
    if (!ready.ensured) throw new Error("Regional bootstrap did not initialize: " + JSON.stringify({
      ready, pageErrors, pageConsoleErrors, failedRequests, scriptResponses
    }));

    const initial = await page.evaluate(() => {
      window.world();
      return {
        cities: window.IHRegional.metadata.length,
        rows: document.querySelectorAll(".ih-city-row").length,
        seededAI: game.cities.slice(1).every(city => city.buildings.length >= 10),
        canvas: document.querySelectorAll("canvas").length
      };
    });
    if (initial.cities !== 11 || initial.rows !== 11 || !initial.seededAI || initial.canvas < 1) {
      throw new Error("Initial browser world check failed: " + JSON.stringify(initial));
    }

    const trade = await page.evaluate(() => {
      const route = window.IHRegional.createRoute(0, 1, "road");
      if (!route.ok) throw new Error("Route creation failed: " + route.reason);
      const shipment = window.IHRegional.trade(0, 1, "food", 5);
      if (!shipment.ok || shipment.status !== "in_transit") throw new Error("Trade dispatch failed: " + (shipment.reason || "unexpected state"));
      for (let i = 0; i < 12; i++) window.IHRegional.advance();
      if (game.regional.shipments.length !== 0 || game.regional.totalTrade !== 5) {
        throw new Error("Cargo did not settle after transit");
      }
      save(true);
      return { routeCount: game.regional.routes.length, trade: game.regional.totalTrade };
    });

    await page.reload({ waitUntil: "domcontentloaded" });
    await page.waitForFunction(() => !!window.IHRegional && window.IHRegional.ensure(), null, { timeout: 30000 });
    const restored = await page.evaluate(() => ({
      routes: game.regional.routes.length,
      trade: game.regional.totalTrade,
      cities: window.IHRegional.metadata.length
    }));
    if (restored.routes !== trade.routeCount || restored.trade !== 5 || restored.cities !== 11) {
      throw new Error("Saved world did not restore correctly: " + JSON.stringify(restored));
    }
    if (pageErrors.length || pageConsoleErrors.length) throw new Error("Browser runtime errors: " + pageErrors.concat(pageConsoleErrors).join(" | "));
    process.stdout.write(JSON.stringify({ initial, trade, restored, pageErrors }) + "\n");
  } finally {
    if (browser) await browser.close();
    await new Promise(resolve => server.close(resolve));
  }
}

main().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
