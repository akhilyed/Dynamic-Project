// ============================================================
//  Customer.pde  –  CLASS
//  Each customer now carries a full order list (1–4 drinks).
// ============================================================

class Customer {
  float  x, y;
  ArrayList<EspressoDrink> orders;   // ← list of drinks wanted
  String customerName;

  // ── Appearance (randomised per-customer) ─────────────────
  color skinCol, shirtCol, hairCol, pantsCol;
  boolean hasGlasses, hasHat;
  int     hairStyle;    // 0 = short, 1 = long, 2 = curly

  // ── Animation ────────────────────────────────────────────
  float enterAnim = 0;
  float bobPhase;

  // ── Constructor ───────────────────────────────────────────
  Customer(float x, float y, ArrayList<EspressoDrink> orders, String name) {
    this.x            = x;
    this.y            = y;
    this.orders       = orders;
    this.customerName = name;

    randomSeed(name.hashCode() & 0x7fffffff);
    skinCol   = color(random(170,250), random(120,200), random(90,165));
    shirtCol  = color(random(30,230),  random(30,230),  random(30,230));
    hairCol   = color(random(10,130),  random(5,80),    random(3,60));
    pantsCol  = color(random(30,100),  random(30,100),  random(40,120));
    hasGlasses = random(1) > 0.58;
    hasHat     = random(1) > 0.70;
    hairStyle  = (int)random(3);
    bobPhase   = random(TWO_PI);
    randomSeed((long)millis());
  }

  // ── Draw animated character ───────────────────────────────
  void drawCharacter(float cx, float cy) {
    enterAnim = min(1.0, enterAnim + 0.035);
    float ease  = 1 - pow(1 - enterAnim, 3);
    float drawY = cy + (1 - ease) * 115;
    float bob   = sin(frameCount * 0.045 + bobPhase) * 2.8;

    pushMatrix();
    translate(cx, drawY + bob);

    // Shadow
    noStroke();
    fill(0, 0, 0, 20 * ease);
    ellipse(0, 84, 54, 12);

    // Legs
    fill(pantsCol);
    rect(-17, 42, 14, 40, 0, 0, 5, 5);
    rect(3,   42, 14, 40, 0, 0, 5, 5);

    // Shoes
    fill(35, 28, 20);
    ellipse(-10, 83, 26, 11);
    ellipse(10,  83, 26, 11);

    // Body / shirt
    fill(shirtCol);
    rect(-25, -20, 50, 64, 9, 9, 0, 0);

    // Arms
    rect(-40, -17, 17, 33, 6);
    rect(23,  -17, 17, 33, 6);

    // Hands
    fill(skinCol);
    ellipse(-31, 19, 18, 18);
    ellipse(31,  19, 18, 18);

    // Neck
    rect(-7, -26, 14, 14);

    // Head
    ellipse(0, -46, 52, 52);

    // Hair
    fill(hairCol);
    if (hairStyle == 0) {
      arc(0, -46, 52, 52, PI + 0.10, TWO_PI - 0.10);
    } else if (hairStyle == 1) {
      arc(0, -46, 52, 52, PI + 0.10, TWO_PI - 0.10);
      rect(-26, -54, 12, 30, 4);
      rect(14,  -54, 12, 30, 4);
    } else {
      arc(0, -46, 58, 58, PI + 0.05, TWO_PI - 0.05);
      ellipse(-22, -56, 18, 18);
      ellipse(22,  -56, 18, 18);
      ellipse(0,   -64, 20, 18);
    }

    // Hat
    if (hasHat) {
      fill(lerpColor(hairCol, color(0), 0.3));
      rect(-18, -74, 36, 22, 3);
      rect(-26, -57, 52, 8,  3);
    }

    // Eyes
    fill(255);
    ellipse(-11, -49, 14, 14);
    ellipse(11,  -49, 14, 14);
    fill(30, 65, 135);
    ellipse(-11, -48, 9, 9);
    ellipse(11,  -48, 9, 9);
    fill(0);
    ellipse(-11, -48, 5, 5);
    ellipse(11,  -48, 5, 5);
    fill(255);
    ellipse(-9, -50, 3, 3);
    ellipse(13, -50, 3, 3);

    // Eyebrows
    stroke(hairCol);
    strokeWeight(2.2);
    line(-16, -59, -6,  -57);
    line( 6,  -57, 16,  -59);
    noStroke();

    // Mouth
    fill(185, 100, 100);
    arc(0, -39, 18, 13, 0.1, PI - 0.1);
    fill(245, 190, 190);
    arc(0, -39, 12, 8,  0.1, PI - 0.1);

    // Glasses
    if (hasGlasses) {
      noFill();
      stroke(40, 24, 10);
      strokeWeight(2);
      rect(-21, -55, 15, 13, 3);
      rect( 6,  -55, 15, 13, 3);
      line(-6,  -48,  6, -48);
      line(-21, -48, -28, -45);
      line( 21, -48,  28, -45);
      noStroke();
    }

    popMatrix();
  }
}
