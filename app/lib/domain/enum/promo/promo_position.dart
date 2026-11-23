enum PromoPosition {
  homeTop,
  homeBottom,
  calcTop,
  calcBottom,
  hero,
  sidebar,
  popup;

  static PromoPosition? fromString(String? value) {
    if (value == null) return null;
    final clean = value.trim().toLowerCase();
    return PromoPosition.values
        .where((e) => e.name.toLowerCase() == clean)
        .firstOrNull;
  }
}

