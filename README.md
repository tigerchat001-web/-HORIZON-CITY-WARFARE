# HORIZON CITY WARFARE

Mkusanyiko uliopangwa wa msimbo wa Iron Horizon uliotumwa kwenye ZIP na faili za maandishi. Toleo la wavuti linatumia `index.html` pamoja na `city-expansion.js`; msimbo wa awali wa Android/RTS umehifadhiwa kama generator na pia utatengenezwa kuwa mradi kamili wa Android chini ya `android/IronHorizon/`.

## Toleo la wavuti

Tumia seva ya HTTP kutoka mzizi wa repo (kwa mfano `python3 -m http.server 8080`) kisha fungua `http://localhost:8080`. `index.html` imeunganisha upanuzi wa V3 mwishoni mwa mchezo wa msingi, na Three.js imehifadhiwa ndani ya `vendor/` pamoja na leseni yake ili kuepuka utegemezi wa CDN.

`gameplay-systems.js` ina majengo maalum ya biome, vizuizi vya level/campaign, misheni za Mayor Tigress, na ripoti za mashambulizi/ulinzi za Commander Tigermax. Majengo yaliyofungwa yanaonekana ya kijivu kwenye toolbar na catalog; ujenzi halisi hukaguliwa tena kulingana na player level, campaign level na biome ya jiji.

## Android

Generator kamili ya Android ipo `android/build_project.py`. Ili kuunda upya mradi na ZIP yake:

```sh
cd android
python3 build_project.py
```

Generator inahitaji Python 3, Node.js na ufikiaji wa mtandao ili kupakua Three.js na kukagua matokeo. Itaunda `android/IronHorizon/` pamoja na `android/IronHorizon-v1.0-Source.zip`. Ujenzi wa APK hufanywa kando kwa Android SDK/Gradle.

## Faili za awali na ZIP

- `source/attachments/` — faili zote nne kama zilivyopokelewa, bila kubadilisha maudhui.
- `source/original-zip/` — nakala za awali za HTML na JavaScript zenye majina yanayoeleweka zaidi.
- `IronHorizon-Complete-Source.zip` — yaliyomo ya ZIP ya awali, maandishi yote matatu na toleo la sasa la wavuti chini ya `integrated/`.
- `android/IronHorizon/` — mradi wa Android uliotengenezwa kutoka generator ya attachment ya tatu.

Addon ya gameplay imehifadhiwa kama faili tofauti ili iwe rahisi kupanua bila kuunganisha upya msimbo wa msingi.

## Ukaguzi uliofanywa

- ZIP iliyokamilishwa imepita `testzip()` na kuthibitishwa kuwa na faili zote tatu za maandishi.
- JavaScript ya msingi, upanuzi na addon mpya imepita `node --check`.
- Browser smoke test imethibitisha majengo ya biome kufungwa, catalog ya kijivu, paneli za Tigress/Tigermax na kupanda mission baada ya reward.
- Generator ya Python imepita `py_compile`; kuiendesha hufanya ukaguzi zaidi wa mradi na ZIP ya Android.
