/// The store's money settings, kept at `settings/store` and edited on the
/// admin's Settings page. Before the admin saves any, these defaults (the
/// course's 10% tax and $5 shipping) are used.
class StoreSettings {
  final String storeName;

  /// Percent of the subtotal, e.g. 14 for Egypt's VAT.
  final double taxRate;
  final double shippingFee;

  /// Orders with this subtotal or more ship free; 0 means never.
  final double freeShippingOver;

  const StoreSettings({
    this.storeName = "Yas Martix",
    this.taxRate = 10,
    this.shippingFee = 5,
    this.freeShippingOver = 0,
  });

  static double _round(double v) => double.parse(v.toStringAsFixed(2));

  double shippingFor(double subtotal) {
    if (subtotal <= 0) return 0;
    if (freeShippingOver > 0 && subtotal >= freeShippingOver) return 0;
    return shippingFee;
  }

  double taxFor(double subtotal) => _round(subtotal * taxRate / 100);

  Map<String, dynamic> toJson() => {
    "storeName": storeName,
    "taxRate": taxRate,
    "shippingFee": shippingFee,
    "freeShippingOver": freeShippingOver,
  };

  factory StoreSettings.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const StoreSettings();
    double number(String key, double fallback) =>
        (json[key] as num?)?.toDouble() ?? fallback;
    return StoreSettings(
      storeName: json["storeName"] as String? ?? "Yas Martix",
      taxRate: number("taxRate", 10),
      shippingFee: number("shippingFee", 5),
      freeShippingOver: number("freeShippingOver", 0),
    );
  }
}
