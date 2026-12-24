"use strict";

// ======================================================
// IRON HORIZON GLOBAL EMPIRE
// CITY EXPANSION V3
// ======================================================

const tiers = [
  "Basic",
  "Standard",
  "Modern",
  "Advanced",
  "Metropolitan"
];

const tierPrices = [1, 1.8, 3.1, 5, 8];

let constructionTier = 1;
let constructionRotation = 0;
let movingBuilding = null;

let catalogCategory = "City";
let disasterTimer = 0;
let expansionEffects = [];

const extraDefinitions = {

  police:[
    "Police Station","🚔",320,12,14,4,{},{}
  ],

  policeHQ:[
    "Police Headquarters","🚓",850,35,40,9,{},{}
  ],

  fire:[
    "Fire Station","🚒",380,14,16,5,{},{}
  ],

  rescue:[
    "Rescue Centre","🚑",450,18,22,6,{},{}
  ],

  shelter:[
    "Emergency Shelter","🏠",300,10,15,3,{},{}
  ],

  disaster:[
    "Disaster Centre","📡",650,25,30,8,{},{}
  ],

  clinic:[
    "Clinic","🩺",200,7,10,3,{},{}
  ],

  ambulance:[
    "Ambulance Station","🚑",300,10,15,4,{},{}
  ],

  medical:[
    "Medical Centre","🏥",900,40,45,12,{},{}
  ],

  pharmacy:[
    "Pharmacy","💊",170,5,7,2,{},{}
  ],

  kindergarten:[
    "Kindergarten","🧸",140,4,8,2,{},{}
  ],

  primary:[
    "Primary School","🏫",240,8,12,4,{},{}
  ],

  secondary:[
    "Secondary School","🏫",350,12,18,6,{},{}
  ],

  college:[
    "College","🎓",480,20,25,7,{},{}
  ],

  university:[
    "University","🎓",950,42,48,12,{},{}
  ],

  library:[
    "Library","📚",230,8,12,3,{},{}
  ],

  drainage:[
    "Drainage Station","🌊",300,12,15,4,{},{}
  ],

  reservoir:[
    "Water Reservoir","💧",420,15,25,3,{},{water:4}
  ],

  sewage:[
    "Sewage Treatment","♻️",460,18,25,6,{},{}
  ],

  recycling:[
    "Recycling Centre","♻️",380,14,20,5,{},{}
  ],

  landfill:[
    "Waste Centre","🚛",250,8,12,4,{},{}
  ],

  court:[
    "Courthouse","⚖️",650,24,30,7,{},{}
  ],

  parliament:[
    "Parliament","🏛️",1500,65,85,15,{},{}
  ],

  bank:[
    "National Bank","🏦",750,30,35,8,{},{}
  ],

  post:[
    "Post Office","📮",190,6,9,3,{},{}
  ],

  hotel:[
    "Hotel","🏨",600,25,30,8,{},{}
  ],

  resort:[
    "Beach Resort","🏖️",850,35,40,9,{},{}
  ],

  mall:[
    "Shopping Mall","🛍️",800,35,45,12,{},{}
  ],

  cinema:[
    "Cinema","🎬",430,15,18,6,{},{}
  ],

  museum:[
    "Museum","🏛️",550,20,25,7,{},{}
  ],

  business:[
    "Business Tower","🏙️",900,40,45,14,{},{}
  ],

  warehouse:[
    "Warehouse","📦",320,15,18,4,{},{}
  ],

  vehicleFactory:[
    "Vehicle Factory","🚛",650,30,35,12,
    {steel:2,electronics:1},{machinery:1.5}
  ],

  shipyard:[
    "Shipyard","🚢",1100,55,60,15,
    {steel:3,electronics:1},{machinery:2}
  ],

  shipTerminal:[
    "Passenger Terminal","🛳️",650,25,30,8,{},{}
  ],

  navalBase:[
    "Naval Headquarters","⚓",1100,55,70,15,{},{}
  ],

  airBase:[
    "Air Headquarters","🛩️",1150,55,70,15,{},{}
  ],

  backupPower:[
    "Backup Generator","🔋",420,18,15,0,{},{}
  ]
};

Object.assign(B, extraDefinitions);

categories.Safety = [
  "police",
  "policeHQ",
  "fire",
  "rescue",
  "shelter",
  "disaster",
  "court"
];

categories.Health = [
  "clinic",
  "hospital",
  "ambulance",
  "medical",
  "pharmacy"
];

categories.Education = [
  "kindergarten",
  "primary",
  "secondary",
  "college",
  "university",
  "library"
];

categories.Utilities = [
  "water",
  "reservoir",
  "drainage",
  "sewage",
  "recycling",
  "landfill"
];

categories.Government = [
  "parliament",
  "bank",
  "post",
  "court"
];

categories.Tourism = [
  "hotel",
  "resort",
  "mall",
  "cinema",
  "museum",
  "stadium",
  "business"
];

categories.Logistics = [
  "warehouse",
  "vehicleFactory",
  "shipyard",
  "shipTerminal"
];

categories.Energy.push("backupPower");

categories.Military.push(
  "airBase",
  "navalBase"
);

// ======================================================
// MODEL GENERATION
// ======================================================

const originalBuildingModel = buildingModel;

function isRoadType(type) {
  return ["road","rail"].includes(type);
}

function modelColor(type) {
  if (categories.Health.includes(type))
    return 0xdde8ed;

  if (categories.Safety.includes(type))
    return type==="fire"?0xcb523d:0x426785;

  if (categories.Education.includes(type))
    return 0xc5a477;

  if (categories.Government.includes(type))
    return 0xd6d8d1;

  if (categories.Tourism.includes(type))
    return 0x82a8bb;

  return 0x899da7;
}

function officeModel(b) {
  const g = group(b.x,.025,b.z);

  const tier = Math.max(1,b.level || 1);

  const color = modelColor(b.type);

  const baseHeight = [
    .55,
    .88,
    1.35,
    2.05,
    3.35
  ][Math.min(4,tier-1)];

  const specialHeight =
    ["tower","business","hotel"].includes(b.type)
      ? 1.45 : 1;

  const height = baseHeight * specialHeight;

  box(
    g,0x85969c,
    0,.07,0,
    .94,.14,.94
  );

  box(
    g,color,
    0,.14+height/2,0,
    .72,height,.72
  );

  const floors = Math.max(
    1,
    Math.floor(height/.24)
  );

  const glassColor =
    tier>=3?0x5a9fb9:0x739db1;

  for(let i=0;i<floors;i++) {

    const y=.27+i*.24;

    box(
      g,glassColor,
      0,y,.369,
      .57,.12,.015
    );

    box(
      g,glassColor,
      .369,y,0,
      .015,.12,.57
    );

    box(
      g,glassColor,
      0,y,-.369,
      .57,.12,.015
    );

    box(
      g,glassColor,
      -.369,y,0,
      .015,.12,.57
    );
  }

  box(
    g,0x3b596c,
    0,height+.18,0,
    .79,.08,.79
  );

  box(
    g,0x263b49,
    0,.3,.385,
    .19,.31,.035
  );

  if(tier>=3) {

    box(
      g,0x6a7d85,
      -.13,height+.29,-.08,
      .27,.15,.27
    );

    box(
      g,0x294e73,
      .17,height+.28,.1,
      .26,.07,.32
    );
  }

  if(tier>=4) {

    cyl(
      g,0xd1e3e5,
      -.19,height+.53,.02,
      .018,.58
    );

    shape(
      g,sphere,0xf26c55,
      -.19,height+.84,.02,
      .04,.04,.04
    );
  }

  if(categories.Health.includes(b.type)) {

    box(
      g,0xe34343,
      0,height+.25,0,
      .45,.055,.12
    );

    box(
      g,0xe34343,
      0,height+.26,0,
      .12,.055,.45
    );
  }

  if(["police","policeHQ"].includes(b.type)) {

    box(
      g,0x3189ec,
      -.11,height+.28,.23,
      .15,.1,.11
    );

    box(
      g,0xf14c45,
      .11,height+.28,.23,
      .15,.1,.11
    );
  }

  if(b.type==="fire") {

    for(const x of [-.2,.2]) {

      box(
        g,0x8e2524,
        x,.33,.38,
        .28,.35,.035
      );
    }
  }

  if(categories.Education.includes(b.type)) {

    box(
      g,0x8c5837,
      0,height+.29,0,
      .56,.12,.56
    );
  }

  if(categories.Government.includes(b.type)) {

    for(const x of [-.28,-.09,.09,.28]) {

      cyl(
        g,0xe7e0ca,
        x,.43,.38,
        .035,.57
      );
    }
  }

  return g;
}

function stadiumModel(b) {

  const g=group(b.x,.025,b.z);

  const level=b.level||1;

  cyl(
    g,0x8d999e,
    0,.14,0,
    .49,.26
  );

  cyl(
    g,0x3e8954,
    0,.29,0,
    .38,.05
  );

  box(
    g,0x579b57,
    0,.33,0,
    .48,.025,.28
  );

  box(
    g,0xf1efe2,
    0,.35,0,
    .018,.015,.28
  );

  const total=16;

  for(let i=0;i<total;i++) {

    const a=i/total*Math.PI*2;

    const x=Math.sin(a)*.4;
    const z=Math.cos(a)*.4;

    const seat=box(
      g,
      i%2?0x2e6ca0:0x4d90bb,
      x,.33+level*.025,z,
      .16,.13+level*.06,.12
    );

    seat.rotation.y=a;

    if(level>=3) {

      const roof=box(
        g,0xe7ecee,
        x,.55+level*.055,z,
        .19,.045,.16
      );

      roof.rotation.y=a;
    }
  }

  for(const x of [-.32,.32]) {
    for(const z of [-.32,.32]) {

      cyl(
        g,0xd6dde0,
        x,.57,z,
        .014,.83
      );

      box(
        g,0xffedb1,
        x,1,z,
        .13,.09,.05
      );
    }
  }

  return g;
}

buildingModel=function(b) {

  let g;

  if(b.type==="stadium") {

    g=stadiumModel(b);

  } else if(
    extraDefinitions[b.type]||
    (
      ["home","tower","market","hospital"]
        .includes(b.type)&&b.level>=2
    )
  ) {

    g=officeModel(b);

  } else {

    g=originalBuildingModel(b);
  }

  g.rotation.y=b.rotation||0;

  if((b.damage||0)>=70) {

    box(
      g,0x493e36,
      0,.24,0,
      .87,.25,.87
    );
  }

  return g;
};

// ======================================================
// GENERATED BUILDING CATALOG PREVIEWS
// ======================================================

let previewRenderer=null;
let previewScene=null;
let previewCamera=null;

const previewCache=new Map();

function initPreviewRenderer() {

  if(previewRenderer)return;

  previewRenderer=new THREE.WebGLRenderer({
    antialias:true,
    alpha:true,
    preserveDrawingBuffer:true,
    powerPreference:"low-power"
  });

  previewRenderer.setSize(150,120);

  previewRenderer.outputColorSpace=
    THREE.SRGBColorSpace;

  previewScene=new THREE.Scene();

  previewScene.background=
    new THREE.Color(0x183247);

  previewCamera=new THREE.PerspectiveCamera(
    32,150/120,.01,100
  );

  const light=new THREE.HemisphereLight(
    0xffffff,0x889975,2.2
  );

  const direction=new THREE.DirectionalLight(
    0xffedcc,2.5
  );

  direction.position.set(-3,6,4);

  previewScene.add(light,direction);
}

function buildingPreview(type,tier) {

  const key=[
    type,tier,current().biome
  ].join("-");

  if(previewCache.has(key)){
    return previewCache.get(key);
  }

  try {

    initPreviewRenderer();

    const model=buildingModel({
      type,
      x:0,
      z:0,
      level:tier,
      rotation:0,
      active:true
    });

    scene.remove(model);

    previewScene.add(model);

    model.updateMatrixWorld(true);

    const bounds=new THREE.Box3()
      .setFromObject(model);

    const center=bounds.getCenter(
      new THREE.Vector3()
    );

    const size=bounds.getSize(
      new THREE.Vector3()
    );

    const extent=Math.max(
      size.x,size.y,size.z,1
    );

    previewCamera.position.set(
      center.x+extent*1.55,
      center.y+extent*1.25,
      center.z+extent*1.95
    );

    previewCamera.lookAt(center);

    previewRenderer.render(
      previewScene,
      previewCamera
    );

    const image=previewRenderer.domElement
      .toDataURL("image/png");

    previewScene.remove(model);

    if(previewCache.size>=80) {

      const first=previewCache.keys()
        .next().value;

      previewCache.delete(first);
    }

    previewCache.set(key,image);

    return image;

  } catch(error) {

    console.warn("Preview unavailable",error);

    return "";
  }
}

function buildingCost(type,tier) {

  const d=B[type];

  const multiplier=tierPrices[
    clamp(tier-1,0,4)
  ];

  return {
    cash:Math.ceil(d[2]*multiplier),
    steel:Math.ceil(d[3]*multiplier),
    cement:Math.ceil(d[4]*multiplier)
  };
}

function catalog(category=catalogCategory) {

  catalogCategory=category;

  const types=categories[category]||[];

  const tierButtons=tiers.map((name,i)=>`
    <button
      class="${constructionTier===i+1?"active":""}"
      onclick="chooseTier(${i+1})">
      ${name}
    </button>
  `).join("");

  const categoriesHTML=Object.keys(categories)
    .map(name=>`
      <button
        class="${name===category?"active":""}"
        onclick="catalog('${name}')">
        ${name}
      </button>
    `).join("");

  const cards=types.map(type=>{

    const tier=isRoadType(type)?1:constructionTier;

    const image=buildingPreview(type,tier);

    const d=B[type];

    const cost=buildingCost(type,tier);

    return `
      <div style="
        background:#153047;
        border:1px solid #365971;
        border-radius:12px;
        padding:8px;
        min-width:0">

        ${
          image?
          `<img
             src="${image}"
             style="width:100%;border-radius:8px">`:
          `<div style="font-size:35px">${d[1]}</div>`
        }

        <b>${d[0]}</b><br>

        <small>${tiers[tier-1]}</small>

        <div style="font-size:12px">
          💰 ${cost.cash}<br>
          ⚙️ Steel: ${cost.steel}<br>
          🧱 Cement: ${cost.cement}<br>
          ⚡ Power: ${d[5]}
        </div>

        <button onclick="
          chooseBuilding('${type}',${tier})
        ">
          Construct
        </button>
      </div>
    `;
  }).join("");

  show(`
    <h2>🏗️ Building Catalog</h2>

    <div style="
      display:flex;
      overflow:auto;
      gap:4px;
      margin-bottom:10px">
      ${categoriesHTML}
    </div>

    <div style="
      display:flex;
      overflow:auto;
      gap:4px;
      margin-bottom:12px">
      ${tierButtons}
    </div>

    <div style="
      display:grid;
      grid-template-columns:
        repeat(auto-fit,minmax(126px,1fr));
      gap:9px">
      ${cards}
    </div>

    <button onclick="resume()">Close</button>
  `);
}

function chooseTier(level) {

  constructionTier=level;

  catalog(catalogCategory);
}

function chooseBuilding(type,tier) {

  constructionTier=tier;
  constructionRotation=0;
  movingBuilding=null;

  mode=type;

  resume();

  renderMenu();
}

// ======================================================
// BUILDING MANAGEMENT
// ======================================================

function connectedLocation(type,x,z) {

  const c=current();

  connectRoads(c);

  return c.buildings.some(b=>

    b!==movingBuilding&&
    b.connected&&

    (
      ["road","rail"].includes(b.type)||
      (
        b.type==="hq"&&
        ["road","rail"].includes(type)
      )
    )&&

    Math.abs(b.x-x)+Math.abs(b.z-z)===1
  );
}

function coastalLocation(x,z) {

  return [
    [1,0],[-1,0],[0,1],[0,-1]
  ].some(([dx,dz])=>{

    const nx=x+dx;
    const nz=z+dz;

    return inside(nx,nz)&&isWater(nx,nz);
  });
}

function needsCoast(type) {

  return [
    "port",
    "shipyard",
    "shipTerminal",
    "navalBase",
    "resort"
  ].includes(type);
}

function resetConstruction() {

  movingBuilding=null;
  constructionTier=1;
  constructionRotation=0;
  mode=null;
}

build=function(type,x,z) {

  if(!inside(x,z)||isWater(x,z)||at(x,z)) {

    notify("Choose empty land");

    return;
  }

  if(!connectedLocation(type,x,z)) {

    notify("Connect the site to a road or railway");

    return;
  }

  if(needsCoast(type)&&!coastalLocation(x,z)) {

    notify("This structure requires a coast");

    return;
  }

  if(movingBuilding) {

    const movingCost=Math.ceil(
      B[movingBuilding.type][2]*.1
    );

    if(game.cash<movingCost) {

      notify("Insufficient relocation funds");

      return;
    }

    game.cash-=movingCost;

    movingBuilding.x=x;
    movingBuilding.z=z;

    movingBuilding.rotation=
      constructionRotation;

    resetConstruction();

    rebuild();
    renderMenu();
    hud();

    notify("Building relocated");

    return;
  }

  const level=isRoadType(type)?1:constructionTier;

  const cost=buildingCost(type,level);

  if(
    game.cash<cost.cash||
    game.stock.steel<cost.steel||
    game.stock.cement<cost.cement
  ) {

    notify("Not enough construction resources");

    return;
  }

  game.cash-=cost.cash;
  game.stock.steel-=cost.steel;
  game.stock.cement-=cost.cement;

  const b={
    type,
    x,z,
    level,
    rotation:constructionRotation,
    damage:0,
    active:false
  };

  current().buildings.push(b);

  game.xp+=10*level;

  for(const tree of trees) {

    if(
      tree.userData.x===x&&
      tree.userData.z===z
    ) {
      scene.remove(tree);
    }
  }

  models.push(buildingModel(b));

  if(!isRoadType(type)) {

    resetConstruction();
  }

  renderMenu();
  hud();

  notify(B[type][0]+" constructed");
};

function moveSelected() {

  if(!selected||selected.type==="hq")return;

  movingBuilding=selected;

  constructionRotation=
    selected.rotation||0;

  mode=selected.type;

  resume();

  renderMenu();

  notify("Tap a new location");
}

function rotateSelected() {

  if(!selected)return;

  selected.rotation=
    ((selected.rotation||0)+Math.PI/2)
    %(Math.PI*2);

  rebuild();

  inspect(selected);
}

function rotateConstruction() {

  constructionRotation=
    (constructionRotation+Math.PI/2)
    %(Math.PI*2);

  notify(
    "Direction: "+
    Math.round(constructionRotation*180/Math.PI)+
    "°"
  );
}

function repairSelected() {

  if(!selected)return;

  const damage=selected.damage||0;

  const cost=Math.ceil(
    damage*Math.max(1,B[selected.type][2]/180)
  );

  if(game.cash<cost) {

    notify("Not enough credits");

    return;
  }

  game.cash-=cost;

  selected.damage=0;
  selected.active=true;

  rebuild();

  resume();

  notify("Repairs complete");
}

inspect=function(b) {

  selected=b;

  const d=B[b.type];

  const damage=b.damage||0;

  const moveCost=Math.ceil(d[2]*.1);

  const repairCost=Math.ceil(
    damage*Math.max(1,d[2]/180)
  );

  const image=buildingPreview(
    b.type,
    Math.min(b.level,5)
  );

  show(`
    <h2>${d[1]} ${d[0]}</h2>

    ${image?
      `<img
         src="${image}"
         width="150"
         style="border-radius:10px">`:
      ""
    }

    <p>
      Level: ${b.level}<br>

      Direction:
      ${Math.round(
        (b.rotation||0)*180/Math.PI
      )}°<br>

      Condition:
      ${Math.max(0,100-damage)}%<br>

      Power demand: ${d[5]}<br>

      Status:
      <b class="${b.active?"good":"bad"}">
        ${damage>=70?
          "Damaged":
          b.active?"Operational":"Inactive"}
      </b>
    </p>

    ${b.type!=="hq"?`
      <button onclick="moveSelected()">
        Move $${moveCost}
      </button>

      <button onclick="rotateSelected()">
        Rotate 90°
      </button>

      ${!isRoadType(b.type)?
        `<button onclick="upgrade()">
           Upgrade
         </button>`:
        ""
      }

      <button onclick="demolish()">
        Demolish
      </button>
    `:""}

    ${damage>0?
      `<button onclick="repairSelected()">
        Repair $${repairCost}
       </button>`:
      ""
    }

    <button onclick="resume()">Close</button>
  `);
};

// ======================================================
// CIVIL SERVICES
// ======================================================

function serviceScore(c,types) {

  return c.buildings
    .filter(b=>
      b.active&&
      (b.damage||0)<70&&
      types.includes(b.type)
    )
    .reduce(
      (sum,b)=>sum+b.level,
      0
    );
}

function serviceCoverage(c) {

  const required=Math.max(
    1,
    c.population/180
  );

  function coverage(types) {

    return Math.min(
      100,
      Math.round(
        serviceScore(c,types)/required*100
      )
    );
  }

  return {

    safety:coverage([
      "police",
      "policeHQ",
      "court"
    ]),

    fire:coverage([
      "fire",
      "rescue",
      "disaster"
    ]),

    health:coverage([
      "clinic",
      "hospital",
      "ambulance",
      "medical",
      "pharmacy"
    ]),

    education:coverage([
      "kindergarten",
      "primary",
      "secondary",
      "college",
      "university",
      "library"
    ]),

    sanitation:coverage([
      "sewage",
      "recycling",
      "landfill"
    ]),

    flood:coverage([
      "drainage",
      "reservoir",
      "disaster"
    ])
  };
}

function simulateServices(c) {

  const s=serviceCoverage(c);

  c.services=s;

  const happinessBonus=
    s.health*.05+
    s.education*.04+
    s.safety*.04+
    s.sanitation*.05;

  c.happiness=clamp(
    c.happiness+happinessBonus,
    0,100
  );

  c.pollution=Math.max(
    0,
    (c.pollution||0)-s.sanitation*.12
  );

  const educationIncome=
    s.education*.012*
    Math.max(1,c.population/50);

  const tourismIncome=
    serviceScore(c,[
      "hotel",
      "resort",
      "mall",
      "cinema",
      "museum",
      "business"
    ])*3;

  const bankingIncome=
    serviceScore(c,["bank"])*2;

  const universityResearch=
    serviceScore(c,["university"])*.35;

  const extraIncome=
    educationIncome+
    tourismIncome+
    bankingIncome;

  c.income+=extraIncome;

  game.cash+=extraIncome;

  game.science+=universityResearch;
}

const originalEconomicTick=economicTick;

economicTick=function(c) {

  const all=c.buildings;

  const working=all.filter(b=>
    (b.damage||0)<70
  );

  c.buildings=working;

  try {
    originalEconomicTick(c);
  }
  finally {
    c.buildings=all;
  }

  for(const b of all) {

    if((b.damage||0)>=70) {

      b.active=false;
      b.connected=false;
    }
  }

  simulateServices(c);
};

function serviceDashboard() {

  const c=current();

  const s=serviceCoverage(c);

  const meter=(label,value)=>`
    <div style="margin:10px 0">

      <div style="
        display:flex;
        justify-content:space-between">

        <span>${label}</span>
        <b>${value}%</b>

      </div>

      <div style="
        background:#233c50;
        height:9px;
        border-radius:5px;
        overflow:hidden">

        <div style="
          background:${value>=60?
            "#56dba5":"#edaa50"};
          height:100%;
          width:${value}%">
        </div>

      </div>
    </div>
  `;

  show(`
    <h2>🏙️ Public Services</h2>

    ${meter("Police coverage",s.safety)}
    ${meter("Fire protection",s.fire)}
    ${meter("Healthcare",s.health)}
    ${meter("Education",s.education)}
    ${meter("Sanitation",s.sanitation)}
    ${meter("Flood protection",s.flood)}

    <button onclick="catalog('Safety')">
      Build services
    </button>

    <button onclick="resume()">Close</button>
  `);
}

// ======================================================
// DISASTER SYSTEM
// ======================================================

const disasters = {

  fire:{
    title:"🔥 Urban fire",
    coverage:"fire",
    damage:35
  },

  flood:{
    title:"🌊 Flood",
    coverage:"flood",
    damage:42
  },

  storm:{
    title:"🌪️ Severe storm",
    coverage:"flood",
    damage:28
  },

  earthquake:{
    title:"🌎 Earthquake",
    coverage:"fire",
    damage:48
  },

  accident:{
    title:"🏭 Industrial accident",
    coverage:"fire",
    damage:32
  },

  crime:{
    title:"🚨 Crime incident",
    coverage:"safety",
    damage:0
  },

  drought:{
    title:"☀️ Drought",
    coverage:"flood",
    damage:0
  }
};

function eventHistory(text) {

  if(!game.history)game.history=[];

  game.history.unshift({
    day:game.day,
    city:current().name,
    text
  });

  game.history=game.history.slice(0,40);
}

function disasterEffect(b,type) {

  if(!b)return;

  const g=group(b.x,.25,b.z);

  const total=type==="fire"?10:6;

  for(let i=0;i<total;i++) {

    const color=type==="fire"?
      (i%2?0xff963c:0xe45125):
      type==="flood"?
      0x51b9e5:
      0xb6b4ac;

    const particle=shape(
      g,sphere,color,
      (Math.random()-.5)*.75,
      Math.random()*.7,
      (Math.random()-.5)*.75,
      .09,.12,.09
    );

    particle.userData.speed=
      .3+Math.random()*.7;
  }

  expansionEffects.push({
    kind:"disaster",
    group:g,
    life:8,
    city
  });
}

function triggerDisaster() {

  const c=current();

  const choices=[
    "fire",
    "storm",
    "earthquake",
    "accident",
    "crime"
  ];

  if(season()==="Rainy") {

    choices.push("flood","flood");
  } else {

    choices.push("drought","drought");
  }

  const type=choices[
    Math.floor(Math.random()*choices.length)
  ];

  const d=disasters[type];

  const coverage=serviceCoverage(c);

  const protection=
    coverage[d.coverage]/100;

  const severity=1-protection*.8;

  if(type==="crime") {

    game.cash=Math.max(
      0,
      game.cash-170*severity
    );
  }

  if(type==="drought") {

    game.stock.water=Math.max(
      0,
      game.stock.water-120*severity
    );

    game.stock.food=Math.max(
      0,
      game.stock.food-70*severity
    );
  }

  if(d.damage>0) {

    const candidates=c.buildings.filter(b=>
      !isRoadType(b.type)&&
      b.type!=="hq"
    );

    const amount=Math.min(
      candidates.length,
      1+Math.floor(Math.random()*3)
    );

    for(let i=0;i<amount;i++) {

      const index=Math.floor(
        Math.random()*candidates.length
      );

      const b=candidates.splice(index,1)[0];

      if(!b)continue;

      b.damage=clamp(
        (b.damage||0)+
        Math.round(d.damage*severity),
        0,100
      );

      if(b.damage>=70)b.active=false;

      disasterEffect(b,type);
    }
  }

  const message=
    d.title+
    " · Protection "+
    Math.round(protection*100)+"%";

  notify(message);

  eventHistory(message);
}

function historyMenu() {

  const records=game.history||[];

  show(`
    <h2>📋 City Events</h2>

    ${records.length?
      records.map(item=>`
        <div style="
          padding:8px;
          border-bottom:1px solid #345269">

          <small>
            Day ${item.day} · ${item.city}
          </small>

          <br>${item.text}

        </div>
      `).join(""):
      "<p>No recent events.</p>"
    }

    <button onclick="resume()">Close</button>
  `);
}

// ======================================================
// FICTIONAL STRATEGIC DEFENSE ANIMATION
// ======================================================

function defenseAnimation(blocked,target) {

  const g=group();

  const incoming=shape(
    g,sphere,0xff8052,
    0,0,0,
    .115,.115,.115
  );

  const shield=shape(
    g,sphere,0x52d8ff,
    0,0,0,
    .13,.13,.13
  );

  shield.visible=blocked;

  expansionEffects.push({

    kind:"shield",
    group:g,
    incoming,
    shield,
    target:{
      x:target.x,
      z:target.z
    },

    blocked,
    time:0,
    life:3.5,
    city
  });
}

enemyEvent=function() {

  const enemies=game.cities.filter(
    c=>!c.owned
  );

  if(!enemies.length)return;

  const c=current();

  const chance=shieldChance(c);

  const blocked=Math.random()<chance;

  const targets=c.buildings.filter(
    b=>!isRoadType(b.type)&&b.type!=="hq"
  );

  const target=targets[
    Math.floor(Math.random()*targets.length)
  ]||c.buildings[0];

  if(!target)return;

  defenseAnimation(blocked,target);

  if(blocked) {

    const message=
      "🛡️ Strategic shield intercepted the attack";

    notify(message);

    eventHistory(message);

  } else {

    target.damage=clamp(
      (target.damage||0)+20,
      0,100
    );

    if(target.damage>=70)target.active=false;

    game.cash=Math.max(
      0,
      game.cash-Math.min(game.cash*.04,250)
    );

    const message=
      "⚠️ Strategic event damaged "+
      B[target.type][0];

    notify(message);

    eventHistory(message);
  }
};

function updateExpansionEffects(dt) {

  for(let i=expansionEffects.length-1;i>=0;i--) {

    const p=expansionEffects[i];

    p.life-=dt;

    if(p.city!==city) {

      p.life=0;
    }

    if(p.kind==="disaster") {

      for(const m of p.group.children) {

        m.position.y+=dt*m.userData.speed;

        if(m.position.y>1.8) {

          m.position.y=.2;
        }

        m.scale.y=.12+
          Math.sin(performance.now()*.005)*.04;
      }
    }

    if(p.kind==="shield") {

      p.time+=dt;

      const t=Math.min(1,p.time/3);

      const limit=p.blocked?.7:1;

      const progress=t*limit;

      const tx=p.target.x;
      const tz=p.target.z;

      p.incoming.position.set(
        tx-8*(1-progress),
        8*(1-progress)+.5,
        tz-4*(1-progress)
      );

      if(p.blocked) {

        p.shield.position.set(
          tx-2.4*t,
          .5+2.4*t,
          tz-1.2*t
        );
      }

      if(t>=1) {

        p.incoming.visible=false;
        p.shield.visible=false;

        if(!p.flash) {

          const flash=shape(
            p.group,sphere,
            p.blocked?0x76e8ff:0xffb447,
            p.incoming.position.x,
            p.incoming.position.y,
            p.incoming.position.z,
            .34,.34,.34
          );

          p.flash=flash;
        }
      }

      if(p.flash) {

        const size=Math.max(0,p.life*.6);

        p.flash.scale.setScalar(size);
      }
    }

    if(p.life<=0) {

      scene.remove(p.group);

      expansionEffects.splice(i,1);
    }
  }
}

// ======================================================
// SIMULATION INTEGRATION
// ======================================================

const originalExpansionTick=tick;

tick=function() {

  originalExpansionTick();

  disasterTimer++;

  if(disasterTimer>=150) {

    disasterTimer=0;

    if(Math.random()<.55) {

      triggerDisaster();
    }
  }
};

const originalExpansionEnvironment=environment;

environment=function(dt,time) {

  originalExpansionEnvironment(dt,time);

  updateExpansionEffects(dt);
};

// ======================================================
// USER INTERFACE INTEGRATION
// ======================================================

const originalExpansionMenu=renderMenu;

renderMenu=function() {

  originalExpansionMenu();

  const tabs=$("tabs");

  const catalogButton=document.createElement("button");

  catalogButton.textContent="🏗 Catalog";

  catalogButton.onclick=()=>{
    catalog(categories[tab]?tab:"City");
  };

  tabs.prepend(catalogButton);

  const servicesButton=document.createElement("button");

  servicesButton.textContent="🏥 Services";

  servicesButton.onclick=serviceDashboard;

  tabs.appendChild(servicesButton);

  const eventsButton=document.createElement("button");

  eventsButton.textContent="📋 Events";

  eventsButton.onclick=historyMenu;

  tabs.appendChild(eventsButton);

  if(movingBuilding||mode) {

    const rotate=document.createElement("button");

    rotate.textContent="↻ Rotate";

    rotate.onclick=rotateConstruction;

    $("actions").prepend(rotate);

    const cancel=document.createElement("button");

    cancel.textContent="✕ Cancel";

    cancel.onclick=()=>{

      resetConstruction();

      renderMenu();
    };

    $("actions").prepend(cancel);
  }

  if(movingBuilding) {

    $("hint").textContent=
      "Moving "+B[movingBuilding.type][0]+
      " — tap the destination";
  }
};

// ======================================================
// EXPANSION STYLES
// ======================================================

const expansionStyle=document.createElement("style");

expansionStyle.textContent=`

#window{
 width:min(760px,97vw);
}

#tabs{
 scroll-behavior:smooth;
}

#window img{
 display:block;
 margin:3px auto 8px auto;
}

#window button{
 min-height:34px;
}

@media(max-height:500px){

 #window{
  padding:12px;
 }

 #window h2{
  font-size:17px;
 }

 #window button{
  font-size:11px;
  padding:7px;
 }
}
`;

document.head.appendChild(expansionStyle);

console.log(
  "Iron Horizon City Expansion V3 loaded"
);