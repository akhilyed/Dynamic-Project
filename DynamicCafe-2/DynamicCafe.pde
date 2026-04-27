// ============================================================
//  DynamicCafe.pde  --  MAIN CLASS: CafeRegister
//
//  Changes in this version:
//   - Fixed section label alignment (no more text/button overlap)
//   - Base time = 15s per drink
//   - Natural language order descriptions with word-wrap
//   - Extras row: None / Ice / Choc. Powder / Foam
//   - Milk order changed: Whole, None, Oat, Soy
//   - Instructions updated to reflect all changes
//
//  OOP:
//   Beverage (superclass) -> EspressoDrink (subclass)
//   Customer (standalone)
//   ArrayList<EspressoDrink> completedOrders  <- required
// ============================================================

// ---- States ------------------------------------------------
final int S_TITLE        = 0;
final int S_PLAYING      = 1;
final int S_SUCCESS      = 2;
final int S_FAIL         = 3;
final int S_GAMEOVER     = 4;
final int S_INSTRUCTIONS = 5;

// ---- THE ArrayList (assignment requirement) ----------------
ArrayList<EspressoDrink> completedOrders;

// ---- Game variables ----------------------------------------
int   score        = 0;
int   lives        = 3;
int   served       = 0;
int   gameState    = S_TITLE;
float timerMax     = 15.0;
float timer        = timerMax;
float stateTimer   = 0;
final float STATE_DUR = 1.8;
String failMsg     = "";
int   lastPoints   = 0;

int   currentDrinkIdx = 0;
int   midFlash        = 0;
String midFlashMsg    = "";

// ---- Builder UI state --------------------------------------
String selDrink = "";
String selSize  = "Medium";
int    selShots = 1;
String selMilk  = "Whole";
String selSnack = "None";
String selExtra = "None";
int    activeTab = 0;

Customer currentCustomer;

// ---- Static data -------------------------------------------
final String[] SET_DRINKS   = {"Espresso","Americano","Cappuccino","Latte","Flat White"};
final String[] DRINK_EMOJIS = {"\u2615","\uD83D\uDDA4","\u2601","\uD83E\uDD5B","\uD83E\uDD0D"};
final String[] SIZES        = {"Small","Medium","Large"};
final String[] MILKS        = {"Whole","None","Oat","Soy"};  // Whole first
final String[] SNACKS       = {"None","Muffin","Donut","Croissant"};
final String[] SNACK_EMOJIS = {"\u2715","\uD83E\uDDE1","\uD83C\uDF69","\uD83E\uDD50"};
final String[] EXTRAS       = {"None","Ice","Choc. Powder","Foam"};
final String[] CUST_NAMES   = {
  "Alex","Sam","Jordan","Casey","Morgan","Riley",
  "Taylor","Jamie","Quinn","Drew","Avery","Blake","Charlie","Dakota","Emery"
};

// ---- Layout ------------------------------------------------
final int TOP_H = 58;
final int PNL_X = 262;

// Set Drinks tab
// Tabs:          TOP_H+10 (h=28) bottom TOP_H+38
// Drink buttons: TOP_H+44 (h=50) bottom TOP_H+94
// Each subsequent row: prev_bottom + 22 for label + 6 for gap to buttons
final int DB_Y   = TOP_H + 44;    // drink buttons
final int DB_W   = 110;
final int DB_H   = 50;
final int DB_GAP = 124;
// Size:   label at TOP_H+108 (14px below drink btn bottom), row at TOP_H+118
final int SZ_Y   = TOP_H + 118;   // size row
final int SZ_W   = 190;
final int SZ_H   = 28;
final int SZ_GAP = 200;
// Milk:   label at TOP_H+156 (10px below size bottom), row at TOP_H+166
final int MK_Y   = TOP_H + 166;   // milk row
final int MK_W   = 143;
final int MK_H   = 28;
final int MK_GAP = 154;
// Snack:  label at TOP_H+204, row at TOP_H+214
final int SK_Y   = TOP_H + 214;   // snack row
final int SK_W   = 143;
final int SK_H   = 28;
final int SK_GAP = 154;
// Extras: label at TOP_H+252, row at TOP_H+262
final int EX_Y   = TOP_H + 262;   // extras row
final int EX_W   = 143;
final int EX_H   = 28;
final int EX_GAP = 154;

// Custom tab
// Shots row (label+buttons on same line): TOP_H+48
// Each row same relative spacing as set tab
final int SH_Y   = TOP_H + 48;    // shots +/- buttons
final int SZ_Y_C = TOP_H + 100;   // size  (label at TOP_H+90)
final int MK_Y_C = TOP_H + 148;   // milk  (label at TOP_H+138)
final int SK_Y_C = TOP_H + 196;   // snack (label at TOP_H+186)
final int EX_Y_C = TOP_H + 244;   // extra (label at TOP_H+234)

// Shared bottom
final int PROG_Y = TOP_H + 302;   // progress dots
final int BAR_Y  = TOP_H + 316;   // summary + submit bar (h=36)

// Panel inner dims
final int PNL_INNER_W = 620;      // usable width inside panel

PFont mainFont;
ArrayList<float[]> particles;

// ============================================================
void setup() {
  size(900, 580);
  mainFont = createFont("Arial", 16, true);
  textFont(mainFont);
  completedOrders = new ArrayList<EspressoDrink>();
  particles       = new ArrayList<float[]>();
  generateCustomer();
}

// ============================================================
void draw() {
  if      (gameState == S_TITLE)        drawTitle();
  else if (gameState == S_INSTRUCTIONS) drawInstructions();
  else if (gameState == S_PLAYING)      drawPlaying();
  else if (gameState == S_SUCCESS || gameState == S_FAIL) {
    drawPlaying();
    drawOverlay();
    stateTimer += 1.0 / frameRate;
    if (stateTimer >= STATE_DUR) {
      stateTimer = 0;
      if (lives <= 0) gameState = S_GAMEOVER;
      else { generateCustomer(); gameState = S_PLAYING; }
    }
  }
  else if (gameState == S_GAMEOVER) drawGameOver();
  updateParticles();
}

// ============================================================
//  PLAYING SCREEN
// ============================================================
void drawPlaying() {
  background(232, 218, 198);
  if (gameState == S_PLAYING) {
    timer -= 1.0 / frameRate;
    if (timer <= 0) {
      timer = 0; lives--;
      failMsg = "Time's up!";
      stateTimer = 0;
      gameState = S_FAIL;
    }
  }
  drawCafeBG();
  drawCustomerPanel();
  drawOrderPanel();
  drawTopBar();

  // Mid-order drink toast
  if (midFlash > 0) {
    midFlash--;
    float a = min(1, midFlash/8.0) * min(1,(55-midFlash)/8.0);
    fill(42, 155, 68, 200*a); noStroke();
    rect(PNL_X+10, BAR_Y-44, 620, 32, 8);
    fill(255, 255*a);
    textAlign(CENTER); textSize(14);
    text(midFlashMsg, PNL_X+320, BAR_Y-22);
  }
}

// ---- Background --------------------------------------------
void drawCafeBG() {
  fill(220, 205, 182); noStroke();
  rect(0, TOP_H, width, height-TOP_H);
  fill(210, 195, 172);
  for (int x = 0; x < width; x += 50) rect(x, TOP_H, 1, height);
  for (int y = TOP_H; y < height; y += 50) rect(0, y, width, 1);
  fill(88, 55, 24);  rect(0, 445, width, 135);
  fill(105, 68, 32); rect(0, 445, width, 16);
  drawEspressoMachine(30, 355);
  fill(145, 105, 58); rect(8, 328, 246, 9);
  for (int i = 0; i < 4; i++) drawSmallCup(30+i*58, 310);
  drawPlant(820, 428);
  for (int i = 0; i < 3; i++) {
    fill(255, 250, 245); stroke(195, 180, 160); strokeWeight(1);
    rect(720+i*4, 440-i*14, 20, 20, 2); noStroke();
  }
}

void drawEspressoMachine(float x, float y) {
  fill(52, 52, 62); noStroke(); rect(x, y, 100, 92, 7);
  fill(68, 68, 80);  rect(x+5, y+5, 90, 68, 5);
  fill(188, 148, 55); ellipse(x+30,y+52,30,30); ellipse(x+70,y+52,30,30);
  fill(115, 85, 28);  ellipse(x+30,y+52,19,19); ellipse(x+70,y+52,19,19);
  fill(75, 55, 22); rect(x+22,y+64,16,28,0,0,4,4); rect(x+62,y+64,16,28,0,0,4,4);
  fill(80, 200, 100); ellipse(x+84,y+14,12,12);
  fill(75, 75, 88);   rect(x+5,y+84,90,8,0,0,4,4);
  stroke(148,148,162); strokeWeight(4); line(x+96,y+22,x+116,y+52); noStroke();
  for (int i = 0; i < 4; i++) {
    float t = (frameCount*0.8+i*18)%55;
    fill(255,255,255,map(t,0,55,90,0));
    ellipse(x+116+sin(t*0.12)*6, y+52-t, map(t,0,55,5,14), map(t,0,55,5,14));
  }
}

void drawSmallCup(float x, float y) {
  fill(245,240,232); stroke(185,170,148); strokeWeight(1);
  beginShape(); vertex(x-11,y); vertex(x+11,y);
  vertex(x+8,y+22); vertex(x-8,y+22); endShape(CLOSE);
  noFill(); arc(x+10,y+10,12,14,-HALF_PI,HALF_PI); noStroke();
}

void drawPlant(float x, float y) {
  fill(185,95,55); rect(x-18,y-28,36,28,0,0,5,5);
  fill(165,80,40); rect(x-20,y-32,40,7,3);
  fill(55,38,22);  rect(x-16,y-26,32,8,0);
  fill(60,155,65); noStroke();
  ellipse(x-14,y-45,22,32); ellipse(x+14,y-48,22,32);
  ellipse(x,y-58,18,28); ellipse(x-20,y-60,16,24); ellipse(x+18,y-62,16,24);
  fill(48,128,52); ellipse(x,y-40,14,20);
}

// ---- Customer Panel ----------------------------------------
void drawCustomerPanel() {
  fill(250, 243, 230);
  stroke(200, 180, 148); strokeWeight(2);
  rect(8, TOP_H+6, 244, 370, 10); noStroke();
  if (currentCustomer == null) return;

  fill(65, 38, 12); textAlign(CENTER); textSize(13);
  int nd = currentCustomer.orders.size();
  text(currentCustomer.customerName + " -- " + nd + " drink" + (nd>1?"s":""),
       130, TOP_H+22);

  drawSpeechBubble();
  currentCustomer.drawCharacter(130, 385);
}

// ---- Speech bubble with natural language + word wrap ------
void drawSpeechBubble() {
  int n = currentCustomer.orders.size();
  float bx = 14, bw = 232;
  float innerW = bw - 32;   // usable text width inside bubble
  float lineH  = 13.0;
  float tSz    = 10;

  // Pre-compute wrapped lines per drink
  textFont(mainFont);
  textSize(tSz);

  // We store wrapped lines as flat arrays per drink
  String[][] allLines = new String[n][];
  for (int i = 0; i < n; i++) {
    String sentence = buildOrderSentence(currentCustomer.orders.get(i));
    allLines[i] = wrapText(sentence, innerW - 16);  // -16 for icon indent
  }

  // Compute bubble height
  float bubH = 20;  // header row
  for (int i = 0; i < n; i++) {
    bubH += allLines[i].length * lineH + 2;
    if (i < n-1) bubH += 4;  // gap between drink blocks
  }
  bubH = max(54, bubH) + 10;

  float by = TOP_H + 28;

  // Draw bubble body
  fill(255, 253, 248);
  stroke(185, 162, 128); strokeWeight(1.5);
  rect(bx, by, bw, bubH, 10);

  // Tail
  noStroke();
  fill(255, 253, 248);
  triangle(108, by+bubH-1, 142, by+bubH-1, 128, by+bubH+13);
  stroke(185, 162, 128); strokeWeight(1.5);
  line(108, by+bubH, 128, by+bubH+13);
  line(142, by+bubH, 128, by+bubH+13);
  noStroke();

  // Header
  fill(88, 55, 20); textAlign(LEFT); textSize(10);
  text("Order (" + n + " item" + (n>1?"s":"") + "):", bx+10, by+15);

  float ty = by + 23;

  for (int i = 0; i < n; i++) {
    boolean done = (i < currentDrinkIdx);
    boolean curr = (i == currentDrinkIdx);
    String[] lines = allLines[i];

    // Highlight block for current drink
    if (curr) {
      fill(255, 232, 185, 190); noStroke();
      rect(bx+4, ty-2, bw-8, lines.length*lineH+8, 4);
    }

    // Status icon
    textSize(10); textAlign(LEFT);
    if (done)       fill(50, 160, 60);
    else if (curr)  fill(175, 92, 22);
    else            fill(155, 135, 112);

    String icon;
    if (done)       icon = "\u2713";
    else if (curr)  icon = "\u25BA";
    else            icon = (i+1) + ".";
    text(icon, bx+7, ty+10);

    // Wrapped sentence
    if (done)       fill(65, 148, 65);
    else if (curr)  fill(95, 52, 8);
    else            fill(112, 90, 62);

    textAlign(LEFT);
    for (int li = 0; li < lines.length; li++) {
      text(lines[li], bx+20, ty + li*lineH + 10);
    }
    ty += lines.length * lineH + 6;
  }
}

// Build a natural language sentence for one drink
String buildOrderSentence(EspressoDrink d) {
  String base;
  if (d.name.equals("Custom Espresso")) {
    base = "A " + d.size + " Custom Drink with " +
           d.shots + " shot" + (d.shots > 1 ? "s" : "") + " of Espresso";
  } else {
    base = "A " + d.size + " " + d.name;
  }

  // Collect modifiers (milk, snack, extra)
  String[] mods = {};
  if (!d.milkType.equals("None")) mods = (String[])append(mods, d.milkType + " Milk");
  if (!d.snack.equals("None"))    mods = (String[])append(mods, "a " + d.snack);
  if (!d.extra.equals("None"))    mods = (String[])append(mods, extraFullName(d.extra));

  if (mods.length == 0) return base;
  if (mods.length == 1) return base + " with " + mods[0];
  if (mods.length == 2) return base + " with " + mods[0] + " and " + mods[1];
  return base + " with " + mods[0] + ", " + mods[1] + ", and " + mods[2];
}

// Returns display name for extras in sentences
String extraFullName(String e) {
  if (e.equals("Choc. Powder")) return "Chocolate Powder";
  return e;
}

// Word-wrap helper: splits sentence into lines that fit within maxW px
// Call AFTER setting textFont and textSize
String[] wrapText(String s, float maxW) {
  String[] words = split(s, ' ');
  String[] result = {};
  String cur = "";
  for (int i = 0; i < words.length; i++) {
    String test = cur.isEmpty() ? words[i] : cur + " " + words[i];
    if (textWidth(test) > maxW && !cur.isEmpty()) {
      result = (String[])append(result, cur);
      cur = words[i];
    } else {
      cur = test;
    }
  }
  if (!cur.isEmpty()) result = (String[])append(result, cur);
  if (result.length == 0) result = new String[]{s};
  return result;
}

// ---- Order Panel -------------------------------------------
void drawOrderPanel() {
  fill(255, 252, 246);
  stroke(200, 180, 148); strokeWeight(2);
  rect(PNL_X, TOP_H+6, 630, 360, 10); noStroke();

  drawTabs();
  if (activeTab == 0) drawSetDrinksTab();
  else                drawCustomTab();
  drawDrinkProgress();
  drawSummaryBar();
}

void drawTabs() {
  String[] labels = {"Set Drinks","Custom Order"};
  for (int i = 0; i < 2; i++) {
    float tx = PNL_X+8+i*162, ty = TOP_H+10;
    fill(i==activeTab ? color(182,105,40) : color(172,152,128));
    rect(tx, ty, 154, 28, 5, 5, 0, 0);
    fill(255); textAlign(CENTER); textSize(13);
    text(labels[i], tx+77, ty+19);
  }
}

// ---- Set Drinks tab ----------------------------------------
void drawSetDrinksTab() {
  // Drink pick buttons
  for (int i = 0; i < SET_DRINKS.length; i++) {
    float bx = PNL_X+10+i*DB_GAP;
    drawDrinkBtn(bx, DB_Y, DB_W, DB_H, SET_DRINKS[i], DRINK_EMOJIS[i],
                 selDrink.equals(SET_DRINKS[i]));
  }

  sectionLabel("Size:",  PNL_X+14, SZ_Y-6);
  for (int i = 0; i < SIZES.length; i++)
    drawToggle(PNL_X+10+i*SZ_GAP, SZ_Y, SZ_W, SZ_H, SIZES[i], selSize.equals(SIZES[i]));

  sectionLabel("Milk:",  PNL_X+14, MK_Y-6);
  for (int i = 0; i < MILKS.length; i++)
    drawToggle(PNL_X+10+i*MK_GAP, MK_Y, MK_W, MK_H, MILKS[i], selMilk.equals(MILKS[i]));

  sectionLabel("Snack:", PNL_X+14, SK_Y-6);
  for (int i = 0; i < SNACKS.length; i++)
    drawSnackBtn(PNL_X+10+i*SK_GAP, SK_Y, SK_W, SK_H, SNACKS[i], SNACK_EMOJIS[i],
                 selSnack.equals(SNACKS[i]));

  sectionLabel("Extras:", PNL_X+14, EX_Y-6);
  for (int i = 0; i < EXTRAS.length; i++)
    drawExtrasBtn(PNL_X+10+i*EX_GAP, EX_Y, EX_W, EX_H, EXTRAS[i],
                  selExtra.equals(EXTRAS[i]));
}

// ---- Custom Order tab --------------------------------------
void drawCustomTab() {
  // Shots: label left, +/- buttons right, all on same row
  sectionLabel("Espresso Shots:", PNL_X+14, SH_Y+19);
  drawPMBtn(PNL_X+200, SH_Y, 34, 28, "-", false);
  fill(48, 28, 8); textAlign(CENTER); textSize(20);
  text(selShots, PNL_X+258, SH_Y+20);
  drawPMBtn(PNL_X+278, SH_Y, 34, 28, "+", true);

  sectionLabel("Size:",   PNL_X+14, SZ_Y_C-6);
  for (int i = 0; i < SIZES.length; i++)
    drawToggle(PNL_X+10+i*SZ_GAP, SZ_Y_C, SZ_W, SZ_H, SIZES[i], selSize.equals(SIZES[i]));

  sectionLabel("Milk:",   PNL_X+14, MK_Y_C-6);
  for (int i = 0; i < MILKS.length; i++)
    drawToggle(PNL_X+10+i*MK_GAP, MK_Y_C, MK_W, MK_H, MILKS[i], selMilk.equals(MILKS[i]));

  sectionLabel("Snack:",  PNL_X+14, SK_Y_C-6);
  for (int i = 0; i < SNACKS.length; i++)
    drawSnackBtn(PNL_X+10+i*SK_GAP, SK_Y_C, SK_W, SK_H, SNACKS[i], SNACK_EMOJIS[i],
                 selSnack.equals(SNACKS[i]));

  sectionLabel("Extras:", PNL_X+14, EX_Y_C-6);
  for (int i = 0; i < EXTRAS.length; i++)
    drawExtrasBtn(PNL_X+10+i*EX_GAP, EX_Y_C, EX_W, EX_H, EXTRAS[i],
                  selExtra.equals(EXTRAS[i]));

  fill(140, 108, 72); textAlign(LEFT); textSize(10);
  text("Tip: use this tab when the order says \"Custom Espresso\"",
       PNL_X+14, EX_Y_C+EX_H+14);
}

// ---- Progress dots -----------------------------------------
void drawDrinkProgress() {
  int n = (currentCustomer == null) ? 1 : currentCustomer.orders.size();
  if (n <= 1) return;

  fill(62, 38, 10); textAlign(LEFT); textSize(12);
  text("Making drink " + (currentDrinkIdx+1) + " of " + n + ":", PNL_X+14, PROG_Y+13);

  for (int i = 0; i < n; i++) {
    float cx = PNL_X + 180 + i*34, cy = PROG_Y+7;
    if (i < currentDrinkIdx) {
      fill(55, 168, 68);
    } else if (i == currentDrinkIdx) {
      float p = 0.75 + 0.25*sin(frameCount*0.12);
      fill(lerpColor(color(182,105,40), color(230,155,60), p));
    } else {
      fill(175, 158, 138);
    }
    noStroke(); ellipse(cx, cy, 22, 22);
    fill(255); textSize(11); textAlign(CENTER);
    text(i+1, cx, cy+4);
  }
}

// ---- Summary + Submit bar ----------------------------------
void drawSummaryBar() {
  String drinkLabel = (activeTab==1) ? "Custom Espresso" :
                      (selDrink.isEmpty() ? "(select drink)" : selDrink);
  String snackPart  = selSnack.equals("None") ? "no snack" : "+"+selSnack;
  String extraPart  = selExtra.equals("None") ? "no extra" : "+"+selExtra;
  String summary = selSize + " " + drinkLabel
                 + " | " + selShots + "sh | " + selMilk
                 + " | " + snackPart + " | " + extraPart;

  fill(236, 216, 186); stroke(190, 165, 122); strokeWeight(1.5);
  rect(PNL_X+10, BAR_Y, 406, 36, 7); noStroke();
  fill(55, 32, 8); textAlign(LEFT); textSize(11);
  text(summary, PNL_X+14, BAR_Y+23);

  boolean canSubmit = !selDrink.isEmpty() || activeTab==1;
  float bx = PNL_X+424, by = BAR_Y;
  int total = (currentCustomer!=null) ? currentCustomer.orders.size() : 1;
  String btnLabel = (total - currentDrinkIdx > 1)
    ? "\u2713 Drink " + (currentDrinkIdx+1) + "/" + total
    : "\u2713 Submit Order";

  fill(canSubmit ? color(55,158,55) : color(135,135,135));
  stroke(canSubmit ? color(38,118,38) : color(95,95,95)); strokeWeight(2);
  rect(bx, by, 196, 36, 7); noStroke();
  fill(255); textAlign(CENTER); textSize(13);
  text(btnLabel, bx+98, by+24);
}

// ---- Top bar -----------------------------------------------
void drawTopBar() {
  fill(42, 26, 10); noStroke(); rect(0, 0, width, TOP_H);

  fill(255, 212, 80); textAlign(LEFT); textSize(14);
  text("\u2605 " + score, 14, 34);
  fill(lerpColor(color(148,220,148), color(220,68,68), constrain((float)score/2000,0,1)));
  textSize(11); text(getDiffLabel(), 14, 50);

  for (int i = 0; i < 3; i++) {
    fill(i < lives ? color(210,50,68) : color(62,38,28)); noStroke();
    float hx = 145+i*32, hy = 22;
    ellipse(hx-5,hy,14,14); ellipse(hx+5,hy,14,14);
    triangle(hx-12,hy+3,hx+12,hy+3,hx,hy+16);
  }

  float ratio = constrain(timer/timerMax, 0, 1);
  float bx=250, by=9, bw=500, bh=40;
  fill(28,16,6); rect(bx,by,bw,bh,6);
  color tc = ratio>0.5 ? color(55,185,55) : ratio>0.25 ? color(210,168,40) : color(205,50,50);
  if (ratio > 0) { fill(tc); rect(bx+3,by+3,(bw-6)*ratio,bh-6,4); }
  fill(255); textAlign(CENTER); textSize(11);
  text("\u23F1 " + nf(timer,0,1) + "s", bx+bw/2, by+26);

  fill(162,205,255); textAlign(RIGHT); textSize(13);
  text("Served: " + served, width-10, 34);
}

// ============================================================
//  OVERLAYS
// ============================================================
void drawOverlay() {
  float pct = min(1, stateTimer/0.28);
  noStroke();
  if (gameState == S_SUCCESS) {
    fill(28,152,72, 165*pct); rect(0,0,width,height);
    fill(255, 255*pct); textAlign(CENTER);
    textSize(46); text("\u2713 Order Complete!", width/2, height/2-18);
    textSize(20); text("+" + lastPoints + " points", width/2, height/2+26);
  } else {
    fill(172,36,36, 165*pct); rect(0,0,width,height);
    fill(255, 255*pct); textAlign(CENTER);
    textSize(28); text(failMsg, width/2, height/2-12);
    textSize(18); text("Lives left: " + lives, width/2, height/2+28);
  }
}

// ============================================================
//  TITLE SCREEN
// ============================================================
void drawTitle() {
  background(36, 20, 8);
  noFill();
  for (int i = 0; i < 5; i++) {
    float sx = 310+i*72;
    stroke(200,178,155,90-i*10); strokeWeight(2.5);
    beginShape();
    for (int j = 0; j < 28; j++) {
      float t = j/28.0;
      curveVertex(sx+sin(t*TWO_PI+frameCount*0.016+i*1.1)*13, 330-t*170);
    }
    endShape();
  }
  noStroke();

  fill(72,44,18);  rect(330,340,240,108,10,10,0,0);
  fill(40,22,8);   ellipse(450,368,196,48);
  fill(92,58,24);  rect(308,442,284,16,0,0,7,7);
  noFill(); stroke(72,44,18); strokeWeight(14);
  arc(578,394,78,78,-HALF_PI,HALF_PI); noStroke();

  fill(255,210,75); textAlign(CENTER); textSize(52);
  text("The Dynamic Cafe", width/2, 188);
  fill(198,172,138); textSize(16);
  text("Serve customers before the timer runs out!", width/2, 236);

  float bx = width/2-118, by = 390;
  fill(175,98,36); rect(bx,by,236,52,10);
  fill(255); textSize(20); text("START GAME", width/2, by+33);

  float hx = width/2-118, hy = 455;
  fill(55,92,155); rect(hx,hy,236,44,10);
  fill(255); textSize(17); text("? How to Play", width/2, hy+29);

  fill(112,92,72); textSize(11);
  text("Press ENTER to start", width/2, 518);
}

// ============================================================
//  INSTRUCTIONS SCREEN
// ============================================================
void drawInstructions() {
  background(28, 16, 6);

  fill(42, 26, 10); noStroke(); rect(0, 0, width, 62);
  fill(255, 210, 75); textAlign(CENTER); textSize(22);
  text("How to Play  --  The Dynamic Cafe", width/2, 40);

  float lx=80, rx=470, ly=90, rly=90, lh=25;

  fill(255,180,70); textAlign(LEFT); textSize(14);
  text("THE GOAL", lx, ly); ly+=18;
  fill(205,190,168); textSize(12);
  text("A customer shows their order in the speech bubble.", lx, ly); ly+=lh-4;
  text("Build every drink correctly before the timer runs out!", lx, ly); ly+=lh+2;

  fill(255,180,70); textSize(14);
  text("MAKING A DRINK", lx, ly); ly+=18;
  fill(205,190,168); textSize(12);
  text("SET DRINKS: pick a preset (Espresso, Latte, etc.).", lx, ly); ly+=lh-4;
  text("CUSTOM: use +/- for exact shot count.", lx, ly); ly+=lh-4;
  text("Set Size, Milk, Snack, and Extras per drink.", lx, ly); ly+=lh-4;
  text("Press Submit or ENTER when ready.", lx, ly); ly+=lh+2;

  fill(255,180,70); textSize(14);
  text("SNACKS", lx, ly); ly+=18;
  fill(205,190,168); textSize(12);
  text("None, Muffin, Donut, or Croissant.", lx, ly); ly+=lh-4;
  text("Must match exactly -- None means no snack!", lx, ly); ly+=lh+2;

  fill(255,180,70); textSize(14);
  text("EXTRAS", lx, ly); ly+=18;
  fill(205,190,168); textSize(12);
  text("None, Ice, Chocolate Powder, or Foam.", lx, ly); ly+=lh-4;
  text("A fourth row in both tabs -- must match!", lx, ly); ly+=lh-4;
  text("None means no extra. Don't add one by mistake!", lx, ly);

  // Right column
  fill(255,180,70); textAlign(LEFT); textSize(14);
  text("TIMER", rx, rly); rly+=18;
  fill(205,190,168); textSize(12);
  text("Timer = Base Time x Number of Drinks.", rx, rly); rly+=lh-4;
  text("More drinks = more total time.", rx, rly); rly+=lh+2;

  fill(255,180,70); textSize(14);
  text("DIFFICULTY SCALING", rx, rly); rly+=18;
  fill(205,190,168); textSize(12);
  text("Base time DECREASES as your score grows:", rx, rly); rly+=lh-4;

  String[][] tiers = {
    {"0 - 199 pts",   "Trainee",  "15s base"},
    {"200 - 499 pts", "Barista",  "13s base"},
    {"500 - 999 pts", "Senior",   "11s base"},
    {"1000-1999 pts", "Expert",   "9s base"},
    {"2000+ pts",     "Master",   "7s base"},
  };
  for (String[] row : tiers) {
    fill(168,218,168); textSize(11); text(row[0], rx+8, rly);
    fill(255,210,75);               text(row[1], rx+112, rly);
    fill(200,175,145);              text(row[2], rx+172, rly);
    rly += 20;
  }
  rly += 4;

  fill(255,180,70); textSize(14);
  text("SCORING & LIVES", rx, rly); rly+=18;
  fill(205,190,168); textSize(12);
  text("Correct order: 80 pts/drink + time bonus.", rx, rly); rly+=lh-4;
  text("Wrong drink or timeout: -1 life (3 total).", rx, rly); rly+=lh-4;
  text("Run out of lives = game over!", rx, rly);

  float bbx = width/2-100, bby = 510;
  fill(175,98,36); noStroke(); rect(bbx,bby,200,44,10);
  fill(255); textAlign(CENTER); textSize(16);
  text("Back to Menu", width/2, bby+29);
}

// ============================================================
//  GAME OVER
// ============================================================
void drawGameOver() {
  background(26, 12, 6);
  fill(205,48,48); textAlign(CENTER); textSize(50);
  text("CAFE CLOSED \u2615", width/2, 130);
  fill(255,210,72); textSize(26);
  text("Final Score: " + score + " (" + getDiffLabel() + ")", width/2, 185);
  fill(192,175,152); textSize(17);
  text("Customers Served: " + served, width/2, 222);

  fill(148,188,148); textSize(12);
  int show = min(completedOrders.size(), 7);
  if (show > 0) {
    text("Last " + show + " drinks from ArrayList:", width/2, 258);
    int start = completedOrders.size() - show;
    for (int i = 0; i < show; i++)
      text("- " + completedOrders.get(start+i).getDescription(), width/2, 278+i*21);
  } else {
    text("No orders completed.", width/2, 258);
  }

  float bx = width/2-110, by = 486;
  fill(175,98,36); noStroke(); rect(bx,by,220,48,10);
  fill(255); textSize(18); text("PLAY AGAIN", width/2, by+31);
}

// ============================================================
//  PARTICLES
// ============================================================
void spawnParticles(float x, float y) {
  for (int i = 0; i < 45; i++) {
    float ang = random(TWO_PI), spd = random(3,11);
    particles.add(new float[]{x,y,cos(ang)*spd,sin(ang)*spd,1.0,
      random(80,255),random(80,255),random(80,255)});
  }
}

void updateParticles() {
  noStroke();
  for (int i = particles.size()-1; i >= 0; i--) {
    float[] p = particles.get(i);
    p[0]+=p[2]; p[1]+=p[3]; p[3]+=0.28; p[4]-=0.025;
    if (p[4]<=0) { particles.remove(i); continue; }
    fill(p[5],p[6],p[7],p[4]*255); ellipse(p[0],p[1],8,8);
  }
}

// ============================================================
//  MOUSE INPUT
// ============================================================
void mousePressed() {
  if (gameState == S_TITLE) {
    if (over(width/2-118, 390, 236, 52)) { startGame(); return; }
    if (over(width/2-118, 455, 236, 44)) { gameState = S_INSTRUCTIONS; return; }
    return;
  }
  if (gameState == S_INSTRUCTIONS) {
    if (over(width/2-100, 510, 200, 44)) gameState = S_TITLE;
    return;
  }
  if (gameState == S_GAMEOVER) {
    if (over(width/2-110, 486, 220, 48)) startGame();
    return;
  }
  if (gameState != S_PLAYING) return;

  // Tabs
  for (int i = 0; i < 2; i++) {
    if (over(PNL_X+8+i*162, TOP_H+10, 154, 28)) {
      activeTab = i;
      selDrink  = (i==1) ? "Custom Espresso" : "";
    }
  }

  // Set Drinks tab
  if (activeTab == 0) {
    for (int i = 0; i < SET_DRINKS.length; i++)
      if (over(PNL_X+10+i*DB_GAP, DB_Y, DB_W, DB_H)) {
        selDrink = SET_DRINKS[i];
        selShots = defaultShots(selDrink);
        selMilk  = defaultMilk(selDrink);
      }
    for (int i = 0; i < SIZES.length; i++)
      if (over(PNL_X+10+i*SZ_GAP, SZ_Y, SZ_W, SZ_H)) selSize = SIZES[i];
    for (int i = 0; i < MILKS.length; i++)
      if (over(PNL_X+10+i*MK_GAP, MK_Y, MK_W, MK_H)) selMilk = MILKS[i];
    for (int i = 0; i < SNACKS.length; i++)
      if (over(PNL_X+10+i*SK_GAP, SK_Y, SK_W, SK_H)) selSnack = SNACKS[i];
    for (int i = 0; i < EXTRAS.length; i++)
      if (over(PNL_X+10+i*EX_GAP, EX_Y, EX_W, EX_H)) selExtra = EXTRAS[i];
  }

  // Custom tab
  if (activeTab == 1) {
    if (over(PNL_X+200, SH_Y, 34, 28)) selShots = max(1, selShots-1);
    if (over(PNL_X+278, SH_Y, 34, 28)) selShots = min(6, selShots+1);
    for (int i = 0; i < SIZES.length; i++)
      if (over(PNL_X+10+i*SZ_GAP, SZ_Y_C, SZ_W, SZ_H)) selSize = SIZES[i];
    for (int i = 0; i < MILKS.length; i++)
      if (over(PNL_X+10+i*MK_GAP, MK_Y_C, MK_W, MK_H)) selMilk = MILKS[i];
    for (int i = 0; i < SNACKS.length; i++)
      if (over(PNL_X+10+i*SK_GAP, SK_Y_C, SK_W, SK_H)) selSnack = SNACKS[i];
    for (int i = 0; i < EXTRAS.length; i++)
      if (over(PNL_X+10+i*EX_GAP, EX_Y_C, EX_W, EX_H)) selExtra = EXTRAS[i];
  }

  // Submit
  if (over(PNL_X+424, BAR_Y, 196, 36)) submitOrder();
}

void keyPressed() {
  if (gameState == S_TITLE        && key == ENTER) { startGame(); return; }
  if (gameState == S_INSTRUCTIONS && key == ESC)   { gameState = S_TITLE; return; }
  if (gameState == S_PLAYING      && (key == ENTER || key == '\n')) submitOrder();
}

boolean over(float x, float y, float w, float h) {
  return mouseX>x && mouseX<x+w && mouseY>y && mouseY<y+h;
}

// ============================================================
//  GAME LOGIC
// ============================================================
void submitOrder() {
  String name = (activeTab==1) ? "Custom Espresso" : selDrink;
  if (name.isEmpty()) return;

  EspressoDrink made   = new EspressoDrink(name, selSize, 0, selShots, selMilk, selSnack, selExtra);
  EspressoDrink needed = currentCustomer.orders.get(currentDrinkIdx);

  if (made.matches(needed)) {
    completedOrders.add(made);   // <- ADD TO ARRAYLIST
    currentDrinkIdx++;
    int total = currentCustomer.orders.size();

    if (currentDrinkIdx >= total) {
      lastPoints = total * 80 + (int)(timer * 2.5);
      score     += lastPoints;
      served++;
      spawnParticles(width/2.0, height/2.0);
      stateTimer = 0; gameState = S_SUCCESS;
    } else {
      midFlashMsg = "\u2713 Drink " + currentDrinkIdx + " done!  Next up \u2192";
      midFlash    = 55;
      resetSelections();
    }
  } else {
    lives--;
    String hint = "Wrong! Need: " + needed.size + " " + needed.name
                + " | " + needed.shots + "sh | " + needed.milkType;
    if (!needed.snack.equals("None")) hint += " | " + needed.snack;
    if (!needed.extra.equals("None")) hint += " | " + needed.extra;
    failMsg = hint; stateTimer = 0; gameState = S_FAIL;
  }
}

void generateCustomer() {
  int maxDrinks = min(4, 1 + served/3);
  int numDrinks = (int)random(1, maxDrinks+1);

  String[] allDrinks = {"Espresso","Americano","Cappuccino","Latte","Flat White","Custom Espresso"};
  String[] snackPool = {"None","None","None","Muffin","Donut","Croissant"};
  String[] extraPool = {"None","None","None","Ice","Choc. Powder","Foam"};

  ArrayList<EspressoDrink> orders = new ArrayList<EspressoDrink>();
  for (int d = 0; d < numDrinks; d++) {
    String rDrink = allDrinks[(int)random(allDrinks.length)];
    String rSize  = SIZES[(int)random(SIZES.length)];
    int    rShots;
    String rMilk;
    String rSnack = snackPool[(int)random(snackPool.length)];
    String rExtra = extraPool[(int)random(extraPool.length)];

    if (rDrink.equals("Custom Espresso")) {
      rShots = (int)random(1, 5);
      rMilk  = MILKS[(int)random(MILKS.length)];
    } else {
      rShots = defaultShots(rDrink);
      // For milk drinks pick Whole/Oat/Soy (not None)
      if (rDrink.equals("Espresso") || rDrink.equals("Americano")) {
        rMilk = "None";
      } else {
        String[] milkDrinkOpts = {"Whole","Oat","Soy"};
        rMilk = milkDrinkOpts[(int)random(milkDrinkOpts.length)];
      }
    }
    orders.add(new EspressoDrink(rDrink, rSize,
               round(random(280,680))/100.0, rShots, rMilk, rSnack, rExtra));
  }

  String name = CUST_NAMES[(int)random(CUST_NAMES.length)];
  currentCustomer = new Customer(130, 400, orders, name);
  timerMax = getBaseTime() * numDrinks;
  timer    = timerMax;
  currentDrinkIdx = 0;
  resetSelections();
}

void resetSelections() {
  selDrink  = "";
  selSize   = "Medium";
  selShots  = 1;
  selMilk   = "Whole";
  selSnack  = "None";
  selExtra  = "None";
  activeTab = 0;
}

void startGame() {
  score = 0; lives = 3; served = 0;
  currentDrinkIdx = 0;
  completedOrders.clear();
  particles.clear();
  generateCustomer();
  gameState = S_PLAYING;
}

float getBaseTime() {
  if (score < 200)  return 15;
  if (score < 500)  return 13;
  if (score < 1000) return 11;
  if (score < 2000) return 9;
  return 7;
}

String getDiffLabel() {
  if (score < 200)  return "Trainee";
  if (score < 500)  return "Barista";
  if (score < 1000) return "Senior";
  if (score < 2000) return "Expert";
  return "Master!";
}

int defaultShots(String name) { return name.equals("Flat White") ? 3 : 2; }
String defaultMilk(String name) {
  return (name.equals("Espresso") || name.equals("Americano")) ? "None" : "Whole";
}

// ============================================================
//  UI WIDGET HELPERS
// ============================================================
void drawDrinkBtn(float x, float y, float w, float h,
                  String name, String emoji, boolean sel) {
  fill(sel ? color(182,105,40) : color(238,222,200));
  stroke(172,145,105); strokeWeight(1.5);
  rect(x,y,w,h,8); noStroke();
  fill(sel ? 255 : 48); textAlign(CENTER);
  textSize(20); text(emoji, x+w/2, y+h/2+2);
  textSize(9);  text(name,  x+w/2, y+h-8);
}

void drawToggle(float x, float y, float w, float h,
                String label, boolean sel) {
  fill(sel ? color(182,105,40) : color(238,222,200));
  stroke(172,145,105); strokeWeight(1.5);
  rect(x,y,w,h,6); noStroke();
  fill(sel ? 255 : 52, sel ? 255 : 30, sel ? 255 : 8);
  textAlign(CENTER); textSize(12);
  text(label, x+w/2, y+h/2+4);
}

void drawSnackBtn(float x, float y, float w, float h,
                  String name, String emoji, boolean sel) {
  fill(sel ? (name.equals("None") ? color(120,100,82) : color(175,98,36)) : color(238,222,200));
  stroke(172,145,105); strokeWeight(1.5);
  rect(x,y,w,h,6); noStroke();
  fill(sel ? 255 : 52, sel ? 255 : 30, sel ? 255 : 8);
  textAlign(CENTER); textSize(13);
  text(emoji + " " + name, x+w/2, y+h/2+5);
}

void drawExtrasBtn(float x, float y, float w, float h,
                   String name, boolean sel) {
  // Use a teal/blue accent colour to distinguish from snacks
  fill(sel ? (name.equals("None") ? color(90,112,105) : color(42,128,148)) : color(238,222,200));
  stroke(sel ? color(28,90,108) : color(172,145,105)); strokeWeight(1.5);
  rect(x,y,w,h,6); noStroke();
  fill(sel ? 255 : 52, sel ? 255 : 30, sel ? 255 : 8);
  textAlign(CENTER); textSize(12);
  text(name, x+w/2, y+h/2+4);
}

void drawPMBtn(float x, float y, float w, float h,
               String sym, boolean isPlus) {
  fill(isPlus ? color(78,158,66) : color(190,70,46));
  stroke(isPlus ? color(52,118,44) : color(142,48,30)); strokeWeight(1.5);
  rect(x,y,w,h,6); noStroke();
  fill(255); textAlign(CENTER); textSize(18);
  text(sym, x+w/2, y+h/2+6);
}

void sectionLabel(String s, float x, float y) {
  fill(72, 42, 12); textAlign(LEFT); textSize(12);
  text(s, x, y);
}
