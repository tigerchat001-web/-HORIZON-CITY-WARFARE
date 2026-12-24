"use strict";
(function(){
 const VERSION=1;
 const META=[
  {x:18,y:12,n:[1,2,3],mode:"road",specialty:"Capital services"},
  {x:10,y:20,n:[0,2,4,5],mode:"road",specialty:"Agriculture"},
  {x:23,y:24,n:[0,1,3,5],mode:"road",specialty:"River trade"},
  {x:32,y:14,n:[0,2,6,7,9],mode:"sea",specialty:"Port logistics"},
  {x:4,y:34,n:[1,5,8],mode:"road",specialty:"Mining & solar"},
  {x:16,y:37,n:[1,2,4,6,8],mode:"road",specialty:"Mountain industry"},
  {x:36,y:35,n:[3,5,7,9],mode:"sea",specialty:"Island tourism"},
  {x:46,y:24,n:[3,6,8,9,10],mode:"rail",specialty:"Heavy industry"},
  {x:27,y:48,n:[4,5,7,10],mode:"road",specialty:"Arctic research"},
  {x:48,y:42,n:[3,6,7,10],mode:"sea",specialty:"Ocean shipping"},
  {x:39,y:7,n:[7,8,9],mode:"rail",specialty:"Federal capital"}
 ];
 const GOODS=["food","water","iron","coal","steel","fuel","timber","crops","electronics","machinery","copper","oil","limestone","cement","gold","goods"];
 const PRICES={food:8,water:2,iron:5,coal:5,steel:15,fuel:12,timber:5,crops:4,electronics:25,machinery:45,copper:8,oil:7,limestone:4,cement:10,gold:70,goods:20};
 const clamp=(v,a,b)=>Math.max(a,Math.min(b,v));
 const num=(v,d)=>Number.isFinite(Number(v))?Number(v):(d||0);
 function region(c,i){
  const m=META[i];
  return {x:m.x,y:m.y,neighbors:m.n.slice(),mode:m.mode,specialty:m.specialty,
   treasury:c.owned?1200:1800+i*230,income:0,expenses:0,stability:76+i*7%19,
   relation:c.owned?100:25+i*3,stock:{food:90+i*7,water:120+i*5,iron:30,coal:24,steel:12,fuel:35,timber:25,crops:45,electronics:8,machinery:5,copper:15,oil:20,limestone:20,cement:10,gold:5,goods:10},
   tradeVolume:0,lastIncident:"None",ai:{policy:i%3===0?"balanced":i%3===1?"industry":"trade",military:45+i*8,threat:0},routes:[]};
 }
 function seedCity(c,i){
  if(i===0||c.owned||!Array.isArray(c.buildings)||c.buildings.length)return;
  const roads=[7,8,9,10,11,12,13,14].map(x=>({type:"road",x:x,z:16,level:1,active:true}));
  roads.push({type:"road",x:10,z:12,level:1,active:true},{type:"road",x:10,z:13,level:1,active:true},{type:"road",x:10,z:14,level:1,active:true},{type:"road",x:10,z:15,level:1,active:true});
  const core=[{type:"hq",x:10,z:11,level:1,active:true},{type:"home",x:8,z:15,level:1,active:true},{type:"market",x:9,z:15,level:1,active:true},{type:"home",x:11,z:15,level:1,active:true}];
  const special=[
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
  ][i-1]||["farm","market","solar","water","base"];
  const coords=[[7,15],[12,15],[8,17],[9,17],[11,17]];
  const additions=special.map((type,j)=>({type:type,x:coords[j][0],z:coords[j][1],level:1,active:true}));
  c.buildings=roads.concat(core,additions);
 }
 function aiExpansion(){
  game.cities.forEach((c,i)=>{
   if(c.owned)return;
   const r=c.region;
   if(r.treasury<1800||c.buildings.length>=28)return;
   const choices=r.ai.policy==="industry"?["ironmine","coalmine","steelmill","wind"]:r.ai.policy==="trade"?["market","port","road","goods"]:["farm","water","home","solar"];
   const type=choices[(game.day+i+c.buildings.length)%choices.length];
   const occupied=new Set(c.buildings.map(b=>b.x+","+b.z));
   const spots=[[6,14],[7,14],[12,14],[13,14],[14,15],[7,17],[12,17],[13,17],[14,17],[8,18],[10,18],[12,18]];
   const spot=spots.find(p=>!occupied.has(p[0]+","+p[1]));
   if(!spot)return;
   const cost=type==="steelmill"?420:type==="port"?750:type==="ironmine"?250:180;
   if(r.treasury<cost)return;
   r.treasury-=cost;
   c.buildings.push({type:type,x:spot[0],z:spot[1],level:1,active:true});
   log(c.name+" imejenga "+type+" kwa bajeti yake.");
  });
 }
 function ensure(){
  if(typeof game==="undefined"||!Array.isArray(game.cities)||game.cities.length!==11)return false;
  if(!game.regional)game.regional={version:VERSION,tick:0,routes:[],shipments:[],history:[],diplomacy:{treaties:[]},totalTrade:0,worldStability:78};
  game.regional.version=VERSION;
  if(!Number.isFinite(Number(game.regional.tick)))game.regional.tick=0;
  if(!Array.isArray(game.regional.routes))game.regional.routes=[];
  if(!Array.isArray(game.regional.shipments))game.regional.shipments=[];
  if(!Array.isArray(game.regional.history))game.regional.history=[];
  if(!game.regional.diplomacy||typeof game.regional.diplomacy!=="object")game.regional.diplomacy={treaties:[]};
  if(!Array.isArray(game.regional.diplomacy.treaties))game.regional.diplomacy.treaties=[];
  if(!Number.isFinite(Number(game.regional.totalTrade)))game.regional.totalTrade=0;
  if(!Number.isFinite(Number(game.regional.worldStability)))game.regional.worldStability=78;
  game.cities.forEach((c,i)=>{
   if(!Array.isArray(c.buildings))c.buildings=[];
   if(!c.region)c.region=region(c,i);
   seedCity(c,i);
   const d=region(c,i);
   Object.keys(d).forEach(k=>{if(c.region[k]===undefined)c.region[k]=d[k];});
   if(!c.region.stock)c.region.stock={};
   Object.keys(d.stock).forEach(k=>{if(c.region.stock[k]===undefined)c.region.stock[k]=d.stock[k];});
   if(!c.region.ai)c.region.ai={};
   Object.keys(d.ai).forEach(k=>{if(c.region.ai[k]===undefined)c.region.ai[k]=d.ai[k];});
   c.region.neighbors=d.neighbors.slice();
   c.region.x=d.x;c.region.y=d.y;
   if(!["road","rail","sea"].includes(c.region.mode))c.region.mode=d.mode;
   if(typeof c.region.specialty!=="string"||!c.region.specialty)c.region.specialty=d.specialty;
   if(!Array.isArray(c.region.routes))c.region.routes=[];
   c.region.treasury=Math.max(0,num(c.region.treasury,d.treasury));
   c.region.stability=clamp(num(c.region.stability,70),0,100);
   c.region.relation=clamp(num(c.region.relation,25),-100,100);
  });
  game.regional.routes=game.regional.routes.filter(r=>r&&Number.isInteger(r.from)&&r.from>=0&&r.from<11&&Number.isInteger(r.to)&&r.to>=0&&r.to<11&&r.from!==r.to&&["road","rail","sea"].includes(r.mode));
  game.regional.routes.forEach((r,i)=>{
   if(!r.id)r.id="R"+(i+1);
   if(!["active","suspended"].includes(r.status))r.status="active";
   if(!Number.isFinite(Number(r.capacity)))r.capacity=r.mode==="sea"?24:r.mode==="rail"?18:10;
   if(!Number.isFinite(Number(r.progress)))r.progress=0;
   if(!Number.isFinite(Number(r.shipments)))r.shipments=0;
   if(!Number.isFinite(Number(r.revenue)))r.revenue=0;
  });
  return true;
 }
 function log(s){
  game.regional.history.unshift({day:game.day,message:String(s).slice(0,180)});
  game.regional.history=game.regional.history.slice(0,30);
 }
 function adjacent(a,b){return !!game.cities[a].region.neighbors.includes(b);}
 function routeBetween(a,b){return game.regional.routes.find(r=>(r.from===a&&r.to===b)||(r.from===b&&r.to===a));}
 function createRoute(from,to,mode){
  ensure();
  if(!Number.isInteger(from)||!Number.isInteger(to)||from<0||from>=11||to<0||to>=11||from===to)return {ok:false,reason:"Chagua miji halali."};
  if(!adjacent(from,to))return {ok:false,reason:"Miji hii haina mpaka wa moja kwa moja."};
  if(routeBetween(from,to))return {ok:false,reason:"Njia tayari ipo."};
  if(!game.cities[from].owned)return {ok:false,reason:"Lazima umiliki mji wa kuanzia."};
  const target=game.cities[to];
  if(!target.owned&&target.region.relation<5)return {ok:false,reason:"Ongeza uhusiano wa kidiplomasia kwanza."};
  const selected=mode||game.cities[from].region.mode;
  if(!["road","rail","sea"].includes(selected))return {ok:false,reason:"Aina ya njia si sahihi."};
  if(selected==="sea"&&(!["Coast","River","Island"].includes(target.biome)||!["Coast","River","Island"].includes(game.cities[from].biome)))return {ok:false,reason:"Usafiri wa baharini unahitaji miji yenye ufikiaji wa maji."};
  const cost=selected==="sea"?900:selected==="rail"?700:450;
  if(game.cash<cost)return {ok:false,reason:"Fedha hazitoshi. Gharama: $"+cost};
  game.cash-=cost;
  const route={id:"R"+(game.regional.routes.length+1),from:from,to:to,mode:selected,status:"active",progress:0,capacity:selected==="sea"?24:selected==="rail"?18:10,shipments:0,revenue:0};
  game.regional.routes.push(route);
  game.cities[from].region.routes.push(route.id);
  target.region.routes.push(route.id);
  log("Njia ya "+selected+" imejengwa: "+game.cities[from].name+" ↔ "+target.name);
  save(true);
  return {ok:true,route:route,cost:cost};
 }
 function trade(from,to,good,amount){
  ensure();amount=Math.floor(num(amount));
  if(!Number.isInteger(from)||!Number.isInteger(to)||from<0||from>=11||to<0||to>=11||from===to)return {ok:false,reason:"Chagua miji halali."};
  const route=routeBetween(from,to);
  if(!route||route.status!=="active")return {ok:false,reason:"Jenga kwanza njia ya usafiri inayofanya kazi."};
  if(!GOODS.includes(good)||amount<1||amount>500)return {ok:false,reason:"Bidhaa au kiasi si sahihi."};
  const a=game.cities[from],b=game.cities[to];
  if(a.owned===b.owned)return {ok:false,reason:"Chagua mji mmoja wako na mji mmoja wa AI."};
  const seller=a,buyer=b;
  const sellerIndex=from,buyerIndex=to;
  const pending=game.regional.shipments.filter(s=>s.routeId===route.id).reduce((sum,s)=>sum+num(s.amount),0);
  if(amount+pending>route.capacity)return {ok:false,reason:"Uwezo wa njia umejaa. Nafasi iliyobaki: "+Math.max(0,route.capacity-pending)};
  const available=seller.owned?num(game.stock[good])+num(seller.region.stock[good]):num(seller.region.stock[good]);
  if(available<amount)return {ok:false,reason:"Hifadhi haitoshi. Inapatikana: "+Math.floor(available)};
  const total=Math.ceil(amount*PRICES[good]*clamp(1.15-buyer.region.relation/250,.65,1.3));
  if(buyer.owned?game.cash<total:buyer.region.treasury<total)return {ok:false,reason:"Hazina ya mji mnunuzi haitoshi kulipia mzigo."};
  if(seller.owned){
   if(num(game.stock[good])>=amount)game.stock[good]-=amount;
   else{const left=amount-num(game.stock[good]);game.stock[good]=0;seller.region.stock[good]-=left;}
  }else seller.region.stock[good]-=amount;
  if(buyer.owned)game.cash-=total;else buyer.region.treasury-=total;
  const eta=route.mode==="sea"?8:route.mode==="rail"?5:3;
  game.regional.shipments.push({id:"S"+(game.regional.shipments.length+1)+"-"+game.day,routeId:route.id,from:sellerIndex,to:buyerIndex,good:good,amount:amount,value:total,remaining:eta,status:"in_transit",sellerOwned:seller.owned,payer:buyer.owned?"player":"ai"});
  route.dispatched=num(route.dispatched)+1;
  log("Mzigo wa "+amount+" "+good+" umeondoka "+seller.name+" kuelekea "+buyer.name+". ETA "+eta+" saa.");
  save(true);
  return {ok:true,total:total,amount:amount,good:good,eta:eta,status:"in_transit",seller:seller.name,buyer:buyer.name};
 }
 function simulateAI(){
  game.cities.forEach(c=>{
   const r=c.region,p=Math.max(0,num(c.population));
   if(c.owned){r.income=Math.max(0,num(c.income));r.expenses=c.buildings.length*.025+Object.values(c.army||{}).reduce((s,n)=>s+num(n),0)*.04;r.treasury=Math.max(0,r.treasury+r.income*.02-r.expenses);return;}
   const tradeBonus=r.ai.policy==="trade"?1.35:1;
   const count=types=>c.buildings.filter(b=>types.includes(b.type)).length;
   const foodMade=Math.max(.4,p/34*(r.ai.policy==="balanced"?1:.9))+count(["farm"])*2.5+count(["foodplant"])*1.4;
   const waterMade=Math.max(.6,p/28)+count(["water"])*3;
   const industrial=(.8+c.level*.12)*(r.ai.policy==="industry"?1.8:1);
   const ironMade=count(["ironmine","coppermin"])*1.5+industrial*.12;
   const coalMade=count(["coalmine"])*1.5;
   const steelMade=count(["steelmill"])*.8;
   const fuelMade=.5+count(["refinery"])*4+count(["oilfield"])*1.5+industrial*.15;
   r.stock.food=clamp(num(r.stock.food)+foodMade-p*.022,0,9999);
   r.stock.water=clamp(num(r.stock.water)+waterMade-p*.028,0,9999);
   r.stock.fuel=clamp(num(r.stock.fuel)+fuelMade-p*.0005,0,9999);
   r.stock.iron=clamp(num(r.stock.iron)+ironMade,0,9999);
   r.stock.coal=clamp(num(r.stock.coal)+coalMade,0,9999);
   r.stock.steel=clamp(num(r.stock.steel)+steelMade,0,9999);
   r.stock.timber=clamp(num(r.stock.timber)+count(["forest"])*1.2,0,9999);
   r.stock.electronics=clamp(num(r.stock.electronics)+count(["electronics"])*.4,0,9999);
   r.stock.machinery=clamp(num(r.stock.machinery)+count(["machines"])*.3,0,9999);
   r.stock.copper=clamp(num(r.stock.copper)+count(["coppermin"])*1.2,0,9999);
   r.stock.oil=clamp(num(r.stock.oil)+count(["oilfield"])*1.2,0,9999);
   r.stock.limestone=clamp(num(r.stock.limestone)+count(["quarry"])*1.5,0,9999);
   r.stock.cement=clamp(num(r.stock.cement)+count(["cement"])*1.2,0,9999);
   r.stock.gold=clamp(num(r.stock.gold)+count(["goldmine"])*.3,0,9999);
   r.stock.goods=clamp(num(r.stock.goods)+count(["goods"])*1.2,0,9999);
   r.stock.crops=clamp(num(r.stock.crops)+foodMade*.45,0,9999);
   const tax=p*(.035+c.level*.0015),tradeIncome=r.stock.food>20&&r.stock.water>20?tradeBonus*(8+c.level*1.4):2;
   const wages=p*.012,upkeep=8+c.level*1.8+r.ai.military*.035;
   r.income=tax+tradeIncome;r.expenses=wages+upkeep;
   r.treasury=clamp(r.treasury+r.income-r.expenses,0,10000000);
   const shortage=(r.stock.food<8?1:0)+(r.stock.water<8?1:0)+(r.stock.fuel<4?1:0);
   r.stability=clamp(r.stability+(shortage?-1.1*shortage:.12)-(r.ai.threat>60?.3:0),0,100);
   c.happiness=clamp(num(c.happiness,65)+(shortage?-.18*shortage:.06),5,100);
   c.population=Math.max(50,p+(shortage?-.025:Math.max(.01,p*r.stability/10000)));
   r.ai.military=clamp(r.ai.military+(r.treasury>5000?.025:-.01),10,300);
   r.ai.threat=clamp(r.ai.threat+(r.stability<35?.08:-.04),0,100);
   c.strength=Math.max(15,r.ai.military+num(c.shield)*.6);
  });
  game.regional.worldStability=Math.round(game.cities.reduce((s,c)=>s+c.region.stability,0)/11);
 }
 function simulateAITrade(){
  const water=["Coast","River","Island"];
  const bands={
   food:[120,45],water:[150,65],iron:[45,15],coal:[40,12],
   steel:[25,8],fuel:[45,12],timber:[40,12],crops:[65,20],
   electronics:[15,4],machinery:[10,3],copper:[35,12],oil:[30,10],limestone:[35,12],cement:[20,7],gold:[8,2],goods:[20,7]
  };
  let dispatched=false;
  for(let i=1;i<game.cities.length;i++){
   const a=game.cities[i];
   if(a.owned)continue;
   for(const j of a.region.neighbors){
    if(j<=i)continue;
    const b=game.cities[j];
    if(b.owned||a.region.relation<5||b.region.relation<5)continue;
    let route=routeBetween(i,j);
    const mode=route?route.mode:(water.includes(a.biome)&&water.includes(b.biome)?"sea":"road");
    const capacity=route?route.capacity:12;
    const pending=route?game.regional.shipments.filter(s=>s.routeId===route.id).reduce((sum,s)=>sum+num(s.amount),0):0;
    let deal=null;
    for(const good of GOODS){
     const limits=bands[good],stock=num(a.region.stock[good]),need=num(b.region.stock[good]);
     if(!limits||stock<=limits[0]||need>=limits[1])continue;
     const amount=Math.min(8,Math.floor(stock-limits[0]),capacity-pending);
     if(amount<1)continue;
     const value=Math.ceil(amount*PRICES[good]*clamp(1.05-b.region.relation/300,.7,1.25));
     if(b.region.treasury<value)continue;
     deal={good:good,amount:amount,value:value};
     break;
    }
    if(!deal)continue;
    if(!route){
     const cost=mode==="sea"?650:350;
     if(a.region.treasury<cost)continue;
     a.region.treasury-=cost;
     route={id:"AI-R"+(game.regional.routes.length+1),from:i,to:j,mode:mode,status:"active",owner:"ai",progress:0,capacity:12,shipments:0,revenue:0};
     game.regional.routes.push(route);
     a.region.routes.push(route.id);
     b.region.routes.push(route.id);
     log("AI imeunganisha "+a.name+" na "+b.name+" kwa "+mode+".");
    }
    a.region.stock[deal.good]-=deal.amount;
    b.region.treasury-=deal.value;
    const eta=route.mode==="sea"?8:route.mode==="rail"?5:3;
    game.regional.shipments.push({id:"AI-S"+(game.regional.shipments.length+1)+"-"+game.day,routeId:route.id,from:i,to:j,good:deal.good,amount:deal.amount,value:deal.value,remaining:eta,status:"in_transit",payer:"ai"});
    route.dispatched=num(route.dispatched)+1;
    log("Biashara ya AI: "+a.name+" imetuma "+deal.amount+" "+deal.good+" kwenda "+b.name+".");
    dispatched=true;
   }
  }
  if(dispatched)save(true);
 }
 function regionalTick(){
  if(!ensure())return;
  game.regional.tick++;
  if(game.regional.tick%4!==0)return;
  simulateAI();
  game.regional.routes.forEach(r=>{if(r.status==="active"){r.progress++;if(r.progress>=(r.mode==="sea"?8:r.mode==="rail"?5:3))r.progress=0;}});
  game.regional.shipments.forEach(s=>{s.remaining--;});
  const arrived=game.regional.shipments.filter(s=>s.remaining<=0);
  arrived.forEach(s=>{
   const buyer=game.cities[s.to],route=routeBetween(s.from,s.to);
   if(buyer.owned)game.stock[s.good]=num(game.stock[s.good])+s.amount;else buyer.region.stock[s.good]=num(buyer.region.stock[s.good])+s.amount;
   if(s.sellerOwned)game.cash+=s.value;else game.cities[s.from].region.treasury+=s.value;
   if(!buyer.owned){buyer.region.relation=clamp(buyer.region.relation+Math.min(4,s.amount/30),-100,100);buyer.region.tradeVolume+=s.amount;}
   if(!game.cities[s.from].owned)game.cities[s.from].region.tradeVolume+=s.amount;
   game.regional.totalTrade+=s.amount;
   if(route){route.shipments++;route.revenue+=s.value;}
   log("Mzigo umefika "+buyer.name+": "+s.amount+" "+s.good+". Malipo $"+s.value+" yamepokelewa.");
  });
  game.regional.shipments=game.regional.shipments.filter(s=>s.remaining>0);
  if(arrived.length)save(true);
  if(game.regional.tick%24===0)simulateAITrade();
  if(game.regional.tick%96===0){
   aiExpansion();
   save(true);
   const candidates=game.cities.filter(c=>!c.owned);
   if(candidates.length&&game.day%4===0){
    const c=candidates[game.day% candidates.length],r=c.region;
    if(r.stability<24){r.lastIncident="Machafuko";r.stability=clamp(r.stability-4,0,100);c.strength=Math.max(10,c.strength-3);log("Machafuko yameathiri "+c.name);}
    else if(r.treasury>3500&&r.ai.military>70&&Math.random()<.18){r.lastIncident="Kuimarisha jeshi";r.ai.military=clamp(r.ai.military+5,10,300);log(c.name+" imeongeza bajeti ya ulinzi.");}
   }
   if(game.day%7===0)save(true);
  }
 }
 function esc(s){return String(s).replace(/[&<>"']/g,ch=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[ch]));}
 function mapSVG(){
  let lines="";
  game.cities.forEach((c,i)=>c.region.neighbors.forEach(j=>{if(j>i){const a=c.region,b=game.cities[j].region,r=routeBetween(i,j);lines+='<line x1="'+a.x+'" y1="'+a.y+'" x2="'+b.x+'" y2="'+b.y+'" stroke="'+(r?"#54e0b0":"#557184")+'" stroke-width="'+(r?1.1:.45)+'" stroke-dasharray="'+(r?"0":"1.5 1.5")+'"/>';}}));
  const nodes=game.cities.map(c=>'<g><circle cx="'+c.region.x+'" cy="'+c.region.y+'" r="1.8" fill="'+(c.owned?"#54e0b0":"#e56b65")+'"/><text x="'+(c.region.x+2)+'" y="'+(c.region.y+.8)+'" fill="#eef7ff" font-size="2.6">'+esc(c.name)+'</text></g>').join("");
  return '<svg viewBox="0 0 58 57" role="img" aria-label="Ramani ya miji 11"><rect width="58" height="57" rx="2" fill="#0b2639"/>'+lines+nodes+'</svg>';
 }
 function dashboard(){
  ensure();
  const owned=game.cities.filter(c=>c.owned).length;
  const rows=game.cities.map((c,i)=>{const r=c.region,links=r.neighbors.map(n=>game.cities[n].name).join(", ");
   return '<article class="ih-city-row"><div class="ih-city-top"><b>'+(c.owned?"🟢 ":"🔴 ")+esc(c.name)+'</b><span>'+(c.owned?"INAMILIKIWA":"AI / HURU")+'</span></div>'+
   '<div class="ih-city-meta">'+esc(c.biome)+' · '+esc(r.specialty)+' · Watu '+Math.floor(c.population)+'</div>'+
   '<div class="ih-city-meta">Hazina: $'+Math.floor(r.treasury).toLocaleString()+' · Mapato $'+Math.floor(r.income)+' · Gharama $'+Math.floor(r.expenses)+'</div>'+
   '<div class="ih-city-meta">Utulivu '+Math.round(r.stability)+'% · Uhusiano '+Math.round(r.relation)+' · Jeshi '+Math.floor(c.strength)+'</div>'+
   '<div class="ih-city-meta">Majirani: '+esc(links)+'</div><div class="ih-city-actions">'+
   (c.owned?'<button onclick="visit('+i+')">Ingia mjini</button>':'<button onclick="IHdiplomacy('+i+')">Diplomasia</button><button onclick="IHtradePrompt('+i+')">Biashara</button><button onclick="invade('+i+')">Vamia</button>')+
   (i!==city&&r.neighbors.includes(city)?'<button onclick="IHroutePrompt('+i+')">Jenga njia</button>':'')+'</div></article>';
  }).join("");
  const routes=game.regional.routes.length?game.regional.routes.map(r=>'<div class="ih-route-row">🚚 '+esc(game.cities[r.from].name)+' ↔ '+esc(game.cities[r.to].name)+' · '+r.mode.toUpperCase()+' · safari '+r.shipments+' · mapato $'+Math.floor(r.revenue).toLocaleString()+'</div>').join(""):"<p>Hakuna njia zilizojengwa.</p>";
  const shipments=game.regional.shipments.length?game.regional.shipments.map(s=>'<div class="ih-route-row">📦 '+esc(game.cities[s.from].name)+' → '+esc(game.cities[s.to].name)+' · '+esc(s.good)+' × '+s.amount+' · ETA '+Math.max(0,s.remaining)+' saa</div>').join(""):"<p>Hakuna mizigo safarini.</p>";
  show('<h2>🌐 HIMAYA YA MIKOA 11</h2><p class="gold">Miji '+owned+'/11 · Njia '+game.regional.routes.length+' · Mizigo safarini '+game.regional.shipments.length+' · Biashara '+Math.floor(game.regional.totalTrade)+' · Utulivu '+game.regional.worldStability+'%</p><div class="ih-world-map">'+mapSVG()+'</div><h3>Miji na uchumi wake</h3><div class="ih-city-list">'+rows+'</div><h3>Usafiri na biashara</h3>'+routes+'<h3>Matukio ya kikanda</h3><ul>'+game.regional.history.slice(0,8).map(x=>'<li>Siku '+x.day+': '+esc(x.message)+'</li>').join("")+'</ul><button onclick="save(true);notify(\'Hifadhi imefanywa\')">Hifadhi</button><button onclick="resume()">Funga</button>');
 }
 window.IHdiplomacy=function(i){
  ensure();const c=game.cities[i],r=c.region;
  if(game.cash<350){notify("Unahitaji $350 kwa diplomasia.");return;}
  if(r.relation>=90){notify("Uhusiano tayari ni mzuri.");return;}
  game.cash-=350;r.relation=clamp(r.relation+18,-100,100);r.stability=clamp(r.stability+2,0,100);
  if(r.relation>=55&&!game.regional.diplomacy.treaties.includes(i)){game.regional.diplomacy.treaties.push(i);log("Mkataba wa ushirikiano na "+c.name);}
  else log("Ujumbe wa kidiplomasia umetumwa "+c.name);
  save(true);notify("Uhusiano na "+c.name+": "+Math.round(r.relation));dashboard();
 };
 window.IHroutePrompt=function(to){
  const mode=game.cities[to].region.mode,r=createRoute(city,to,mode);
  notify(r.ok?"Njia imejengwa. Gharama $"+r.cost:r.reason);dashboard();
 };
 window.IHtradePrompt=function(to){
  const direction=prompt("Andika buy kununua kutoka AI au sell kuuza kwa AI:","buy");if(!direction)return;
  const good=prompt("Bidhaa: "+GOODS.join(", "),"food");if(!good)return;
  const amount=Number(prompt("Kiasi (1–500):","20"));
  const r=direction.trim().toLowerCase()==="buy"?trade(to,city,good.trim().toLowerCase(),amount):trade(city,to,good.trim().toLowerCase(),amount);
  notify(r.ok?"Mzigo umetumwa: "+r.amount+" "+r.good+" · utawasili baada ya takriban saa "+r.eta:r.reason);dashboard();
 };
 const style=document.createElement("style");
 style.textContent=".ih-world-map{background:#0b2639;border:1px solid #365a70;border-radius:10px;padding:8px;margin:8px 0}.ih-world-map svg{display:block;width:100%;max-height:270px}.ih-city-list{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:8px}.ih-city-row{background:#122b3c;border:1px solid #365a70;border-radius:9px;padding:9px;min-width:0}.ih-city-top{display:flex;justify-content:space-between;gap:5px;font-size:12px}.ih-city-top span{font-size:9px;color:#9dc4d6}.ih-city-meta{font-size:10px;color:#c0d5e1;margin-top:4px;overflow-wrap:anywhere}.ih-city-actions{display:flex;flex-wrap:wrap;gap:3px;margin-top:6px}.ih-city-actions button{font-size:10px;padding:6px}.ih-route-row{background:#122b3c;border-radius:7px;padding:7px;margin:5px 0;font-size:11px}@media(max-width:520px){.ih-city-list{grid-template-columns:1fr}.ih-world-map svg{max-height:220px}}";
 document.head.appendChild(style);
 function install(){
  if(!ensure())return;
  if(!window.__IHRegionalInstalled){
   const baseTick=window.tick;
   window.tick=function(){baseTick();regionalTick();};
   window.world=dashboard;
   const baseInvade=window.invade;
   if(typeof baseInvade==="function")window.invade=function(i){const previous=game.cities[i].buildings.slice();const wasOwned=game.cities[i].owned;baseInvade(i);if(!wasOwned&&game.cities[i].owned&&previous.length){game.cities[i].buildings=previous;save(true);}};
   window.__IHRegionalInstalled=true;
   log("Mfumo wa kikanda wa miji 11 umeanzishwa.");
   save(true);
   console.log("Iron Horizon regional simulation v1 ready");
  }
 }
 if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",install,{once:true});else install();
 window.IHRegional={ensure:ensure,createRoute:createRoute,trade:trade,simulateAI:simulateAI,dashboard:dashboard,advance:regionalTick,simulateAITrade:simulateAITrade,metadata:META};
})();