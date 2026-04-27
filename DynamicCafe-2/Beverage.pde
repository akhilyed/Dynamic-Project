// ============================================================
//  Beverage.pde  –  SUPERCLASS
//  Represents any drink on the menu.
//  EspressoDrink extends this class (see EspressoDrink.pde).
// ============================================================

class Beverage {
  String name;    // e.g. "Latte"
  String size;    // "Small" | "Medium" | "Large"
  float  price;

  // ── Constructor ───────────────────────────────────────────
  Beverage(String name, String size, float price) {
    this.name  = name;
    this.size  = size;
    this.price = price;
  }

  // ── Human-readable description ────────────────────────────
  String getDescription() {
    return size + " " + name + "  ($" + nf(price, 0, 2) + ")";
  }

  // ── Getters ───────────────────────────────────────────────
  String getName()  { return name;  }
  String getSize()  { return size;  }
  float  getPrice() { return price; }
}
