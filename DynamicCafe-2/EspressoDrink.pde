// ============================================================
//  EspressoDrink.pde  --  SUBCLASS  (extends Beverage)
//  Adds shots, milkType, snack, and extra fields.
// ============================================================

class EspressoDrink extends Beverage {
  int    shots;
  String milkType;
  String snack;   // "None" | "Muffin" | "Donut" | "Croissant"
  String extra;   // "None" | "Ice" | "Choc. Powder" | "Foam"

  EspressoDrink(String name, String size, float price,
                int shots, String milkType, String snack, String extra) {
    super(name, size, price);
    this.shots    = shots;
    this.milkType = milkType;
    this.snack    = (snack == null) ? "None" : snack;
    this.extra    = (extra == null) ? "None" : extra;
  }

  String getDescription() {
    String base = super.getDescription();
    base += " | " + shots + "sh";
    if (!milkType.equalsIgnoreCase("None")) base += " / " + milkType;
    if (!snack.equalsIgnoreCase("None"))    base += " + " + snack;
    if (!extra.equalsIgnoreCase("None"))    base += " + " + extra;
    return base;
  }

  boolean matches(EspressoDrink other) {
    return this.name.equalsIgnoreCase(other.name)          &&
           this.size.equalsIgnoreCase(other.size)          &&
           this.shots == other.shots                       &&
           this.milkType.equalsIgnoreCase(other.milkType)  &&
           this.snack.equalsIgnoreCase(other.snack)        &&
           this.extra.equalsIgnoreCase(other.extra);
  }
}
