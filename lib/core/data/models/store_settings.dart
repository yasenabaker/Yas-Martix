import 'package:yas_martix/core/data/models/user_model.dart';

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

  /// The store's logo uploaded from Settings (a Cloudinary link); empty
  /// means the logo bundled with the app.
  final String logo;

  const StoreSettings({
    this.storeName = "Yas Martix",
    this.taxRate = 10,
    this.shippingFee = 5,
    this.freeShippingOver = 0,
    this.logo = "",
  });

  StoreSettings copyWith({String? logo}) => StoreSettings(
    storeName: storeName,
    taxRate: taxRate,
    shippingFee: shippingFee,
    freeShippingOver: freeShippingOver,
    logo: logo ?? this.logo,
  );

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
    "logo": logo,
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
      logo: UserModel.isPictureUrl(json["logo"] as String? ?? "")
          ? json["logo"] as String
          : "",
    );
  }
}
