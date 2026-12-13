/// One place for how money is shown in the app, e.g. `240.0.asPrice` -> `$240.00`.
/// Change the currency or format here and every screen follows.
extension PriceFormat on num {
  String get asPrice => "\$${toStringAsFixed(2)}";
}
