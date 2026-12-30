# 1 ঘণ্টার video frame analysis (670 frame)

উৎস: Google Drive folder "pre-historic tribe" (30 Dec 2026), frame_159–frame_1518,
670টা JPEG 1280×720, মাঝখানে portrait phone gameplay, Spanish text।
সব frame contact sheet-এ দেখা হয়েছে: `analysis/frame-sheets-1h/sheet-00..13.jpg`,
বড় করে: frame_159, 262, 348, 549, 630, 714, 893, 1034, 1160, 1296, 1449, 1515।

## Settings / HUD / UI
- ওপরে একটাই parchment strip: population x/y, খাবার (berry icon), কাঠ, পাথর,
  হাড় — chunky হলুদ pixel font, icon-এর পাশে সংখ্যা।
- মানুষ select করলে ওপরে panel: নাম বড় করে, লিঙ্গ চিহ্ন + বয়স, mood মুখ,
  HP heart + সংখ্যা + bar, খিদের bar, ঘুমের Z bar, skill icon + সংখ্যা
  (frame_159: FLORA, ♀23, HP45)।
- নিচে parchment strip: message/dialogue chunky font-এ, নিচে হালকা key hint
  (7, 9, 3)। মৃত্যুর খবরও ওখানে ("...HA MUERTO", frame_1449)।
- Dialogue: ওপরে parchment speech box, বক্তার নামসহ (frame_549 MUMBO)।
- আসল game-এ bottom button row নেই, minimap নেই, text info box নেই।
  Settings/menu screen এই frame গুলাতে নেই — সব gameplay/dialogue।
- আমাদের game-এর ফাঁক: নিচে text button-এর সারি, বড় minimap, লেখা info box,
  সরু font — এইগুলাই "মেলে না" লাগার বড় কারণ। Zisan-এর minimap/build
  feature রেখে parchment icon style-এ বদলাতে হবে।

## Icon / চিহ্ন
- মাথার ওপরে thought bubble: মেঘের মতো cloud, ভেতরে icon (mood মুখ,
  frame_159)। সাদা বৃত্তে letter নয়।
- Select করা মানুষের পায়ে সবুজ ellipse ring; building select হলে নীল
  corner bracket চার কোণে (frame_630)।
- Building-এর ওপরে health bar (সবুজ/হলুদ-কালো), কর্মী দরকার হলে "!" চিহ্ন।
- মানুষের মাথার ওপরে ছোট health bar যুদ্ধে।

## হাঁটার ধরন
- Sprite building-এর তুলনায় ছোট, 8 দিক, পা নড়ে, হালকা bob।
- বহন করলে জিনিস হাতে দেখা যায় (কাঠ/পাথর/ঝুড়ি), অস্ত্র হাতে থাকে।
- দল বেঁধে হাঁটলে ছড়িয়ে হাঁটে, এক লাইনে নয়।

## জমি / terrain
- উজ্জ্বল সবুজ ঘাস প্রধান, কমলা-বাদামি মাটির পথ/উঠান এলোমেলো আকারে,
  ধার মসৃণ বাঁকানো — চৌকো নয়।
- পাহাড়: ধূসর বড় পাথরের জটলা, গুহার মুখ, ওপরে ঘাসের কিনারা।
- গাছ ঘন, নানা ধরন (palm, বড় গাছ, ঝোপ), ফুলের ঝিলিক, পাথরের স্তূপ কম।
- পানি উজ্জ্বল নীল, পাড়ে নলখাগড়া/ঝোপ।
- Fog: কালো মেঘের মতো scallop ধার, কিনারায় dither, না-দেখা জায়গা পুরো কালো।

## Building
- পাথরের বৃত্ত-বেড়া, ভেতরে বালির উঠান, teepee কুঁড়েঘর, campfire,
  torch post, ছোট props। Building গ্রামের মাঝে জটলা করে, মাটির পথ জোড়া।

## যুদ্ধ
- আঘাতে সাদা starburst ঝলক, ভাসমান damage সংখ্যা (-7, -10)।
- বর্শা আড়াআড়ি ধরে খোঁচা/ছোড়া, দলগত যুদ্ধে মানুষ গায়ে গায়ে।

## সিদ্ধান্ত fix-v10
HUD parchment original style, icon bar, thought cloud, corner bracket,
সবুজ ring, fog scallop, terrain রঙ/আকার, combat starburst — Zisan-এর
plan change (minimap click, build menu, নতুন system, 4x map, 40 বছর)
রেখে। Spanish text নয়, English-ই থাকবে (plan item 17)।
