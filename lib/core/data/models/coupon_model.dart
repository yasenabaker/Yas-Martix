import 'package:cloud_firestore/cloud_firestore.dart';

enum CouponType { percent, fixed }

/// A promo code, stored at `coupons/{CODE}` (the code is the document id,
/// so two coupons can never share a code).
class CouponModel {
  final String code;
  final CouponType type;

  /// Percent (1-90) or an amount of money.
  final double value;

  /// The subtotal needed to use it; 0 means any order.
  final double minimumOrder;
  final bool active;

  /// Null means it never expires.
  final DateTime? expiresAt;
  final DateTime? createdAt;

  const CouponModel({
    required this.code,
    required this.type,
    required this.value,
    this.minimumOrder = 0,
    this.active = true,
    this.expiresAt,
    this.createdAt,
  });

  static String normalize(String code) => code.trim().toUpperCase();

  bool isExpired(DateTime now) => expiresAt != null && now.isAfter(expiresAt!);

  /// Why it can't be used on [subtotal] now, or null when it can.
  String? problemFor(double subtotal, DateTime now) {
    if (!active) return "This code is not active";
    if (isExpired(now)) return "This code has expired";
    if (subtotal < minimumOrder) {
      return "Needs an order of \$${minimumOrder.toStringAsFixed(0)} or more";
    }
    return null;
  }

  /// The money off [subtotal]: never more than the subtotal, and 0 when
  /// the coupon can't be used.
  double discountFor(double subtotal, DateTime now) {
    if (problemFor(subtotal, now) != null) return 0;
    final off = type == CouponType.percent ? subtotal * value / 100 : value;
    return double.parse((off > subtotal ? subtotal : off).toStringAsFixed(2));
  }

  /// "10% off" or "$15 off".
  String get label => type == CouponType.percent
      ? "${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)}% off"
      : "\$${value.toStringAsFixed(value % 1 == 0 ? 0 : 2)} off";

  Map<String, dynamic> toJson() => {
    "type": type.name,
    "value": value,
    "minimumOrder": minimumOrder,
    "active": active,
    "expiresAt": expiresAt == null ? null : Timestamp.fromDate(expiresAt!),
  };

  factory CouponModel.fromJson(String code, Map<String, dynamic> json) {
    DateTime? date(Object? v) => switch (v) {
      Timestamp t => t.toDate(),
      DateTime d => d,
      _ => null,
    };
    return CouponModel(
      code: code,
      type: json["type"] == "fixed" ? CouponType.fixed : CouponType.percent,
      value: (json["value"] as num? ?? 0).toDouble(),
      minimumOrder: (json["minimumOrder"] as num? ?? 0).toDouble(),
      active: json["active"] as bool? ?? true,
      expiresAt: date(json["expiresAt"]),
      createdAt: date(json["createdAt"]),
    );
  }

  CouponModel copyWith({String? code, bool? active, DateTime? createdAt}) =>
      CouponModel(
        code: code ?? this.code,
        type: type,
        value: value,
        minimumOrder: minimumOrder,
        active: active ?? this.active,
        expiresAt: expiresAt,
        createdAt: createdAt ?? this.createdAt,
      );
}
