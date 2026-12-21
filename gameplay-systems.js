"use strict";

// =============================================================
// IRON HORIZON: REGIONAL BUILDINGS, MAYOR MISSIONS & COMMAND
// Loaded after the base game and City Expansion V3.
// =============================================================

const IHRegionalDefinitions = {
  desertBazaar:["Desert Bazaar","🏜️",420,10,12,3,{},{}],
  oasisFarm:["Oasis Farm","🌴",380,9,8,3,{water:1},{crops:5}],
  duneSolar:["Dune Solar Array","🔆",520,16,12,0,{},{}],
  sandworks:["Sandstone Works","🪨",390,10,12,4,{}, {limestone:4}],
  riverHydro:["River Hydro Plant","🌊",680,22,18,0,{},{}],
  mountainFort:["Mountain Fort","🏔️",850,32,28,8,{},{}],
  coastResearch:["Coastal Research Lab","🪸",720,24,22,7,{copper:1},{electronics:.5}],
  snowLab:["Arctic Research Station","❄️",980,35,30,8,{},{}],
  capitalForum:["Imperial Forum","🏛️",1450,58,65,12,{},{}]
};

Object.assign(B,IHRegionalDefinitions);
categories.Regional=Object.keys(IHRegionalDefinitions);

const IHBuildingRules = {
  road:{minLevel:1},
  rail:{minLevel:1},
  home:{minLevel:1},
  market:{minLevel:1},
  tower:{minLevel:2},
  hospital:{minLevel:2},
  stadium:{minLevel:4},
  goldmine:{minLevel:4},
  airport:{minLevel:5},
  university:{minLevel:5},
  shipyard:{minLevel:6,campaignLevel:4,biomes:["Coast","Island"],shore:true},
  navalBase:{minLevel:6,campaignLevel:4,biomes:["Coast","Island"],shore:true},
  airBase:{minLevel:6,campaignLevel:4},
  parliament:{minLevel:8,campaignLevel:6},
  capitalForum:{minLevel:8,campaignLevel:6,biomes:["Capital"]},
  port:{minLevel:3,campaignLevel:2,biomes:["Coast","River","Island"],shore:true},
  shipTerminal:{minLevel:4,campaignLevel:3,biomes:["Coast","Island"],shore:true},
  resort:{minLevel:4,campaignLevel:3,biomes:["Coast","Island"],shore:true},
  desertBazaar:{minLevel:2,campaignLevel:2,biomes:["Desert"]},
  oasisFarm:{minLevel:3,campaignLevel:2,biomes:["Desert"]},
  duneSolar:{minLevel:3,campaignLevel:2,biomes:["Desert"]},
  sandworks:{minLevel:2,campaignLevel:2,biomes:["Desert"]},
  riverHydro:{minLevel:3,campaignLevel:2,biomes:["River"],shore:true},
  mountainFort:{minLevel:4,campaignLevel:3,biomes:["Mountain"]},
  coastResearch:{minLevel:4,campaignLevel:3,biomes:["Coast","Island"],shore:true},
  snowLab:{minLevel:6,campaignLevel:4,biomes:["Snow"]}
};

function IHensureProgressState() {
  if(!game)return;
  if(!Number.isInteger(game.campaignLevel)||game.campaignLevel<1) {
    game.campaignLevel=1;
  }
  if(!Array.isArray(game.mayorCompleted))game.mayorCompleted=[];
}

const IHCreateGame= createGame;
createGame=function() {
  IHCreateGame();
  game.campaignLevel=1;
  game.mayorCompleted=[];
};

function IHBuildingAvailability(type) {
  const rule=IHBuildingRules[type]||{};
  const playerLevel=Number(game?.level)||1;
  const campaignLevel=Number(game?.campaignLevel)||1;
  const biome=current()?.biome||"";

  if(playerLevel<(rule.minLevel||1)) {
    return {
      allowed:false,
      reason:`Unlocks at player level ${rule.minLevel}`
    };
  }

  if(campaignLevel<(rule.campaignLevel||1)) {
    return {
      allowed:false,
      reason:`Complete Mayor Tigress mission level ${rule.campaignLevel-1}`
    };
  }

  if(rule.biomes&&!rule.biomes.includes(biome)) {
    return {
      allowed:false,
      reason:`Available only in ${rule.biomes.join(" / ")} regions`
    };
  }

  // Shoreline adjacency is validated against the selected map tile by build().
  return {allowed:true,reason:"Available"};
}

const IHOriginalChooseBuilding=chooseBuilding;
chooseBuilding=function(type,tier) {
  const availability=IHBuildingAvailability(type);
  if(!availability.allowed) {
    notify("🔒 "+availability.reason);
    return;
  }
  IHOriginalChooseBuilding(type,tier);
};

const IHOriginalBuild=build;
build=function(type,x,z) {
  const availability=IHBuildingAvailability(type);
  if(!availability.allowed) {
    notify("🔒 "+availability.reason);
    return;
  }

  if(IHBuildingRules[type]?.shore&&!coastalLocation(x,z)) {
    notify("This regional building must be placed beside water.");
    return;
  }

  IHOriginalBuild(type,x,z);
};

// Regional energy sources use the existing simulation's solar/wind mechanics.
const IHOriginalEconomicTick=economicTick;
economicTick=function(c) {
  const restore=[];
  for(const b of c.buildings) {
    if(b.type==="duneSolar") {
      restore.push([b,b.type]);
      b.type="solar";
    } else if(b.type==="riverHydro") {
      restore.push([b,b.type]);
      b.type="wind";
    }
  }

  try {
    IHOriginalEconomicTick(c);
  } finally {
    for(const [building,type] of restore)building.type=type;
  }

  let extraIncome=0;
  let extraScience=0;
  for(const b of c.buildings) {
    if(!b.active)continue;
    const l=b.level||1;
    if(b.type==="desertBazaar")extraIncome+=6*l;
    if(b.type==="capitalForum")extraIncome+=15*l;
    if(b.type==="coastResearch"||b.type==="snowLab")extraScience+=.35*l;
  }
  if(extraIncome) {
    c.income+=extraIncome;
    game.cash+=extraIncome;
  }
  if(extraScience)game.science+=extraScience;
};

const IHOriginalShieldChance=shieldChance;
shieldChance=function(c) {
  const mountainBonus=c.biome==="Mountain"?
    count(c,"mountainFort")*.04:0;
  return clamp(IHOriginalShieldChance(c)+mountainBonus,.08,.9);
};

// Extend models with recognizable regional details while keeping the base model.
const IHOriginalBuildingModel=buildingModel;
buildingModel=function(b) {
  const g=IHOriginalBuildingModel(b);
  if(b.type==="duneSolar") {
    for(let i=0;i<3;i++) {
      const panel=box(g,0x23518a,-.28+i*.28,.31,-.18,.21,.06,.57);
      panel.rotation.x=-.25;
    }
    cyl(g,0xd5ad51,0,.18,0,.035,.28);
  } else if(b.type==="riverHydro") {
    box(g,0x3c95b5,0,.35,0,.73,.42,.73);
    for(const x of [-.27,0,.27]) {
      const wheel=cyl(g,0xdce9e9,x,.65,.03,.11,.15);
      wheel.rotation.x=Math.PI/2;
    }
  } else if(b.type==="mountainFort") {
    box(g,0x596b70,0,.62,0,.74,.82,.74);
    for(const x of [-.28,0,.28]) {
      box(g,0x849397,x,1.12,0,.13,.25,.82);
    }
  } else if(b.type==="coastResearch") {
    cyl(g,0x438da8,0,.48,0,.35,.75);
    shape(g,sphere,0x8be0e8,0,1,0,.32,.32,.32);
  } else if(b.type==="snowLab") {
    box(g,0xdce7ec,0,.53,0,.76,.82,.76);
    shape(g,cone,0x9fd7e3,0,1.12,0,.45,.42,.45);
  } else if(b.type==="desertBazaar") {
    box(g,0xd4a452,0,.43,0,.8,.58,.72);
    for(const x of [-.25,.25])cyl(g,0x8e5633,x,.85,0,.07,.42);
  }
  return g;
};

const IHMayorMissions=[
  {
    title:"The First Marketplace",
    brief:"Build a Market to create a reliable local trade hub.",
    target:1,
    progress:()=>IHbuildingTotal(["market"]),
    rewardCash:250,
    rewardXP:50
  },
  {
    title:"Homes for the People",
    brief:"Provide at least three homes and grow the empire's population to 55.",
    target:2,
    progress:()=>Number(IHbuildingTotal(["home","tower"])>=3)+
      Number(IHtotalPopulation()>=55),
    rewardCash:350,
    rewardXP:60
  },
  {
    title:"Healthy, Green Districts",
    brief:"Build a Hospital and a Park in an owned city.",
    target:2,
    progress:()=>Number(IHbuildingTotal(["hospital"])>=1)+
      Number(IHbuildingTotal(["park"])>=1),
    rewardCash:500,
    rewardXP:90
  },
  {
    title:"Power the Frontier",
    brief:"Operate at least two Solar or Wind power buildings.",
    target:2,
    progress:()=>IHbuildingTotal(["solar","wind","duneSolar","riverHydro"]),
    rewardCash:650,
    rewardXP:110
  },
  {
    title:"A Professional Defence Force",
    brief:"Own an Army Base and recruit at least two military squads.",
    target:3,
    progress:()=>Number(IHbuildingTotal(["base"])>=1)+
      Math.min(2,IHarmyTotal()),
    rewardCash:800,
    rewardXP:130
  },
  {
    title:"Research and Readiness",
    brief:"Complete at least one technology upgrade.",
    target:1,
    progress:()=>Number(game.technology>=1),
    rewardCash:1000,
    rewardXP:160
  },
  {
    title:"Secure a New City",
    brief:"Capture a second city for the empire.",
    target:2,
    progress:()=>game.cities.filter(c=>c.owned).length,
    rewardCash:1400,
    rewardXP:200
  },
  {
    title:"Build a Regional Empire",
    brief:"Capture four cities and establish a foothold across different biomes.",
    target:4,
    progress:()=>game.cities.filter(c=>c.owned).length,
    rewardCash:2200,
    rewardXP:260
  }
];

function IHbuildingTotal(types) {
  return game.cities
    .filter(c=>c.owned)
    .reduce((sum,c)=>sum+c.buildings.filter(b=>types.includes(b.type)).length,0);
}

function IHtotalPopulation() {
  return game.cities
    .filter(c=>c.owned)
    .reduce((sum,c)=>sum+(Number(c.population)||0),0);
}

function IHarmyTotal() {
  return game.cities
    .filter(c=>c.owned)
    .reduce((sum,c)=>sum+Object.values(c.army||{}).reduce((a,n)=>a+(Number(n)||0),0),0);
}

function IHcurrentMission() {
  IHensureProgressState();
  return IHMayorMissions[game.campaignLevel-1]||null;
}

function IHmissionProgress(mission) {
  if(!mission)return 0;
  return Math.min(mission.target,Math.max(0,Number(mission.progress())||0));
}

function IHmayorOffice() {
  IHensureProgressState();
  const mission=IHcurrentMission();
  const stage=game.campaignLevel;
  const playerLevel=Number(game.level)||1;

  if(!mission) {
    show(`
      <h2>🏛️ Mayor Tigress</h2>
      <p class="good"><b>Campaign complete.</b> The empire has completed all eight civic milestones.</p>
      <p>Continue expanding, improving your cities and securing the remaining regions.</p>
      <button onclick="world()">🌍 Open world map</button>
      <button onclick="resume()">Close</button>
    `);
    return;
  }

  const progress=IHmissionProgress(mission);
  const complete=progress>=mission.target;
  show(`
    <h2>🏛️ Mayor Tigress</h2>
    <p class="gold">Mission level ${stage} / ${IHMayorMissions.length} · Player level ${playerLevel}</p>
    <div class="ih-advisor-card">
      <h3>Mission ${stage}: ${mission.title}</h3>
      <p>${mission.brief}</p>
      <p><b>Progress:</b> ${progress} / ${mission.target}</p>
      <div class="ih-progress"><span style="width:${Math.round(progress/mission.target*100)}%"></span></div>
      <p class="gold">Reward: $${mission.rewardCash.toLocaleString()} · ${mission.rewardXP} XP · unlocks the next mission level</p>
      ${complete?
        `<button class="active" onclick="IHclaimMayorMission()">Claim reward & advance</button>`:
        `<button disabled>Complete the objectives to claim</button>`
      }
    </div>
    <p>Mission rewards also grant player XP. Some regional buildings require both a player level and a completed mission level.</p>
    <button onclick="resume()">Close</button>
  `);
}

function IHclaimMayorMission() {
  IHensureProgressState();
  const mission=IHcurrentMission();
  if(!mission||IHmissionProgress(mission)<mission.target) {
    notify("Tigress: the mission is not complete yet.");
    IHmayorOffice();
    return;
  }

  const completedLevel=game.campaignLevel;
  if(game.mayorCompleted.includes(completedLevel)) {
    notify("This mission reward has already been claimed.");
    return;
  }

  game.mayorCompleted.push(completedLevel);
  game.cash+=mission.rewardCash;
  game.xp+=mission.rewardXP;
  game.level=Math.min(100,1+Math.floor(game.xp/100));
  game.campaignLevel=Math.min(IHMayorMissions.length+1,completedLevel+1);
  save(true);
  hud();
  renderMenu();
  notify(`Mission complete: ${mission.title} · Player level ${game.level}`);
  IHmayorOffice();
}

function IHcommanderOffice() {
  const c=current();
  const enemies=game.cities
    .map((enemy,index)=>({enemy,index}))
    .filter(item=>!item.enemy.owned)
    .sort((a,b)=>a.enemy.strength-b.enemy.strength);
  const target=enemies[0]?.enemy||null;
  const power=target?armyPower(c,target.biome):armyPower(c);
  const strength=target?Math.ceil(target.strength):0;
  const margin=target?Math.round(power-Math.ceil(strength*1.15)):0;
  const defense=Math.round(shieldChance(c)*100);
  const damaged=c.buildings.filter(b=>(b.damage||0)>0).length;
  const commandCount=count(c,"command");
  const baseCount=count(c,"base");
  const troopCount=Object.values(c.army||{}).reduce((sum,n)=>sum+(Number(n)||0),0);
  const advice=[];

  if(!baseCount)advice.push("Construct an operational Army Base before training squads.");
  if(baseCount&&troopCount<4)advice.push("Recruit more units; four or more mixed squads provide a safer attack margin.");
  if(target&&power<strength*1.15)advice.push(`Do not invade ${target.name} yet: raise estimated power above ${Math.ceil(strength*1.15)} (current ${Math.floor(power)}).`);
  if(target&&power>=strength*1.15)advice.push(`Attack option: ${target.name} is within a recommended 15% force margin. Check food, fuel and credits first.`);
  if(!commandCount)advice.push("Build a Command Center to unlock the remote strategic strike.");
  if(defense<45)advice.push("Defence is below 45%. Build Air Shields and improve technology to intercept more raids.");
  if(damaged)advice.push(`Repair ${damaged} damaged building(s) before the next raid.`);
  if(!target)advice.push("No enemy cities remain. Keep Air Shields and repairs active to protect the empire.");
  if(target&&game.cooldown>0)advice.push(`Strategic actions are cooling down for ${Math.ceil(game.cooldown)} more seconds.`);

  show(`
    <h2>🎖️ Commander Tigermax</h2>
    <p class="gold">Military briefing for ${c.name} · ${c.biome}</p>
    <div class="ih-advisor-grid">
      <div class="ih-advisor-card"><b>Army strength</b><br>${Math.floor(power)}</div>
      <div class="ih-advisor-card"><b>Defence interception</b><br>${defense}%</div>
      <div class="ih-advisor-card"><b>Ready squads</b><br>${troopCount}</div>
      <div class="ih-advisor-card"><b>Damaged buildings</b><br>${damaged}</div>
    </div>
    <h3>Target assessment</h3>
    ${target?
      `<p><b>${target.name}</b> · ${target.biome} · Enemy strength ${strength}<br>Force is ${Math.abs(margin)} power ${margin>=0?"above":"below"} the recommended 15% safety threshold.</p>`:
      `<p>All cities are under your control.</p>`
    }
    <h3>Commander's recommendations</h3>
    <ul>${advice.map(line=>`<li>${line}</li>`).join("")}</ul>
    <p><small>Invasion requires at least $300, 30 food and 20 fuel. A remote strike requires a Command Center, $500 and 5 electronics. Raids target the active city and can damage buildings; Air Shields improve interception.</small></p>
    <button onclick="world()">🌍 Review targets & attack</button>
    <button onclick="IHopenArmyTab()">🪖 Open army panel</button>
    <button onclick="resume()">Close</button>
  `);
}

function IHopenArmyTab() {
  tab="Army";
  renderMenu();
  resume();
}

// Keep existing toolbar actions, but render progression-locked buildings as disabled gray.
const IHOriginalAction=action;
action=function(icon,label,cost,fn,active=false) {
  const type=Object.keys(B).find(key=>B[key][0]===label);
  const availability=type?IHBuildingAvailability(type):{allowed:true,reason:""};
  IHOriginalAction(icon,label,cost,()=>{
    if(!availability.allowed) {
      notify("🔒 "+availability.reason);
      return;
    }
    fn();
  },active);

  if(type&&!availability.allowed) {
    const button=$("actions").lastElementChild;
    button.disabled=true;
    button.classList.add("ih-locked");
    button.title=availability.reason;
    const small=button.querySelector("small");
    if(small)small.textContent="🔒 "+availability.reason;
  }
};

const IHOriginalCatalog=catalog;
catalog=function(category=catalogCategory) {
  IHOriginalCatalog(category);
  const buttons=$$("#window button[onclick]");
  for(const button of buttons) {
    const match=(button.getAttribute("onclick")||"").match(/chooseBuilding\('([^']+)'/);
    if(!match)continue;
    const type=match[1];
    const availability=IHBuildingAvailability(type);
    const card=button.parentElement;
    card.classList.add("ih-building-card");
    if(!availability.allowed) {
      card.classList.add("ih-locked-card");
      button.disabled=true;
      button.textContent="🔒 Locked";
      const note=document.createElement("p");
      note.className="ih-lock-note";
      note.textContent=availability.reason;
      card.insertBefore(note,button);
    } else {
      button.textContent="Construct";
    }
  }
};

function $$(selector) {
  return Array.from(document.querySelectorAll(selector));
}

const IHOriginalRenderMenu=renderMenu;
renderMenu=function() {
  IHOriginalRenderMenu();
  const mayor=document.createElement("button");
  mayor.textContent=`🏛 Tigress · Mission ${game.campaignLevel||1}`;
  mayor.onclick=IHmayorOffice;
  $("tabs").appendChild(mayor);

  const commander=document.createElement("button");
  commander.textContent="🎖 Tigermax";
  commander.onclick=IHcommanderOffice;
  $("tabs").appendChild(commander);
};

const IHOriginalHud=hud;
hud=function() {
  IHOriginalHud();
  if(!game)return;
  const badge=document.createElement("span");
  badge.className="ih-hud-badge";
  badge.textContent=`🏛 Mission ${game.campaignLevel||1}`;
  $("status").appendChild(badge);
};

const IHAdvisorStyle=document.createElement("style");
IHAdvisorStyle.textContent=`
.ih-locked,.ih-locked-card{
  filter:grayscale(1);
  opacity:.46!important;
}
.ih-locked-card{
  background:#17212b!important;
  border-color:#68727a!important;
}
.ih-lock-note{
  color:#c0c5c9;
  font-size:11px;
  line-height:1.35;
  min-height:30px;
}
.ih-advisor-card{
  background:#122b3c;
  border:1px solid #3a6178;
  border-radius:11px;
  padding:12px;
  margin:8px 0;
}
.ih-advisor-grid{
  display:grid;
  grid-template-columns:repeat(2,minmax(0,1fr));
  gap:7px;
}
.ih-progress{
  height:9px;
  background:#253d4c;
  border-radius:8px;
  overflow:hidden;
}
.ih-progress span{
  display:block;
  height:100%;
  background:#54ddb0;
}
.ih-hud-badge{color:#74e8c4}
#tabs button{white-space:nowrap}
`;
document.head.appendChild(IHAdvisorStyle);

IHensureProgressState();
renderMenu();
hud();
console.log("Iron Horizon regional buildings, Tigress missions, and Tigermax command briefing loaded");
