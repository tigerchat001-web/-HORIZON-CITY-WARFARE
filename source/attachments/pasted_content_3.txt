from pathlib import Path
from urllib.request import urlopen
import shutil
import zipfile
import subprocess
import hashlib
import json

VERSION = "1.0"
BASE = Path.cwd()
ROOT = BASE / "IronHorizon"
APP = ROOT / "app"
MAIN = APP / "src/main"
ASSETS = MAIN / "assets"
JAVA = MAIN / "java/com/ironhorizon/empire"
RES = MAIN / "res"

ZIP = BASE / "IronHorizon-v1.0-Source.zip"


def write(path, content):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content.strip() + "\n", encoding="utf-8")
    print("Created:", path.relative_to(ROOT))


def download(url, path):
    path.parent.mkdir(parents=True, exist_ok=True)

    print("Downloading:", path.name)

    with urlopen(url, timeout=90) as response:
        data = response.read()

    if not data:
        raise RuntimeError("Empty download: " + url)

    path.write_bytes(data)


print("=" * 55)
print("IRON HORIZON: EMPIRE AT WAR")
print("Standalone Android game project generator")
print("=" * 55)

# =========================================================
# ANDROID PROJECT
# =========================================================

write(ROOT / "settings.gradle", """
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(
        RepositoriesMode.FAIL_ON_PROJECT_REPOS
    )

    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "IronHorizon"
include(":app")
""")

write(ROOT / "build.gradle", """
plugins {
    id 'com.android.application' version '8.8.2' apply false
}
""")

write(ROOT / "gradle.properties", """
org.gradle.jvmargs=-Xmx3072m -Dfile.encoding=UTF-8
android.useAndroidX=true
android.nonTransitiveRClass=true
""")

write(APP / "build.gradle", """
plugins {
    id 'com.android.application'
}

android {
    namespace 'com.ironhorizon.empire'
    compileSdk 35

    defaultConfig {
        applicationId "com.ironhorizon.empire"
        minSdk 26
        targetSdk 35
        versionCode 10
        versionName "1.0-dev"
    }

    buildTypes {
        debug {
            applicationIdSuffix ".debug"
            debuggable true
        }

        release {
            debuggable false
            minifyEnabled false
        }
    }

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
}

dependencies {
    implementation 'androidx.activity:activity:1.10.1'
    implementation 'androidx.webkit:webkit:1.13.0'
}
""")

write(MAIN / "AndroidManifest.xml", """
<?xml version="1.0" encoding="utf-8"?>

<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-feature
        android:glEsVersion="0x00030000"
        android:required="true"/>

    <application
        android:label="Iron Horizon"
        android:theme="@style/GameTheme"
        android:icon="@drawable/game_icon"
        android:hardwareAccelerated="true"
        android:allowBackup="false"
        android:usesCleartextTraffic="false">

        <activity
            android:name=".MainActivity"
            android:screenOrientation="sensorLandscape"
            android:configChanges="orientation|screenSize|screenLayout|smallestScreenSize|keyboardHidden"
            android:exported="true">

            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>

        </activity>
    </application>

</manifest>
""")

write(RES / "values/styles.xml", """
<resources>
    <style name="GameTheme"
        parent="android:style/Theme.Material.NoActionBar">
        <item name="android:windowBackground">#071720</item>
        <item name="android:colorAccent">#54E7CA</item>
        <item name="android:fontFamily">sans</item>
    </style>
</resources>
""")

write(RES / "drawable/game_icon.xml", """
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">

    <path
        android:fillColor="#0C2132"
        android:pathData="M0,0H108V108H0Z"/>

    <path
        android:fillColor="#257467"
        android:pathData="M54,7L97,30L97,76L54,101L11,76L11,30Z"/>

    <path
        android:fillColor="#142C40"
        android:pathData="M54,14L90,34L90,72L54,93L18,72L18,34Z"/>

    <path
        android:fillColor="#E6BA58"
        android:pathData="M27,74V48H39V74H46V28H59V74H66V40H78V74L54,85Z"/>

    <path
        android:fillColor="#68EDCE"
        android:pathData="M29,60H38V64H29ZM48,38H57V42H48ZM48,49H57V53H48ZM68,50H76V54H68Z"/>
</vector>
""")

# =========================================================
# ANDROID APPLICATION HOST
# =========================================================

write(JAVA / "MainActivity.java", r"""
package com.ironhorizon.empire;

import android.annotation.SuppressLint;
import android.graphics.Color;
import android.os.Bundle;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.webkit.WebSettings;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.widget.FrameLayout;

import androidx.activity.ComponentActivity;
import androidx.activity.OnBackPressedCallback;
import androidx.core.graphics.Insets;
import androidx.core.view.ViewCompat;
import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.core.view.WindowInsetsControllerCompat;
import androidx.webkit.WebViewAssetLoader;

public class MainActivity extends ComponentActivity {

    private WebView game;

    private final String gameURL =
        "https://appassets.androidplatform.net/assets/index.html";

    @SuppressLint("SetJavaScriptEnabled")
    @Override
    protected void onCreate(Bundle state) {

        super.onCreate(state);

        WindowCompat.setDecorFitsSystemWindows(
            getWindow(), false
        );

        getWindow().addFlags(
            WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        );

        FrameLayout root = new FrameLayout(this);

        root.setBackgroundColor(Color.rgb(7,23,32));

        game = new WebView(this);

        root.addView(
            game,
            new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        );

        setContentView(root);

        ViewCompat.setOnApplyWindowInsetsListener(
            root,
            (v, insets) -> {
                Insets safe = insets.getInsets(
                    WindowInsetsCompat.Type.displayCutout()
                );

                v.setPadding(
                    safe.left,
                    safe.top,
                    safe.right,
                    safe.bottom
                );

                return insets;
            }
        );

        WebSettings settings = game.getSettings();

        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);

        settings.setAllowFileAccess(false);
        settings.setAllowContentAccess(false);

        settings.setBuiltInZoomControls(false);
        settings.setDisplayZoomControls(false);
        settings.setSupportZoom(false);

        settings.setMixedContentMode(
            WebSettings.MIXED_CONTENT_NEVER_ALLOW
        );

        game.setBackgroundColor(Color.rgb(7,23,32));

        game.setVerticalScrollBarEnabled(false);
        game.setHorizontalScrollBarEnabled(false);

        game.setOverScrollMode(View.OVER_SCROLL_NEVER);

        WebViewAssetLoader loader =
            new WebViewAssetLoader.Builder()
                .addPathHandler(
                    "/assets/",
                    new WebViewAssetLoader
                        .AssetsPathHandler(this)
                )
                .build();

        game.setWebViewClient(new WebViewClient() {

            @Override
            public WebResourceResponse shouldInterceptRequest(
                WebView view,
                WebResourceRequest request
            ) {
                return loader.shouldInterceptRequest(
                    request.getUrl()
                );
            }

            @Override
            public boolean shouldOverrideUrlLoading(
                WebView view,
                WebResourceRequest request
            ) {
                return !gameURL.equals(
                    request.getUrl().toString()
                );
            }
        });

        getOnBackPressedDispatcher().addCallback(
            this,
            new OnBackPressedCallback(true) {

                @Override
                public void handleOnBackPressed() {

                    if (game == null) {
                        finish();
                        return;
                    }

                    game.evaluateJavascript(
                        "window.androidBack ? androidBack() : false",
                        result -> {
                            if (!"true".equals(result)) {
                                finish();
                            }
                        }
                    );
                }
            }
        );

        fullscreen();

        game.loadUrl(gameURL);
    }

    private void fullscreen() {

        WindowInsetsControllerCompat controller =
            WindowCompat.getInsetsController(
                getWindow(),
                getWindow().getDecorView()
            );

        controller.hide(
            WindowInsetsCompat.Type.systemBars()
        );

        controller.setSystemBarsBehavior(
            WindowInsetsControllerCompat
                .BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
        );
    }

    @Override
    protected void onPause() {

        if (game != null) {
            game.evaluateJavascript(
                "window.suspendGame && suspendGame()",
                null
            );

            game.onPause();
        }

        super.onPause();
    }

    @Override
    protected void onResume() {

        super.onResume();

        if (game != null) {
            game.onResume();
        }

        fullscreen();
    }

    @Override
    public void onWindowFocusChanged(boolean focused) {

        super.onWindowFocusChanged(focused);

        if (focused) {
            fullscreen();
        }
    }

    @Override
    protected void onDestroy() {

        if (game != null) {

            game.stopLoading();

            if (game.getParent() instanceof ViewGroup) {
                ((ViewGroup) game.getParent())
                    .removeView(game);
            }

            game.destroy();
            game = null;
        }

        super.onDestroy();
    }
}
""")

# =========================================================
# USER INTERFACE
# =========================================================

write(ASSETS / "index.html", r"""
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">

<meta name="viewport"
content="width=device-width,initial-scale=1,
maximum-scale=1,user-scalable=no,viewport-fit=cover">

<title>Iron Horizon</title>

<style>
*{
 box-sizing:border-box;
 -webkit-tap-highlight-color:transparent;
}

body{
 margin:0;
 overflow:hidden;
 background:#071720;
 color:#e8f2f5;
 font-family:Arial,sans-serif;
 user-select:none;
}

canvas{
 display:block;
 touch-action:none;
}

button{
 color:#e8f6ff;
 font-weight:bold;
 font-size:12px;
 border:1px solid #3b5c70;
 border-radius:9px;
 padding:10px 12px;
 background:linear-gradient(#29475c,#142c3e);
 cursor:pointer;
 flex:none;
 touch-action:manipulation;
}

button:active{
 transform:scale(.96);
}

button.active{
 color:#a0ffe7;
 background:#13594c;
 border-color:#52e9bf;
}

button:disabled{
 opacity:.4;
}

.panel{
 background:#0a1c2deb;
 border:1px solid #35566b;
 box-shadow:0 6px 24px #0005;
 border-radius:13px;
}

#top{
 position:fixed;
 top:8px;
 left:8px;
 width:min(610px,77vw);
 padding:9px;
 z-index:5;
}

#brand{
 display:flex;
 justify-content:space-between;
 align-items:center;
 color:#6ceac9;
 font-weight:900;
 font-size:15px;
 letter-spacing:1.5px;
}

#brand button{
 padding:5px 9px;
}

#resources{
 display:flex;
 justify-content:space-between;
 gap:8px;
 margin-top:8px;
 overflow:auto;
 scrollbar-width:none;
 white-space:nowrap;
 font-size:13px;
}

#status{
 display:flex;
 justify-content:space-between;
 gap:8px;
 font-size:11px;
 color:#acc9d8;
 margin-top:7px;
 overflow:auto;
 white-space:nowrap;
 scrollbar-width:none;
}

#dock{
 position:fixed;
 bottom:6px;
 left:50%;
 transform:translateX(-50%);
 width:min(920px,92vw);
 padding:7px;
 z-index:6;
}

#tabs,#actions{
 display:flex;
 gap:6px;
 overflow-x:auto;
 scrollbar-width:none;
}

#tabs button{
 padding:8px 12px;
 flex:1 0 auto;
}

#actions{
 margin-top:7px;
 min-height:61px;
}

#actions button{
 min-width:92px;
 font-size:11px;
 line-height:1.5;
 padding:5px 9px;
}

small{
 color:#e8c477;
 font-size:10px;
}

.icon{
 font-size:21px;
}

#hint{
 text-align:center;
 font-size:11px;
 margin-bottom:6px;
 color:#a9c9d8;
}

#map{
 position:fixed;
 top:8px;
 right:8px;
 width:min(135px,18vw);
 height:min(135px,18vw);
 border:2px solid #6a8b9d;
 border-radius:12px;
 z-index:4;
}

#tools{
 position:fixed;
 right:8px;
 top:min(155px,21vw);
 display:grid;
 gap:5px;
 z-index:5;
}

#tools button{
 font-size:17px;
 width:38px;
 height:38px;
 padding:0;
 background:#122b3ceb;
}

#toast{
 position:fixed;
 top:32%;
 left:50%;
 transform:translateX(-50%);
 border:1px solid #52dfbc;
 background:#102738f5;
 padding:13px 20px;
 border-radius:12px;
 opacity:0;
 z-index:30;
 pointer-events:none;
 transition:opacity .2s;
 text-align:center;
}

#modal{
 position:fixed;
 inset:0;
 display:none;
 align-items:center;
 justify-content:center;
 background:#020c17b8;
 z-index:20;
 padding:15px;
}

#window{
 width:min(520px,96vw);
 max-height:93vh;
 overflow:auto;
 padding:22px;
 line-height:1.55;
 font-size:14px;
}

#window h1,#window h2{
 margin-top:0;
 color:#66edca;
}

#window button{
 margin:4px;
}

.gold{
 color:#edc771;
}

.good{
 color:#68e8a3;
}

.bad{
 color:#ff7e77;
}

.row{
 display:flex;
 justify-content:space-between;
 gap:8px;
 border-bottom:1px solid #294458;
 padding:6px 0;
}

.mission{
 display:block;
 width:96%;
 text-align:left;
 padding:13px;
}

@media(max-height:500px){

 #top{
  padding:6px;
  top:4px;
 }

 #brand{
  font-size:12px;
 }

 #resources{
  font-size:11px;
  margin-top:5px;
 }

 #status{
  font-size:10px;
  margin-top:4px;
 }

 #map{
  width:87px;
  height:87px;
 }

 #tools{
  top:100px;
  gap:3px;
 }

 #tools button{
  width:32px;
  height:32px;
  font-size:15px;
 }

 #dock{
  padding:5px;
  bottom:3px;
  width:88vw;
 }

 #hint{
  font-size:10px;
  margin-bottom:3px;
 }

 #tabs button{
  padding:6px 9px;
  font-size:11px;
 }

 #actions{
  min-height:49px;
  margin-top:5px;
 }

 #actions button{
  min-width:80px;
  padding:3px 7px;
 }

 .icon{
  font-size:17px;
 }

 #window{
  padding:15px;
 }
}
</style>
</head>

<body>

<div id="top" class="panel">

 <div id="brand">
  <span>◆ IRON HORIZON</span>

  <div>
   <button onclick="changeSpeed()" id="speed">1×</button>
   <button onclick="dashboard()">📊</button>
   <button onclick="menu()">☰</button>
  </div>
 </div>

 <div id="resources"></div>
 <div id="status"></div>

</div>

<canvas id="map" width="200" height="200"></canvas>

<div id="tools">
 <button onclick="zoom(.8)">＋</button>
 <button onclick="zoom(1.25)">−</button>
 <button onclick="rotateCamera()">↻</button>
 <button onclick="focusBase(0)">⌂</button>
 <button onclick="focusBase(1)">🎯</button>
</div>

<div id="dock" class="panel">
 <div id="hint"></div>
 <div id="tabs"></div>
 <div id="actions"></div>
</div>

<div id="toast"></div>

<div id="modal">
 <div id="window" class="panel"></div>
</div>

<script src="three.min.js"></script>
<script src="game.js"></script>

</body>
</html>
""")

# =========================================================
# COMPLETE GAME LOGIC
# =========================================================

write(ASSETS / "game.js", r"""
"use strict";

const $ = id => document.getElementById(id);
const clamp = (v,a,b) => Math.max(a,Math.min(b,v));
const distance = (a,b) => Math.hypot(a.x-b.x,a.z-b.z);

const N = 28;

const SAVE = "iron-horizon-v1-save";
const PROFILE = "iron-horizon-v1-profile";

const missions = [
 {
  name:"Emerald Coast",
  difficulty:1,
  credits:3200,
  steel:310,
  wave:145
 },
 {
  name:"Iron Archipelago",
  difficulty:1.22,
  credits:2900,
  steel:275,
  wave:120
 },
 {
  name:"The Last Dominion",
  difficulty:1.48,
  credits:2700,
  steel:250,
  wave:100
 }
];

const B = {
 hq:["Headquarters","🏛️",0,0,2800,0],
 road:["Road","🛣️",12,0,140,0],
 home:["Homes","🏘️",140,5,350,3],
 apartment:["Apartments","🏢",360,20,600,7],
 market:["Market","🏬",300,12,450,5],
 plant:["Power","⚡",340,25,700,0],
 solar:["Solar","☀️",480,25,480,0],
 water:["Water","💧",240,15,450,3],
 farm:["Farm","🌾",220,10,350,2],
 factory:["Steel Mill","🏭",420,20,650,8],
 refinery:["Refinery","🛢️",520,38,720,8],
 park:["Park","🌳",150,4,220,0],
 hospital:["Hospital","🏥",380,25,550,6],
 lab:["Laboratory","🔬",550,40,600,8],
 barracks:["Barracks","⛺",350,25,750,5],
 garage:["Tank Works","🏗️",620,50,850,10],
 airfield:["Airfield","🚁",760,60,900,12],
 turret:["Defense","🗼",310,30,650,4],
 aa:["Air Defense","📡",390,35,650,5]
};

// name, icon, price, steel, hp, damage, range,
// movement speed, reload, training, capacity, building

const U = {
 infantry:[
  "Infantry","🪖",90,4,105,14,2.7,1.35,.8,4,1,"barracks"
 ],
 tank:[
  "Tank","🛡️",310,34,420,50,3.5,.85,1.55,9,3,"garage"
 ],
 artillery:[
  "Artillery","🚀",430,45,200,85,5.6,.65,3,12,3,"garage"
 ],
 helicopter:[
  "Helicopter","🚁",540,55,250,35,3.8,1.8,1.1,13,4,"airfield"
 ],
 engineer:[
  "Engineer","🔧",150,10,125,8,2.2,1.15,1.1,6,1,"barracks"
 ]
};

let buildings=[];
let units=[];
let shots=[];
let effects=[];
let trees=new Map();

let game=null;
let stats={};
let selected=new Set();

let tab="City";
let mode=null;

let paused=true;
let finished=false;
let speed=1;
let uid=1;

let revision=0;
let frameTime=performance.now();
let hudTime=0;
let saveTime=0;
let calcTime=0;

let notifyTimer;
let audio=null;
let soundEnabled=true;

let unlocked=1;

try{
 unlocked=clamp(Number(localStorage.getItem(PROFILE))||1,1,3);
}catch(e){}

// ====================================================
// GRAPHICS ENGINE
// ====================================================

const scene=new THREE.Scene();

scene.background=new THREE.Color(0x9ccdde);
scene.fog=new THREE.Fog(0x9ccdde,55,110);

const camera=new THREE.OrthographicCamera(
 -10,10,10,-10,.1,180
);

const renderer=new THREE.WebGLRenderer({
 antialias:true,
 powerPreference:"high-performance"
});

renderer.setPixelRatio(Math.min(devicePixelRatio,1.35));
renderer.setSize(innerWidth,innerHeight);

renderer.outputColorSpace=THREE.SRGBColorSpace;

document.body.prepend(renderer.domElement);

const ambient=new THREE.HemisphereLight(
 0xe3f8ff,0x72884e,2.1
);

const sun=new THREE.DirectionalLight(0xffe8b8,2.4);

sun.position.set(-12,28,16);

scene.add(ambient,sun);

const center=new THREE.Vector3(7,0,20);

let view=16;
let angle=.4;

function cameraUpdate(){
 const aspect=innerWidth/innerHeight;

 camera.left=-view*aspect/2;
 camera.right=view*aspect/2;
 camera.top=view/2;
 camera.bottom=-view/2;

 camera.position.set(
  center.x+Math.sin(angle)*34,
  38,
  center.z+Math.cos(angle)*34
 );

 camera.lookAt(center);
 camera.updateProjectionMatrix();
 camera.updateMatrixWorld();
}

function zoom(n){
 view=clamp(view*n,7,40);
 cameraUpdate();
}

function rotateCamera(){
 angle+=Math.PI/2;
 cameraUpdate();
}

function focusBase(team){
 const h=base(team);

 if(!h)return;

 center.set(h.x,0,h.z);
 cameraUpdate();
}

addEventListener("resize",()=>{
 renderer.setSize(innerWidth,innerHeight);
 cameraUpdate();
});

cameraUpdate();

const cube=new THREE.BoxGeometry(1,1,1);

const cylinderGeometry=
 new THREE.CylinderGeometry(1,1,1,10);

const sphereGeometry=
 new THREE.SphereGeometry(1,8,6);

const coneGeometry=
 new THREE.ConeGeometry(1,1,7);

const materials=new Map();

function material(c){
 if(!materials.has(c)){
  materials.set(c,new THREE.MeshStandardMaterial({
   color:c,
   roughness:.85
  }));
 }

 return materials.get(c);
}

function group(x=0,y=0,z=0){
 const g=new THREE.Group();

 g.position.set(x,y,z);

 scene.add(g);

 return g;
}

function part(g,geometry,c,x,y,z,w,h,d){
 const m=new THREE.Mesh(geometry,material(c));

 m.position.set(x,y,z);
 m.scale.set(w,h,d);

 g.add(m);

 return m;
}

function box(g,c,x,y,z,w,h,d){
 return part(g,cube,c,x,y,z,w,h,d);
}

function cyl(g,c,x,y,z,r,h){
 return part(g,cylinderGeometry,c,x,y,z,r,h,r);
}

function ball(g,c,x,y,z,r){
 return part(g,sphereGeometry,c,x,y,z,r,r,r);
}

const ocean=box(
 scene,0x247fa5,13,-.34,13,130,.42,130
);

let terrain=null;
let grid=null;

function inside(x,z){
 return x>=0&&z>=0&&x<N&&z<N;
}

function water(x,z){
 const level=game?.mission||0;

 if(!inside(x,z))return true;

 if(x<1.4+Math.sin(z*.6)*.7)return true;

 if(x>25&&z>22)return true;

 if(level===1){
  return Math.hypot(x-14,z-14)<3.35||
   Math.hypot(x-22,z-20)<2.5;
 }

 if(level===2){
  return (
   x>=13&&x<=14&&
   z>2&&z<25&&
   !(z>=7&&z<=9)&&
   !(z>=17&&z<=19)
  );
 }

 return false;
}

function generateMap(){
 if(terrain){
  scene.remove(terrain);
  terrain.dispose();
  terrain.material.dispose();
 }

 if(grid){
  scene.remove(grid);
  grid.geometry.dispose();
  grid.material.dispose();
 }

 for(const t of trees.values())scene.remove(t);

 trees.clear();

 const entries=[];

 let seed=2958+(game?.mission||0)*325;

 function random(){
  seed=(1664525*seed+1013904223)>>>0;
  return seed/4294967296;
 }

 for(let x=0;x<N;x++){
  for(let z=0;z<N;z++){
   if(water(x,z))continue;

   const coast=water(x-1,z)||water(x+1,z)||
    water(x,z+1)||water(x,z-1);

   const shades=[
    0x76a965,
    0x7bad68,
    0x82b16c,
    0x79a663
   ];

   const color=coast?0xd4c592:
    shades[Math.floor(random()*shades.length)];

   const matrix=new THREE.Matrix4();

   matrix.makeScale(.997,.28,.997);

   matrix.setPosition(x,-.13,z);

   entries.push({matrix,color});

   if(!coast&&random()<.085){
    const t=group(x,.02,z);

    cyl(t,0x755334,0,.17,0,.05,.35);

    part(
     t,coneGeometry,0x29794c,
     0,.52,0,.28,.72,.28
    );

    part(
     t,coneGeometry,0x41995a,
     0,.78,0,.2,.44,.2
    );

    trees.set(x+","+z,t);
   }
  }
 }

 terrain=new THREE.InstancedMesh(
  cube,
  new THREE.MeshStandardMaterial({roughness:1}),
  entries.length
 );

 entries.forEach((e,i)=>{
  terrain.setMatrixAt(i,e.matrix);
  terrain.setColorAt(i,new THREE.Color(e.color));
 });

 scene.add(terrain);

 grid=new THREE.GridHelper(
  N,N,0x416e47,0x416e47
 );

 grid.position.set(13.5,.025,13.5);
 grid.material.transparent=true;
 grid.material.opacity=.22;

 scene.add(grid);
}

// ====================================================
// OBJECT MODELS
// ====================================================

function buildingAt(x,z){
 return buildings.find(
  b=>b.x===x&&b.z===z&&b.hp>0
 );
}

function base(team){
 return buildings.find(
  b=>b.team===team&&b.type==="hq"&&b.hp>0
 );
}

function buildingModel(b){
 const g=group(b.x,.025,b.z);

 const team=b.team?0xd95043:0x298bc8;
 const cement=0xc4cdd0;

 if(b.type==="road"){
  box(g,0x525e63,0,.03,0,1,.055,1);
  box(g,0xe2d89d,0,.062,0,.08,.01,.32);
  return g;
 }

 box(g,0x8c9c9c,0,.07,0,.93,.14,.93);
 box(g,team,0,.15,0,.86,.04,.86);

 function windows(n){
  for(let i=0;i<n;i++){
   let y=.35+i*.25;

   box(g,0x7bcce0,0,y,.36,.55,.11,.018);
   box(g,0x7bcce0,.36,y,0,.018,.11,.55);
  }
 }

 switch(b.type){

 case "hq":
  box(g,0x738a9a,0,.55,0,.8,.8,.8);
  box(g,cement,0,1.18,0,.7,.5,.7);
  windows(4);
  box(g,team,0,1.46,0,.83,.12,.83);
  cyl(g,0xe9edf1,-.2,1.86,0,.024,.82);
  box(g,team,-.02,2.13,0,.38,.23,.04);
  break;

 case "home":
  box(g,0xe1d6bd,0,.42,0,.7,.53,.7);
  windows(1);
  box(g,0xb6563a,0,.74,0,.81,.13,.81);
  box(g,0x984935,0,.85,0,.58,.1,.58);
  break;

 case "apartment":
  box(g,cement,0,1.08,0,.7,1.85,.7);
  windows(7);
  box(g,team,0,2.05,0,.78,.11,.78);
  break;

 case "market":
  box(g,0xe5d7ad,0,.5,0,.7,.7,.7);
  windows(2);
  box(g,0xe1ac3e,0,.92,0,.83,.14,.83);
  break;

 case "hospital":
  box(g,0xf0f2ef,0,.6,0,.7,.85,.7);
  windows(2);
  box(g,0xdc443d,0,1.05,0,.49,.055,.14);
  box(g,0xdc443d,0,1.06,0,.14,.055,.49);
  break;

 case "plant":
 case "factory":
 case "refinery":
  box(
   g,b.type==="factory"?0x9c785c:0x77838a,
   0,.46,0,.78,.6,.78
  );

  for(const x of [-.21,.21]){
   cyl(g,0x95a1a8,x,.94,-.08,.132,.96);
   cyl(g,0xc44c3c,x,1.38,-.08,.14,.13);
  }

  if(b.type==="refinery"){
   cyl(g,0xd4bd84,0,.45,.27,.17,.6);
  }
  break;

 case "solar":
  for(let i=0;i<3;i++){
   const panel=box(
    g,0x224e80,0,.34,-.28+i*.28,
    .84,.06,.22
   );

   panel.rotation.x=-.3;

   cyl(g,0x9daab3,0,.22,-.28+i*.28,.04,.22);
  }
  break;

 case "water":
  for(const x of [-.2,.2]){
   for(const z of [-.2,.2]){
    cyl(g,0x526777,x,.6,z,.035,1);
   }
  }

  cyl(g,0x469dcc,0,1.15,0,.37,.5);

  part(
   g,coneGeometry,0xa1dce3,
   0,1.51,0,.4,.27,.4
  );
  break;

 case "farm":
  box(g,0x946b41,0,.19,0,.9,.08,.9);

  for(let i=0;i<6;i++){
   box(
    g,0x9ec454,
    -.36+.145*i,.28,.12,
    .075,.12,.54
   );
  }

  box(g,0xb14834,0,.37,-.28,.5,.39,.3);
  box(g,0xdac7ad,0,.59,-.28,.57,.07,.36);
  break;

 case "park":
  box(g,0x51974e,0,.18,0,.93,.08,.93);

  for(const x of [-.24,.24]){
   for(const z of [-.24,.24]){
    cyl(g,0x74522e,x,.31,z,.04,.27);
    ball(g,0x38884f,x,.55,z,.19);
   }
  }
  break;

 case "lab":
  cyl(g,0xd3e0e6,0,.55,0,.35,.77);
  ball(g,0x58c1da,0,1,0,.34);
  cyl(g,0xc5d8e2,.24,1.3,0,.02,.83);
  ball(g,team,.24,1.76,0,.055);
  break;

 case "turret":
 case "aa":
  cyl(g,0x41535f,0,.47,0,.34,.62);
  cyl(g,team,0,.81,0,.35,.13);

  b.gun=new THREE.Group();
  b.gun.position.y=.98;

  g.add(b.gun);

  box(b.gun,0x384c55,0,0,0,.44,.22,.4);

  for(const x of b.type==="aa"?[-.12,.12]:[0]){
   const barrel=box(
    b.gun,0x212e33,x,.035,.31,.075,.08,.58
   );

   if(b.type==="aa")barrel.rotation.x=-.4;
  }
  break;

 case "airfield":
  box(g,0x435761,0,.22,0,.87,.12,.87);
  cyl(g,0xc7d1ce,0,.29,0,.32,.025);
  box(g,0x566569,0,.32,0,.32,.025,.065);
  box(g,0x566569,-.13,.32,0,.06,.025,.36);
  box(g,0x566569,.13,.32,0,.06,.025,.36);
  break;

 default:
  box(g,0x617266,0,.44,0,.77,.56,.8);
  box(g,0x405448,0,.78,0,.85,.13,.87);
  box(g,0x27383a,0,.4,.41,.39,.36,.035);

  if(b.type==="garage"){
   box(g,0xeab84a,0,.68,.43,.61,.065,.045);
  }
 }

 g.scale.y=1+(b.level-1)*.12;

 return g;
}

function unitModel(u){
 const g=group(u.x,.08,u.z);

 const color=u.team?0xd55745:0x308bc2;

 if(u.type==="infantry"||u.type==="engineer"){
  cyl(g,color,0,.17,0,.102,.27);

  ball(g,0xd4ab86,0,.34,0,.08);

  cyl(
   g,u.type==="engineer"?0xe8b349:0x344851,
   0,.4,0,.092,.075
  );

  box(g,0x293941,.09,.21,.1,.055,.055,.25);
 }
 else if(u.type==="helicopter"){
  g.position.y=1.5;

  box(g,color,0,.12,0,.34,.29,.65);
  ball(g,0x536f83,0,.13,.27,.16);
  box(g,color,0,.17,-.48,.1,.11,.53);
  box(g,color,0,.27,-.72,.07,.25,.14);

  u.rotor=new THREE.Group();

  g.add(u.rotor);

  box(u.rotor,0x2c353b,0,.36,0,1.15,.025,.055);
  box(u.rotor,0x2c353b,0,.36,0,.055,.025,1.15);
 }
 else{
  box(g,0x26383d,-.17,.11,0,.12,.18,.55);
  box(g,0x26383d,.17,.11,0,.12,.18,.55);
  box(g,color,0,.2,0,.38,.19,.48);
  cyl(g,color,0,.34,0,.17,.13);

  let gun=box(
   g,0x29373a,0,.37,.27,.065,.065,
   u.type==="artillery"?.69:.45
  );

  if(u.type==="artillery"){
   gun.rotation.x=-.3;
   gun.position.y=.45;
  }
 }

 const ring=new THREE.Mesh(
  selectionGeometry,
  selectionMaterial
 );

 ring.rotation.x=-Math.PI/2;
 ring.position.y=.035;
 ring.visible=false;

 g.add(ring);

 u.ring=ring;

 return g;
}

const selectionGeometry=
 new THREE.RingGeometry(.31,.36,20);

const selectionMaterial=
 new THREE.MeshBasicMaterial({
  color:0x67ffb8,
  side:THREE.DoubleSide
 });

// ====================================================
// OBJECT CREATION
// ====================================================

function addBuilding(type,x,z,team=0,saved=null){
 const tree=trees.get(x+","+z);

 if(tree){
  scene.remove(tree);
  trees.delete(x+","+z);
 }

 let hp=B[type][4];

 if(team)hp*=missions[game.mission].difficulty;

 const b={
  id:uid++,
  type,x,z,team,
  hp,
  maxHp:hp,
  level:1,
  cd:0,
  active:true,
  connected:!!team
 };

 if(saved)Object.assign(b,saved);

 b.mesh=buildingModel(b);

 buildings.push(b);

 revision++;

 return b;
}

function spawn(type,x,z,team=0,saved=null){
 const multiplier=team?
  missions[game.mission].difficulty:
  1+game.armor*.18;

 const hp=U[type][4]*multiplier;

 const u={
  id:uid++,
  type,x,z,team,
  hp,
  maxHp:hp,
  cd:0,
  xp:0,
  dest:null,
  assault:!!team,
  route:[],
  routeKey:"",
  repath:0
 };

 if(saved)Object.assign(u,saved);

 u.mesh=unitModel(u);

 units.push(u);

 return u;
}

// ====================================================
// CITY ECONOMY
// ====================================================

const dirs=[[1,0],[-1,0],[0,1],[0,-1]];

function recalculate(){
 const friendly=buildings.filter(b=>!b.team&&b.hp>0);

 for(const b of friendly){
  b.connected=b.type==="hq";
  b.active=false;
 }

 const h=base(0);
 const open=h?[h]:[];

 while(open.length){
  const b=open.shift();

  for(const [dx,dz] of dirs){
   const r=buildingAt(b.x+dx,b.z+dz);

   if(
    r&&!r.team&&
    !r.connected&&r.type==="road"
   ){
    r.connected=true;
    open.push(r);
   }
  }
 }

 for(const b of friendly){
  if(b.type==="hq"||b.type==="road")continue;

  b.connected=dirs.some(([dx,dz])=>{
   const r=buildingAt(b.x+dx,b.z+dz);

   return r&&!r.team&&r.type==="road"&&r.connected;
  });
 }

 let supply=20;
 let demand=0;

 for(const b of friendly){
  if(!b.connected)continue;

  if(b.type==="plant")supply+=48*b.level;
  if(b.type==="solar")supply+=30*b.level;

  demand+=B[b.type][5];
 }

 let remaining=supply;

 let populationCap=0;
 let waterCapacity=100;
 let income=6;

 let food=.5;
 let fuel=.08;
 let steel=.3;

 let pollution=0;
 let services=0;
 let science=0;

 for(const b of friendly){
  if(!b.connected)continue;

  const power=B[b.type][5];

  if(power>remaining)continue;

  remaining-=power;

  b.active=true;

  const n=b.level;

  switch(b.type){
   case "home":
    populationCap+=28*n;
    break;

   case "apartment":
    populationCap+=72*n;
    break;

   case "market":
    income+=7*n;
    break;

   case "water":
    waterCapacity+=155*n;
    break;

   case "farm":
    food+=2.7*n;
    break;

   case "plant":
    pollution+=8*n;
    break;

   case "factory":
    steel+=1.5*n;
    pollution+=12*n;
    break;

   case "refinery":
    fuel+=1.8*n;
    pollution+=16*n;
    break;

   case "park":
    pollution-=10*n;
    services+=5*n;
    break;

   case "hospital":
    services+=7*n;
    break;

   case "lab":
    science+=.65*n;
    break;
  }
 }

 const pop=Math.floor(game.population);

 pollution=clamp(pollution,0,100);

 const happiness=clamp(
  87+Math.min(20,services)
  -pollution*.4
  -Math.max(0,game.tax-10)*3
  -(pop>waterCapacity?22:0)
  -(game.food<=0?30:0)
  -(demand>supply?18:0),
  5,100
 );

 income+=pop*.115;

 income*=game.tax/10;
 income*=.4+happiness*.006;
 income*=1+game.economy*.2;

 stats={
  supply,demand,populationCap,
  water:waterCapacity,
  happiness,pollution,income,
  foodRate:food-pop*.012,
  steelRate:steel*(1+game.economy*.15),
  fuelRate:fuel,
  scienceRate:science,
  capacity:10+Math.floor(pop/5)
 };
}

function operational(type){
 return buildings.some(
  b=>!b.team&&b.type===type&&b.active&&b.hp>0
 );
}

function armyUsage(){
 return units.filter(u=>!u.team&&u.hp>0)
  .reduce((sum,u)=>sum+U[u.type][10],0)
  +game.queue.reduce((sum,q)=>sum+U[q.type][10],0);
}

function pay(cost,steel){
 if(game.cash<cost||game.steel<steel){
  notify("Insufficient credits or steel");
  return false;
 }

 game.cash-=cost;
 game.steel-=steel;

 return true;
}

function build(type,x,z){
 const d=B[type];

 if(!inside(x,z)||water(x,z)||buildingAt(x,z)){
  notify("Choose an empty land tile");
  return;
 }

 if(units.some(u=>distance(u,{x,z})<.7)){
  notify("Move military units away first");
  return;
 }

 if(buildings.some(b=>b.team&&distance(b,{x,z})<3)){
  notify("Enemy territory");
  return;
 }

 const connected=dirs.some(([dx,dz])=>{
  const b=buildingAt(x+dx,z+dz);

  return b&&!b.team&&b.connected&&
   (b.type==="road"||
    (b.type==="hq"&&type==="road"));
 });

 if(!connected){
  notify("Connect this tile to your road network");
  return;
 }

 if(!pay(d[2],d[3]))return;

 addBuilding(type,x,z);

 recalculate();

 burst(x,z,0xbde69e,5);
 tone(680,.13);

 if(type!=="road")mode=null;

 renderMenu();
}

let inspected=null;

function inspect(b){
 inspected=b;

 const d=B[b.type];

 show(`
  <h2>${d[1]} ${d[0]}</h2>

  <p>Level ${b.level}</p>

  <p>Health:
   ${Math.ceil(b.hp)} / ${Math.ceil(b.maxHp)}
  </p>

  <p>Status:
   ${b.team?"Enemy":
     b.active?"Operational":
     b.connected?"Insufficient power":"Disconnected"}
  </p>

  ${!b.team?`
   ${b.type!=="road"&&b.type!=="hq"&&b.level<3?
    `<button onclick="upgradeBuilding()">
      Upgrade $${Math.ceil(d[2]*.7)}
    </button>`:""}

   <button onclick="repairBuilding()">Repair</button>

   ${b.type!=="hq"?
    `<button onclick="demolish()">Demolish</button>`:""}
  `:""}

  <button onclick="resume()">Close</button>
 `);
}

function upgradeBuilding(){
 const b=inspected;

 if(!b||b.level>=3)return;

 const d=B[b.type];

 if(!pay(
  Math.ceil(d[2]*.7),
  Math.ceil(d[3]*.6)
 ))return;

 b.level++;

 b.maxHp*=1.35;
 b.hp=b.maxHp;

 b.mesh.scale.y=1+(b.level-1)*.12;

 recalculate();

 resume();

 notify("Structure upgraded to level "+b.level);
}

function repairBuilding(){
 const b=inspected;

 if(!b||b.team)return;

 const cost=Math.ceil((b.maxHp-b.hp)*.2);

 if(!pay(cost,0))return;

 b.hp=b.maxHp;

 resume();
}

function removeObject(o){
 scene.remove(o.mesh);

 if(o.bar)scene.remove(o.bar);

 selected.delete(o);
}

function demolish(){
 const b=inspected;

 if(!b||b.team||b.type==="hq")return;

 game.cash+=B[b.type][2]*.4;
 game.steel+=B[b.type][3]*.3;

 removeObject(b);

 buildings=buildings.filter(o=>o!==b);

 revision++;

 recalculate();
 resume();
}

// ====================================================
// GRID PATHFINDING
// ====================================================

function walkable(x,z){
 if(!inside(x,z)||water(x,z))return false;

 const b=buildingAt(x,z);

 return !b||b.type==="road";
}

function nearestLand(x,z){
 x=clamp(Math.round(x),0,N-1);
 z=clamp(Math.round(z),0,N-1);

 for(let radius=0;radius<N;radius++){
  for(let dx=-radius;dx<=radius;dx++){
   for(let dz=-radius;dz<=radius;dz++){
    if(Math.max(Math.abs(dx),Math.abs(dz))!==radius)
     continue;

    if(walkable(x+dx,z+dz)){
     return{x:x+dx,z:z+dz};
    }
   }
  }
 }

 return null;
}

function pathfind(u,target,range){
 const start=nearestLand(u.x,u.z);

 if(!start)return [];

 const goal=range>0?target:nearestLand(target.x,target.z);

 if(!goal)return [];

 const key=(x,z)=>x+z*N;

 const costs=new Map();
 const parent=new Map();
 const closed=new Set();

 const first=key(start.x,start.z);

 costs.set(first,0);

 const open=[{
  x:start.x,z:start.z,
  id:first,g:0,f:0
 }];

 while(open.length){
  let best=0;

  for(let i=1;i<open.length;i++){
   if(open[i].f<open[best].f)best=i;
  }

  const node=open.splice(best,1)[0];

  if(closed.has(node.id))continue;

  closed.add(node.id);

  if(distance(node,goal)<=range+.001){
   const result=[];

   let id=node.id;

   while(id!==first){
    result.push({
     x:id%N,
     z:Math.floor(id/N)
    });

    id=parent.get(id);
   }

   result.reverse();

   if(distance(u,start)>.1)result.unshift(start);

   return result;
  }

  for(const [dx,dz] of dirs){
   const x=node.x+dx;
   const z=node.z+dz;

   if(!walkable(x,z))continue;

   const id=key(x,z);

   if(closed.has(id))continue;

   const cost=node.g+
    (buildingAt(x,z)?.type==="road"?.75:1);

   if(cost>=(costs.get(id)??Infinity))continue;

   costs.set(id,cost);
   parent.set(id,node.id);

   const heuristic=Math.max(
    0,
    Math.hypot(goal.x-x,goal.z-z)-range
   )*.75;

   open.push({x,z,id,g:cost,f:cost+heuristic});
  }
 }

 return [];
}

function moveUnit(u,target,dt,range=0){
 const air=u.type==="helicopter";

 const key=[
  Math.round(target.x),
  Math.round(target.z),
  range,revision
 ].join(":");

 u.repath-=dt;

 if(
  u.routeKey!==key||
  (!u.route.length&&u.repath<=0)
 ){
  u.route=air?
   [{x:target.x,z:target.z}]:
   pathfind(u,target,range);

  u.routeKey=key;
  u.repath=1.6;
 }

 if(distance(u,target)<=range+.06){
  if(!range)u.dest=null;
  return;
 }

 if(!u.route.length)return;

 const p=u.route[0];

 const dx=p.x-u.x;
 const dz=p.z-u.z;

 const len=Math.hypot(dx,dz);

 if(len<.04){
  u.x=p.x;
  u.z=p.z;

  u.route.shift();

  if(!u.route.length&&!range)u.dest=null;

  return;
 }

 let velocity=U[u.type][7];

 if(!air&&buildingAt(
  Math.round(u.x),Math.round(u.z)
 )?.type==="road"){
  velocity*=1.25;
 }

 if(!u.team&&!["infantry","engineer"].includes(u.type)){
  if(game.fuel>0){
   game.fuel=Math.max(
    0,game.fuel-dt*(air?.18:.07)
   );
  }else{
   velocity*=.35;
  }
 }

 const step=Math.min(len,velocity*dt);

 u.x+=dx/len*step;
 u.z+=dz/len*step;

 u.mesh.rotation.y=Math.atan2(dx,dz);

 u.mesh.position.set(u.x,air?1.5:.08,u.z);
}

// ====================================================
// MILITARY PRODUCTION
// ====================================================

function train(type){
 const d=U[type];

 if(!operational(d[11])){
  notify("Requires operational "+B[d[11]][0]);
  return;
 }

 if(
  type==="artillery"&&!operational("lab")
 ){
  notify("A laboratory is required");
  return;
 }

 if(armyUsage()+d[10]>stats.capacity){
  notify("Army capacity reached. Expand housing.");
  return;
 }

 if(game.queue.length>=12){
  notify("Production queue full");
  return;
 }

 if(!pay(d[2],d[3]))return;

 game.queue.push({
  type,
  time:d[9]
 });

 tone(560,.1);

 notify(d[0]+" queued");
}

function updateQueue(dt){
 if(!game.queue.length)return;

 const q=game.queue[0];

 const building=buildings.find(
  b=>!b.team&&b.active&&
  b.type===U[q.type][11]
 );

 if(!building)return;

 q.time-=dt;

 if(q.time<=0){
  const p=nearestLand(
   building.x,building.z+1
  );

  if(!p)return;

  spawn(q.type,p.x,p.z);

  game.queue.shift();

  notify(U[q.type][0]+" deployed");
 }
}

function troops(){
 const available=units.filter(
  u=>!u.team&&u.hp>0
 );

 return selected.size?
  available.filter(u=>selected.has(u)):
  available;
}

function selectAll(){
 selected=new Set(
  units.filter(u=>!u.team&&u.hp>0)
 );

 notify(selected.size+" units selected");
}

function command(x,z){
 const list=troops();

 const columns=Math.max(
  1,
  Math.ceil(Math.sqrt(list.length))
 );

 list.forEach((u,i)=>{
  const tx=clamp(
   x+(i%columns)-Math.floor(columns/2),
   0,N-1
  );

  const tz=clamp(
   z+Math.floor(i/columns),
   0,N-1
  );

  const p=u.type==="helicopter"?
   {x:tx,z:tz}:nearestLand(tx,tz);

  if(!p)return;

  u.dest=p;
  u.assault=false;
  u.routeKey="";
 });

 mode=null;

 renderMenu();

 notify("Formation moving");
}

function attack(){
 for(const u of troops()){
  u.assault=true;
  u.dest=null;
  u.routeKey="";
 }

 mode=null;

 notify("Assault order issued");
}

function defend(){
 const h=base(0);

 if(h)command(h.x,h.z+2);
}

// ====================================================
// COMBAT
// ====================================================

function targetFor(a,range,buildingsAllowed=true){
 let best=null;
 let min=range;

 for(const u of units){
  if(u.team===a.team||u.hp<=0)continue;

  if(a.type==="aa"&&u.type!=="helicopter")
   continue;

  if(
   u.type==="helicopter"&&
   ["tank","artillery","turret"].includes(a.type)
  )continue;

  const d=distance(a,u);

  if(d<min){
   min=d;
   best=u;
  }
 }

 if(best||!buildingsAllowed)return best;

 for(const b of buildings){
  if(
   b.team===a.team||
   b.hp<=0||
   b.type==="road"
  )continue;

  const d=distance(a,b);

  if(d<min){
   min=d;
   best=b;
  }
 }

 return best;
}

function burst(x,z,color,count=8){
 for(let i=0;i<count;i++){
  const m=box(
   scene,color,x,.3,z,.09,.09,.09
  );

  effects.push({
   mesh:m,
   vx:(Math.random()-.5)*2.5,
   vy:Math.random()*2.8,
   vz:(Math.random()-.5)*2.5,
   life:.25+Math.random()*.5
  });
 }
}

function shoot(a,b,damage){
 const artillery=a.type==="artillery";

 const start=new THREE.Vector3(
  a.x,
  a.type==="helicopter"?1.7:
  B[a.type]?1:.4,
  a.z
 );

 const mesh=ball(
  scene,
  a.team?0xff684d:0xffdc67,
  start.x,start.y,start.z,
  artillery?.095:.055
 );

 shots.push({
  a,b,start,mesh,
  t:0,damage,artillery,
  duration:Math.max(
   .12,
   distance(a,b)/(artillery?5:11)
  )
 });

 if(artillery||Math.random()<.18){
  tone(artillery?85:155,.09,.018);
 }
}

function hit(o,damage,source){
 if(o.hp<=0)return;

 o.hp-=damage;

 if(o.hp<=0&&source&&source.xp!==undefined){
  source.xp++;

  if(source.xp%3===0&&source.xp<=9){
   source.maxHp*=1.12;
   source.hp=Math.min(
    source.maxHp,
    source.hp+source.maxHp*.25
   );

   if(!source.team)notify("Unit promoted");
  }
 }
}

function updateCombat(dt){
 for(const u of units){
  if(u.hp<=0)continue;

  if(u.rotor)u.rotor.rotation.y+=dt*18;

  u.ring.visible=selected.has(u);

  u.cd-=dt;

  if(u.type==="engineer"){
   const ally=[...units,...buildings].find(
    a=>a!==u&&a.team===u.team&&
    a.hp>0&&a.hp<a.maxHp&&distance(a,u)<2.2
   );

   if(ally){
    ally.hp=Math.min(ally.maxHp,ally.hp+dt*14);
   }
  }

  const d=U[u.type];

  const enemy=targetFor(u,d[6]);

  if(enemy){
   u.mesh.rotation.y=Math.atan2(
    enemy.x-u.x,enemy.z-u.z
   );

   if(u.cd<=0){
    const damage=d[5]*
     (u.team?1:1+game.weapons*.2)*
     (1+Math.min(3,Math.floor(u.xp/3))*.1);

    shoot(u,enemy,damage);

    u.cd=d[8];
   }

   continue;
  }

  if(u.dest){
   moveUnit(u,u.dest,dt);
  }
  else if(u.assault){
   const objective=
    targetFor(u,6.5)||base(1-u.team);

   if(objective){
    moveUnit(
     u,objective,dt,
     Math.max(.9,d[6]-.2)
    );
   }
  }
 }

 for(const b of buildings){
  if(!b.active||b.hp<=0)continue;

  if(b.type==="hospital"&&!b.team){
   for(const u of units){
    if(!u.team&&u.hp>0&&distance(u,b)<3.3){
     u.hp=Math.min(
      u.maxHp,u.hp+dt*8*b.level
     );
    }
   }
  }

  if(!["turret","aa"].includes(b.type))
   continue;

  b.cd-=dt;

  const enemy=targetFor(
   b,b.type==="aa"?6:4.8,false
  );

  if(!enemy)continue;

  b.gun.rotation.y=Math.atan2(
   enemy.x-b.x,enemy.z-b.z
  );

  if(b.cd<=0){
   shoot(
    b,enemy,
    (b.type==="aa"?44:30)*
    b.level*(b.team?1:1+game.weapons*.2)
   );

   b.cd=.8;
  }
 }

 for(let i=shots.length-1;i>=0;i--){
  const p=shots[i];

  p.t+=dt/p.duration;

  const t=Math.min(1,p.t);

  const height=p.b.type==="helicopter"?1.6:.4;

  p.mesh.position.set(
   p.start.x+(p.b.x-p.start.x)*t,
   p.start.y+(height-p.start.y)*t+
    Math.sin(Math.PI*t)*(p.artillery?2:.2),
   p.start.z+(p.b.z-p.start.z)*t
  );

  if(t>=1){
   if(p.b.hp>0){
    hit(p.b,p.damage,p.a);

    if(p.artillery){
     for(const o of [...units,...buildings]){
      if(
       o!==p.b&&o.team!==p.a.team&&
       o.hp>0&&distance(o,p.b)<1.2
      ){
       hit(o,p.damage*.45,p.a);
      }
     }
    }

    burst(
     p.b.x,p.b.z,0xffbd47,
     p.artillery?9:3
    );
   }

   scene.remove(p.mesh);
   shots.splice(i,1);
  }
 }

 for(let i=effects.length-1;i>=0;i--){
  const p=effects[i];

  p.life-=dt;
  p.vy-=5*dt;

  p.mesh.position.x+=p.vx*dt;
  p.mesh.position.y+=p.vy*dt;
  p.mesh.position.z+=p.vz*dt;

  p.mesh.rotation.x+=dt*5;

  if(p.life<=0){
   scene.remove(p.mesh);
   effects.splice(i,1);
  }
 }
}

function cleanup(){
 let changed=false;

 for(const list of [buildings,units]){
  for(let i=list.length-1;i>=0;i--){
   const o=list[i];

   if(o.hp>0)continue;

   if(o.team){
    game.cash+=list===buildings?100:26;
    game.steel+=list===buildings?12:3;
   }

   burst(o.x,o.z,0xff8137,12);

   removeObject(o);

   list.splice(i,1);

   if(list===buildings)changed=true;
  }
 }

 if(changed){
  revision++;
  recalculate();
 }

 if(!base(0))end(false);
 else if(!base(1))end(true);
}

// ====================================================
// ENEMY WAVES
// ====================================================

function invasion(){
 const h=base(1);

 if(!h)return;

 const m=missions[game.mission];

 const count=Math.min(
  18,
  Math.floor(
   (3+game.wave*.8)*m.difficulty
  )
 );

 const livingEnemies=units.filter(u=>u.team).length;

 for(let i=0;i<count&&livingEnemies+i<45;i++){
  let type="infantry";

  if(game.wave>=2&&i%4===0)type="tank";

  if(game.wave>=4&&i%6===0)type="artillery";

  if(game.wave>=5&&i%7===0)type="helicopter";

  const p=nearestLand(
   h.x-2-Math.floor(i/4),
   h.z+1+i%4
  );

  if(p)spawn(type,p.x,p.z,1);
 }

 game.wave++;

 game.waveTime=Math.max(
  48,
  (120-game.wave*4)/m.difficulty
 );

 notify("⚠ Enemy invasion approaching");

 tone(190,.4);
}

// ====================================================
// TECHNOLOGY
// ====================================================

function research(type){
 if(!operational("lab")){
  notify("Build an operational laboratory");
  return;
 }

 const level=game[type];

 if(level>=4){
  notify("Maximum research level");
  return;
 }

 const points=25+level*20;

 if(game.science<points){
  notify("Requires "+points+" research points");
  return;
 }

 if(!pay(350+level*250,20+level*15))return;

 game.science-=points;

 game[type]++;

 if(type==="armor"){
  for(const u of units){
   if(u.team)continue;

   const bonus=U[u.type][4]*.18;

   u.maxHp+=bonus;
   u.hp+=bonus;
  }
 }

 recalculate();

 renderMenu();

 notify("Technology upgraded");
}

// ====================================================
// PERSISTENCE
// ====================================================

function snapshot(o,keys){
 const result={};

 for(const key of keys)result[key]=o[key];

 return result;
}

function save(silent=false){
 if(!game||finished)return;

 const data={
  version:1,
  game,
  buildings:buildings.map(b=>snapshot(b,[
   "type","x","z","team","hp",
   "maxHp","level","cd"
  ])),
  units:units.map(u=>snapshot(u,[
   "type","x","z","team","hp",
   "maxHp","xp","cd","dest","assault"
  ]))
 };

 try{
  localStorage.setItem(SAVE,JSON.stringify(data));

  if(!silent)notify("Campaign saved");
 }
 catch(e){
  notify("Save storage unavailable");
 }
}

function clearWorld(){
 for(const o of [...buildings,...units]){
  removeObject(o);
 }

 for(const p of [...shots,...effects]){
  scene.remove(p.mesh);
 }

 buildings=[];
 units=[];
 shots=[];
 effects=[];

 selected.clear();

 mode=null;
 tab="City";

 finished=false;
 speed=1;

 $("speed").textContent="1×";
}

function load(){
 try{
  const data=JSON.parse(
   localStorage.getItem(SAVE)||"null"
  );

  if(!data||data.version!==1)return false;

  clearWorld();

  game=data.game;

  generateMap();

  for(const b of data.buildings){
   addBuilding(b.type,b.x,b.z,b.team,b);
  }

  for(const u of data.units){
   spawn(u.type,u.x,u.z,u.team,u);
  }

  recalculate();

  focusBase(0);

  renderMenu();

  resume();

  return true;
 }
 catch(e){
  console.warn(e);
  return false;
 }
}

function start(mission){
 if(mission>=unlocked)return;

 clearWorld();

 const m=missions[mission];

 game={
  mission,
  cash:m.credits,
  steel:m.steel,
  food:750,
  fuel:350,
  science:0,
  population:48,
  tax:10,
  economy:0,
  armor:0,
  weapons:0,
  wave:1,
  waveTime:m.wave,
  time:0,
  day:1,
  hour:9,
  queue:[]
 };

 generateMap();

 addBuilding("hq",6,20);

 for(let x=4;x<=11;x++){
  addBuilding("road",x,21);
 }

 for(let z=16;z<=20;z++){
  addBuilding("road",7,z);
 }

 addBuilding("plant",5,20);
 addBuilding("home",5,22);
 addBuilding("home",6,22);
 addBuilding("factory",8,20);
 addBuilding("barracks",9,20);
 addBuilding("farm",9,22);
 addBuilding("turret",7,15);

 spawn("infantry",8,19);
 spawn("infantry",9,19);
 spawn("infantry",10,19);

 addBuilding("hq",21,6,1);

 for(let x=17;x<=24;x++){
  addBuilding("road",x,7,1);
 }

 addBuilding("factory",20,6,1);
 addBuilding("garage",22,6,1);
 addBuilding("barracks",23,6,1);
 addBuilding("plant",21,8,1);
 addBuilding("turret",17,8,1);
 addBuilding("turret",23,8,1);

 if(mission>=1){
  addBuilding("aa",19,8,1);
 }

 if(mission>=2){
  addBuilding("turret",20,9,1);
 }

 for(let i=0;i<5+mission*2;i++){
  const p=nearestLand(
   17+i%6,
   9+Math.floor(i/6)
  );

  if(!p)continue;

  const u=spawn(
   i%5===0?"tank":"infantry",
   p.x,p.z,1
  );

  u.assault=false;
 }

 recalculate();

 focusBase(0);

 renderMenu();
 resume();

 save(true);

 notify("Operation: "+m.name);
}

function end(win){
 if(finished)return;

 finished=true;

 if(win){
  unlocked=Math.min(
   3,
   Math.max(unlocked,game.mission+2)
  );
 }

 try{
  localStorage.removeItem(SAVE);

  localStorage.setItem(
   PROFILE,String(unlocked)
  );
 }catch(e){}

 show(`
  <h1>${win?"🏆 VICTORY":"DEFEAT"}</h1>

  <p>${missions[game.mission].name}</p>

  <p>
   Population: ${Math.floor(game.population)}<br>
   Wave: ${game.wave}<br>
   Time: ${Math.floor(game.time/60)} minutes
  </p>

  <button onclick="campaign()">Campaign</button>

  <button onclick="start(${game.mission})">
   Replay mission
  </button>
 `);
}

// ====================================================
// SIMULATION
// ====================================================

const night=new THREE.Color(0x20334f);

const daylight=new THREE.Color(0x9ccdde);

function simulate(dt){
 if(!game||finished)return;

 game.time+=dt;

 game.cash+=stats.income*dt;

 game.steel=Math.min(
  99999,game.steel+stats.steelRate*dt
 );

 game.food=clamp(
  game.food+stats.foodRate*dt,
  0,99999
 );

 game.fuel=clamp(
  game.fuel+stats.fuelRate*dt,
  0,99999
 );

 game.science+=stats.scienceRate*dt;

 const maximum=Math.min(
  stats.populationCap,
  stats.water
 );

 if(game.population<maximum&&
    game.food>0&&stats.happiness>=40){
  game.population=Math.min(
   maximum,
   game.population+dt*1.8
  );
 }

 if(game.population>maximum||
    game.food<=0||
    stats.happiness<20){

  game.population=Math.max(
   0,
   game.population-dt*.8
  );
 }

 game.hour+=dt*.06;

 if(game.hour>=24){
  game.hour-=24;
  game.day++;
 }

 const light=clamp(
  Math.sin((game.hour-6)/24*Math.PI*2)*.7+.35,
  .12,1
 );

 scene.background.copy(night).lerp(daylight,light);

 scene.fog.color.copy(scene.background);

 ambient.intensity=.85+light*1.25;
 sun.intensity=.3+light*2.1;

 game.waveTime-=dt;

 if(game.waveTime<=0)invasion();

 updateQueue(dt);

 updateCombat(dt);

 cleanup();

 calcTime+=dt;

 if(calcTime>.8){
  calcTime=0;
  recalculate();
 }

 saveTime+=dt;

 if(saveTime>15){
  saveTime=0;
  save(true);
 }
}

// ====================================================
// GAME INTERFACE
// ====================================================

function notify(message){
 $("toast").textContent=message;

 $("toast").style.opacity=1;

 clearTimeout(notifyTimer);

 notifyTimer=setTimeout(()=>{
  $("toast").style.opacity=0;
 },2200);
}

function show(html){
 paused=true;

 $("window").innerHTML=html;
 $("modal").style.display="flex";
}

function resume(){
 if(!game||finished){
  campaign();
  return;
 }

 $("modal").style.display="none";

 paused=false;

 frameTime=performance.now();
}

function changeSpeed(){
 speed=speed===1?2:speed===2?3:1;

 $("speed").textContent=speed+"×";
}

function campaign(){
 let hasSave=false;

 try{
  hasSave=!!localStorage.getItem(SAVE);
 }catch(e){}

 show(`
  <h1>◆ IRON HORIZON</h1>

  <p class="gold">EMPIRE AT WAR</p>

  <p>
   Build your civilization.
   Defend your citizens.
   Capture the enemy headquarters.
  </p>

  ${hasSave?`
   <button class="mission active"
    onclick="if(!load())notify('Save unavailable')">
    ▶ Continue campaign
   </button>
  `:""}

  ${missions.map((m,i)=>`
   <button class="mission"
    ${i>=unlocked?"disabled":""}
    onclick="start(${i})">

    ${i>=unlocked?"🔒":"⚔"}
    ${i+1}. ${m.name}

    <br>

    <small>
     $${m.credits} • ${m.steel} steel
     • ${m.wave}s preparation
    </small>

   </button>
  `).join("")}

  <button onclick="guide()">Commander guide</button>

  <p style="font-size:11px;color:#819daf">
   Offline development edition • 1.0
  </p>
 `);
}

function guide(){
 show(`
  <h2>Commander handbook</h2>

  <p>
   1. Extend roads from your headquarters.<br>
   2. Construct homes and industrial buildings.<br>
   3. Maintain power, food and water supplies.<br>
   4. Build military factories and defensive towers.<br>
   5. Train troops in the Army tab.<br>
   6. Research improved weapons and armor.<br>
   7. Destroy the enemy headquarters.
  </p>

  <p class="gold">Controls</p>

  <p>
   Drag the battlefield to pan.
   Pinch to zoom.
   Tap units to select or deselect them.
   Choose Move, then tap a destination.
   Commands without a selection affect all troops.
   Tap buildings to manage them.
  </p>

  <button onclick="${game&&!finished?"resume()":"campaign()"}">
   Continue
  </button>
 `);
}

function menu(){
 if(!game){
  campaign();
  return;
 }

 show(`
  <h2>◆ Command Center</h2>

  <p class="gold">
   ${missions[game.mission].name}
  </p>

  <button onclick="resume()">▶ Resume</button>
  <button onclick="save()">💾 Save</button>
  <button onclick="dashboard()">📊 City statistics</button>
  <button onclick="guide()">Guide</button>

  <button onclick="soundEnabled=!soundEnabled;menu()">
   Sound: ${soundEnabled?"ON":"OFF"}
  </button>

  <button onclick="save(true);campaign()">
   Campaign map
  </button>

  <p>
   Day ${game.day} •
   ${Math.floor(game.time/60)} minutes played
  </p>
 `);
}

function dashboard(){
 if(!game)return;

 const row=(a,b)=>`
  <div class="row">
   <span>${a}</span>
   <b>${b}</b>
  </div>`;

 show(`
  <h2>🏙 City Administration</h2>

  ${row("Population",
   Math.floor(game.population)+" / "+stats.populationCap)}

  ${row("Happiness",Math.floor(stats.happiness)+"%")}

  ${row("Pollution",stats.pollution+"%")}

  ${row("Water supply",stats.water)}

  ${row("Power",
   stats.demand+" / "+stats.supply)}

  ${row("Tax income","$"+stats.income.toFixed(1)+"/s")}

  ${row("Steel production",
   stats.steelRate.toFixed(2)+"/s")}

  ${row("Net food",
   stats.foodRate.toFixed(2)+"/s")}

  ${row("Fuel production",
   stats.fuelRate.toFixed(2)+"/s")}

  ${row("Research",
   Math.floor(game.science)+" points")}

  <h3>Tax rate: ${game.tax}%</h3>

  <button onclick="changeTax(-1)">− Tax</button>
  <button onclick="changeTax(1)">+ Tax</button>

  <button onclick="resume()">Close</button>
 `);
}

function changeTax(n){
 game.tax=clamp(game.tax+n,1,25);

 recalculate();

 dashboard();
}

function action(icon,label,cost,fn,active=false){
 const button=document.createElement("button");

 button.innerHTML=`
  <span class="icon">${icon}</span>
  <br>${label}
  <br><small>${cost}</small>
 `;

 if(active)button.className="active";

 button.onclick=fn;

 $("actions").appendChild(button);
}

function renderMenu(){
 $("tabs").innerHTML="";
 $("actions").innerHTML="";

 const tabs=[
  "City","Industry","Services",
  "Military","Army","Research"
 ];

 for(const name of tabs){
  const button=document.createElement("button");

  button.textContent=name;

  if(name===tab)button.className="active";

  button.onclick=()=>{
   tab=name;
   mode=null;
   renderMenu();
  };

  $("tabs").appendChild(button);
 }

 const groups={
  City:["road","home","apartment","market","park"],
  Industry:["plant","solar","factory","refinery"],
  Services:["water","farm","hospital","lab"],
  Military:["barracks","garage","airfield","turret","aa"]
 };

 if(groups[tab]){
  for(const type of groups[tab]){
   const d=B[type];

   action(
    d[1],d[0],
    "$"+d[2]+" · ⚙"+d[3],
    ()=>{
     mode=mode===type?null:type;
     renderMenu();
    },
    mode===type
   );
  }
 }

 if(tab==="Army"){
  for(const [type,d] of Object.entries(U)){
   action(
    d[1],d[0],
    "$"+d[2]+" · ⚙"+d[3],
    ()=>train(type)
   );
  }

  action("✓","Select all","All troops",selectAll);

  action("📍","Move","Formation",()=>{
   mode=mode==="move"?null:"move";
   renderMenu();
  },mode==="move");

  action("⚔","Attack","Enemy HQ",attack);

  action("🛡","Defend","Return home",defend);

  action("✕","Clear","Selection",()=>{
   selected.clear();
   mode=null;
   renderMenu();
  });
 }

 if(tab==="Research"&&game){
  for(const [type,label,icon] of [
   ["economy","Economy","📈"],
   ["weapons","Weapons","💥"],
   ["armor","Armor","🛡️"]
  ]){
   const level=game[type];

   action(
    icon,label+" "+level+"/4",
    level>=4?"MAX":
    "$"+(350+level*250)+" · 🔬"+(25+level*20),
    ()=>research(type)
   );
  }
 }
}

function hud(){
 if(!game)return;

 $("resources").innerHTML=`
  <span>💰 ${Math.floor(game.cash)}</span>
  <span>⚙ ${Math.floor(game.steel)}</span>
  <span>👥 ${Math.floor(game.population)}</span>

  <span class="${stats.demand>stats.supply?"bad":"good"}">
   ⚡ ${stats.demand}/${stats.supply}
  </span>

  <span>🍎 ${Math.floor(game.food)}</span>
  <span>🛢 ${Math.floor(game.fuel)}</span>
 `;

 $("status").innerHTML=`
  <span>+$${stats.income.toFixed(1)}/s</span>
  <span>😊 ${Math.floor(stats.happiness)}%</span>
  <span>🪖 ${armyUsage()}/${stats.capacity}</span>
  <span>🔬 ${Math.floor(game.science)}</span>

  <span class="${game.waveTime<20?"bad":""}">
   ⚔ W${game.wave} · ${Math.ceil(game.waveTime)}s
  </span>
 `;

 let hint="Drag · Pinch zoom · Tap buildings or units";

 if(mode==="move"){
  hint="Tap a destination for your troops";
 }
 else if(mode&&B[mode]){
  hint="Build "+B[mode][0]+" beside a connected road";
 }
 else if(game.queue.length){
  const q=game.queue[0];

  hint="Training "+U[q.type][0]+
   " · "+Math.ceil(q.time)+"s"+
   " · Queue "+game.queue.length;
 }
 else if(selected.size){
  hint=selected.size+" military units selected";
 }

 $("hint").textContent=hint;
}

// ====================================================
// HEALTH BARS
// ====================================================

function bars(){
 for(const o of [...buildings,...units]){
  const visible=o.hp<o.maxHp||selected.has(o);

  if(!visible){
   if(o.bar)o.bar.visible=false;
   continue;
  }

  if(!o.bar){
   o.bar=group();

   box(o.bar,0x202b33,0,0,0,.67,.08,.025);

   o.healthBar=box(
    o.bar,
    o.team?0xf05b52:0x54e69b,
    0,0,.02,.62,.055,.02
   );
  }

  const height=B[o.type]?
   (o.type==="hq"||o.type==="apartment"?2.8:1.8):
   o.type==="helicopter"?2.2:.76;

  o.bar.visible=true;

  o.bar.position.set(o.x,height,o.z);

  o.bar.quaternion.copy(camera.quaternion);

  const ratio=clamp(o.hp/o.maxHp,0,1);

  o.healthBar.scale.x=.62*ratio;

  o.healthBar.position.x=-.31*(1-ratio);
 }
}

// ====================================================
// INPUT
// ====================================================

const ray=new THREE.Raycaster();

const plane=new THREE.Plane(
 new THREE.Vector3(0,1,0),0
);

function point(x,y){
 ray.setFromCamera(
  new THREE.Vector2(
   x/innerWidth*2-1,
   -(y/innerHeight)*2+1
  ),
  camera
 );

 const p=new THREE.Vector3();

 ray.ray.intersectPlane(plane,p);

 return p;
}

function tap(x,y){
 if(paused||!game)return;

 const p=point(x,y);

 const gx=Math.round(p.x);
 const gz=Math.round(p.z);

 if(!inside(gx,gz))return;

 if(mode==="move"){
  command(gx,gz);
  return;
 }

 if(mode&&B[mode]){
  build(mode,gx,gz);
  return;
 }

 let chosen=null;
 let radius=26;

 for(const u of units){
  if(u.team)continue;

  const projected=u.mesh.position.clone();

  projected.y+=.25;

  projected.project(camera);

  const sx=(projected.x+1)*innerWidth/2;
  const sy=(1-projected.y)*innerHeight/2;

  const d=Math.hypot(x-sx,y-sy);

  if(d<radius){
   radius=d;
   chosen=u;
  }
 }

 if(chosen){
  if(selected.has(chosen))selected.delete(chosen);
  else selected.add(chosen);

  tab="Army";

  renderMenu();

  return;
 }

 const b=buildingAt(gx,gz);

 if(b)inspect(b);
 else selected.clear();
}

const surface=renderer.domElement;
const pointers=new Map();

let dragged=false;
let startX=0;
let startY=0;
let lastPinch=0;

surface.addEventListener("pointerdown",e=>{
 if(paused)return;

 surface.setPointerCapture(e.pointerId);

 pointers.set(e.pointerId,{
  x:e.clientX,y:e.clientY
 });

 if(pointers.size===1){
  dragged=false;
  startX=e.clientX;
  startY=e.clientY;
 }

 if(pointers.size===2){
  dragged=true;

  const [a,b]=[...pointers.values()];

  lastPinch=Math.hypot(a.x-b.x,a.y-b.y);
 }
});

surface.addEventListener("pointermove",e=>{
 if(paused||!pointers.has(e.pointerId))return;

 const old=pointers.get(e.pointerId);

 pointers.set(e.pointerId,{
  x:e.clientX,y:e.clientY
 });

 if(pointers.size===2){
  const [a,b]=[...pointers.values()];

  const d=Math.hypot(a.x-b.x,a.y-b.y);

  if(d>8&&lastPinch>8)zoom(lastPinch/d);

  lastPinch=d;

  dragged=true;

  return;
 }

 if(Math.hypot(
  e.clientX-startX,
  e.clientY-startY
 )>7)dragged=true;

 if(dragged){
  const a=point(old.x,old.y);
  const b=point(e.clientX,e.clientY);

  center.x=clamp(center.x+a.x-b.x,0,N-1);
  center.z=clamp(center.z+a.z-b.z,0,N-1);

  cameraUpdate();
 }
});

surface.addEventListener("pointerup",e=>{
 if(!pointers.has(e.pointerId))return;

 if(!dragged&&pointers.size===1){
  tap(e.clientX,e.clientY);
 }

 pointers.delete(e.pointerId);
});

surface.addEventListener("pointercancel",e=>{
 pointers.delete(e.pointerId);
 dragged=true;
});

surface.addEventListener("wheel",e=>{
 e.preventDefault();

 if(!paused)zoom(e.deltaY>0?1.1:.9);

},{passive:false});

// ====================================================
// MINIMAP
// ====================================================

const mini=$("map");
const ctx=mini.getContext("2d");

function minimap(){
 if(!game)return;

 const s=200/N;

 ctx.fillStyle="#215e85";
 ctx.fillRect(0,0,200,200);

 ctx.fillStyle="#446e45";

 for(let x=0;x<N;x++){
  for(let z=0;z<N;z++){
   if(!water(x,z)){
    ctx.fillRect(x*s,z*s,s+.5,s+.5);
   }
  }
 }

 for(const b of buildings){
  ctx.fillStyle=b.team?"#ff6454":
   b.type==="road"?"#a3acb0":
   b.active?"#70cfff":"#e3b24e";

  ctx.fillRect(b.x*s,b.z*s,s,s);

  if(b.type==="hq"){
   ctx.strokeStyle="#fff";
   ctx.lineWidth=2;

   ctx.strokeRect(
    b.x*s-2,b.z*s-2,s+4,s+4
   );
  }
 }

 for(const u of units){
  ctx.fillStyle=u.team?"#ff5247":"#7affcb";

  ctx.beginPath();

  ctx.arc(
   (u.x+.5)*s,
   (u.z+.5)*s,
   2.7,0,Math.PI*2
  );

  ctx.fill();
 }

 ctx.strokeStyle="#ffffffbb";
 ctx.lineWidth=1.5;

 ctx.beginPath();

 [
  [0,0],[innerWidth,0],
  [innerWidth,innerHeight],[0,innerHeight]
 ].forEach(([x,y],i)=>{
  const p=point(x,y);

  const a=(p.x+.5)*s;
  const b=(p.z+.5)*s;

  if(i===0)ctx.moveTo(a,b);
  else ctx.lineTo(a,b);
 });

 ctx.closePath();
 ctx.stroke();
}

mini.addEventListener("pointerdown",e=>{
 if(paused)return;

 const rect=mini.getBoundingClientRect();

 center.x=(e.clientX-rect.left)/rect.width*N;
 center.z=(e.clientY-rect.top)/rect.height*N;

 cameraUpdate();
});

// ====================================================
// AUDIO
// ====================================================

document.addEventListener("pointerdown",()=>{
 if(!soundEnabled)return;

 try{
  if(!audio){
   const Audio=window.AudioContext||
    window.webkitAudioContext;

   if(Audio)audio=new Audio();
  }

  if(audio?.state==="suspended")audio.resume();
 }catch(e){}
},{passive:true});

function tone(frequency,duration,volume=.04){
 if(!audio||!soundEnabled||
    audio.state!=="running")return;

 const o=audio.createOscillator();
 const gain=audio.createGain();

 const now=audio.currentTime;

 o.type="triangle";

 o.frequency.setValueAtTime(frequency,now);

 o.frequency.exponentialRampToValueAtTime(
  Math.max(30,frequency*.6),
  now+duration
 );

 gain.gain.setValueAtTime(volume,now);

 gain.gain.exponentialRampToValueAtTime(
  .0001,now+duration
 );

 o.connect(gain);
 gain.connect(audio.destination);

 o.start(now);
 o.stop(now+duration);
}

// ====================================================
// ANDROID LIFECYCLE
// ====================================================

window.suspendGame=function(){
 if(game&&!finished&&!paused){
  save(true);
  menu();
 }
};

window.androidBack=function(){
 if(paused)return false;

 if(mode){
  mode=null;
  renderMenu();
  return true;
 }

 save(true);
 menu();

 return true;
};

document.addEventListener("visibilitychange",()=>{
 if(document.hidden)window.suspendGame();
});

// ====================================================
// GAME LOOP
// ====================================================

function loop(now){
 requestAnimationFrame(loop);

 let dt=Math.min((now-frameTime)/1000,.1);

 frameTime=now;

 if(!paused&&!finished&&game){
  let remaining=dt*speed;

  while(remaining>0){
   const step=Math.min(.04,remaining);

   simulate(step);

   remaining-=step;

   if(finished)break;
  }
 }

 hudTime+=dt;

 if(hudTime>.18){
  hudTime=0;

  hud();
  bars();
  minimap();
 }

 renderer.render(scene,camera);
}

generateMap();

renderMenu();

campaign();

requestAnimationFrame(loop);
""")

# =========================================================
# THIRD-PARTY GRAPHICS ENGINE
# =========================================================

download(
    "https://cdn.jsdelivr.net/npm/three@0.160.0/build/three.min.js",
    ASSETS / "three.min.js"
)

download(
    "https://cdn.jsdelivr.net/npm/three@0.160.0/LICENSE",
    ASSETS / "THREE-LICENSE.txt"
)

if (ASSETS / "three.min.js").stat().st_size < 100000:
    raise RuntimeError("Three.js download appears incomplete.")

# =========================================================
# AUTOMATIC ANDROID BUILD WORKFLOW
# =========================================================

write(ROOT / ".github/workflows/android.yml", """
name: Build Iron Horizon Android

on:
  workflow_dispatch:
  push:
    branches:
      - main
      - master

permissions:
  contents: read

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Java 17
        uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'

      - name: Android SDK
        uses: android-actions/setup-android@v3

      - name: Install Android platform
        run: sdkmanager "platforms;android-35" "build-tools;35.0.0"

      - name: Gradle 8.10.2
        uses: gradle/actions/setup-gradle@v4
        with:
          gradle-version: '8.10.2'

      - name: JavaScript syntax validation
        run: node --check app/src/main/assets/game.js

      - name: Build debug APK
        run: gradle assembleDebug --no-daemon

      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: IronHorizon-debug-apk
          path: app/build/outputs/apk/debug/app-debug.apk
          if-no-files-found: error
""")

# =========================================================
# DOCUMENTATION
# =========================================================

write(ROOT / "README.md", """
# Iron Horizon: Empire at War

Standalone Android 3D strategy development game.

## Included

- Three playable campaign missions
- 19 building types including headquarters and roads
- Five military unit classes
- Ground navigation
- Economy simulation
- Building upgrades
- Research
- Enemy waves
- Day and night
- Local save data
- Android WebView host
- Offline Three.js resources

## Browser testing

From the project root:

    python -m http.server 8080 --directory app/src/main/assets

Open:

    http://localhost:8080

## Android requirements

- Android Studio
- Android SDK Platform 35
- JDK 17
- Gradle 8.10.2

Create a Gradle wrapper if necessary:

    gradle wrapper --gradle-version 8.10.2

Compile a debug APK:

    ./gradlew assembleDebug

Windows:

    gradlew.bat assembleDebug

APK location:

    app/build/outputs/apk/debug/app-debug.apk

## Automated build

The repository includes a GitHub Actions workflow.

Push the extracted folder contents to a GitHub repository.
Open the Actions tab and run the Android build workflow.

Download the APK artifact when compilation succeeds.

## Controls

Drag: pan camera.
Pinch: zoom.
Tap buildings: management.
Tap friendly units: select or deselect.
Army > Move: issue formation movement.
Army > Attack: assault enemy headquarters.

## Development status

This is source code for a development game, not an
independently tested production release.

Known limitations include:

- Simplified combat and navigation
- No unit-to-unit collision avoidance
- No multiplayer
- No cloud saves
- Single active local campaign save slot
- Procedural low-poly graphics
- No professional music or recorded voices
- Android WebView and WebGL compatibility varies by device
- Build and game behavior require testing

Before distributing commercially, verify Android target SDK
requirements, application ID ownership, signing, privacy
requirements, performance and all third-party licenses.

## Third-party licenses

Three.js is distributed under the MIT license.

See:

    app/src/main/assets/THREE-LICENSE.txt
""")

# =========================================================
# OPTIONAL LOCAL VALIDATION
# =========================================================

node = shutil.which("node")

if node:
    print("Checking JavaScript syntax...")

    subprocess.run(
        [node, "--check", str(ASSETS / "game.js")],
        check=True
    )

    print("JavaScript syntax check passed.")
else:
    print("Node.js not installed.")
    print("JavaScript syntax check skipped.")

required = [
    ASSETS / "index.html",
    ASSETS / "game.js",
    ASSETS / "three.min.js",
    ASSETS / "THREE-LICENSE.txt",
    JAVA / "MainActivity.java",
    MAIN / "AndroidManifest.xml",
    ROOT / "settings.gradle",
    APP / "build.gradle"
]

for path in required:
    if not path.exists() or path.stat().st_size == 0:
        raise RuntimeError("Missing required file: " + str(path))

# =========================================================
# FILE CHECKSUMS
# =========================================================

hashes = {}

for path in ROOT.rglob("*"):
    if not path.is_file():
        continue

    relative = path.relative_to(ROOT)

    if (
        "build" in relative.parts
        or ".gradle" in relative.parts
        or ".git" in relative.parts
        or ".idea" in relative.parts
        or path.name in ["checksums.json", "local.properties"]
        or path.suffix in [".jks", ".keystore"]
    ):
        continue

    hashes[relative.as_posix()] = hashlib.sha256(
        path.read_bytes()
    ).hexdigest()

write(
    ROOT / "checksums.json",
    json.dumps(hashes, indent=2, sort_keys=True)
)

# =========================================================
# ZIP PACKAGING
# =========================================================

print("Creating ZIP archive...")

with zipfile.ZipFile(
    ZIP,
    "w",
    compression=zipfile.ZIP_DEFLATED,
    compresslevel=9
) as archive:

    for relative in sorted(
        list(hashes.keys()) + ["checksums.json"]
    ):
        archive.write(
            ROOT / relative,
            "IronHorizon/" + relative
        )

with zipfile.ZipFile(ZIP) as archive:
    bad = archive.testzip()

    if bad:
        raise RuntimeError("ZIP verification failed: " + bad)

print()
print("=" * 55)
print("IRON HORIZON PROJECT GENERATED")
print("=" * 55)
print()
print("Source directory:")
print(ROOT)
print()
print("ZIP archive:")
print(ZIP)
print()
print("ZIP size:", round(ZIP.stat().st_size / 1024, 1), "KB")
print()
print("To play in your browser:")
print()
print(
    "python -m http.server 8080 "
    "--directory IronHorizon/app/src/main/assets"
)
print()
print("Open http://localhost:8080")
print()
print("Android compilation must be run separately.")
print("=" * 55)