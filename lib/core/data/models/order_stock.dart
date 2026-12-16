import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/models/order_item_model.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// When an order takes stock off the shelves (SEC-05).
///
/// The course never touches stock. Here the pieces leave the stock when the
/// admin confirms the order (processing, shipped or delivered) and come back
/// if it is cancelled after that. A pending order holds nothing, so a
/// customer cannot lock stock by placing orders they never pay for.
class OrderStock {
  OrderStock._();

  static bool holdsStock(OrderStatus status) =>
      status == OrderStatus.processing ||
      status == OrderStatus.shipped ||
      status == OrderStatus.delivered;

  /// -1: take the items from stock, +1: put them back, 0: nothing.
  static int direction(OrderStatus from, OrderStatus to) {
    final before = holdsStock(from), after = holdsStock(to);
    if (before == after) return 0;
    return after ? -1 : 1;
  }

  /// [product] after [sign] × the order's pieces of it (also the units
  /// sold). Throws when the stock is not enough.
  static ProductModel apply(
    ProductModel product,
    List<OrderItemModel> items,
    int sign,
  ) {
    final lines = items.where((i) => i.productId == product.id).toList();
    if (lines.isEmpty || sign == 0) return product;
    var variations = [...product.variations];
    var stock = product.stock;
    var sold = product.soldQuantity;
    for (final line in lines) {
      final change = sign * line.quantity;
      if (product.isVariable) {
        final index = variations.indexWhere(
          (v) => v.matches(line.color, line.size),
        );
        if (index == -1) {
          throw AppException(
            '"${product.title}" no longer sells ${_option(line)}.',
          );
        }
        final left = variations[index].stock + change;
        if (left < 0) throw _notEnough(product, line, variations[index].stock);
        variations[index] = variations[index].copyWith(stock: left);
      } else {
        if (stock + change < 0) throw _notEnough(product, line, stock);
        stock += change;
      }
      sold = (sold - change).clamp(0, 1 << 31).toInt();
    }
    if (product.isVariable) {
      stock = variations.fold(0, (sum, v) => sum + v.stock);
    }
    return product.copyWith(
      stock: stock,
      variations: variations,
      soldQuantity: sold,
    );
  }

  static String _option(OrderItemModel line) =>
      [line.color, line.size].whereType<String>().join(" / ");

  static AppException _notEnough(
    ProductModel product,
    OrderItemModel line,
    int available,
  ) {
    final option = _option(line);
    return AppException(
      'Not enough stock of "${product.title}"'
      '${option.isEmpty ? "" : " ($option)"}: '
      "the order needs ${line.quantity}, $available left.",
    );
  }
}

/// A line of an order whose price does not match the catalogue.
class PriceIssue {
  final String message;
  const PriceIssue(this.message);
}

/// The phone sends the prices of an order; the security rules can only
/// check that the totals add up (SEC-05). Before confirming, the admin
/// panel compares every line with the catalogue's current price.
class OrderPriceCheck {
  OrderPriceCheck._();

  /// [coupons] by code: a discount must come from a real code and match
  /// what that code gives on the order's subtotal.
  static List<PriceIssue> check(
    OrderModel order,
    List<ProductModel> catalog, {
    Map<String, CouponModel> coupons = const {},
    StoreSettings? settings,
  }) {
    final byId = {for (final p in catalog) p.id: p};
    final issues = <PriceIssue>[];
    var subtotal = 0.0;
    for (final item in order.items) {
      subtotal += item.totalPrice;
      final product = byId[item.productId];
      if (product == null) {
        issues.add(PriceIssue('"${item.title}" is not in the catalogue.'));
        continue;
      }
      final expected = product.finalPriceFor(item.color, item.size);
      if ((expected - item.unitPrice).abs() > 0.009) {
        issues.add(
          PriceIssue(
            '"${item.title}" was ordered at \$${item.unitPrice.toStringAsFixed(2)}; '
            "the store price is \$${expected.toStringAsFixed(2)}.",
          ),
        );
      }
    }
    if ((subtotal - order.subtotal).abs() > 0.009) {
      issues.add(
        PriceIssue(
          "The subtotal (\$${order.subtotal.toStringAsFixed(2)}) is not the "
          "sum of the lines (\$${subtotal.toStringAsFixed(2)}).",
        ),
      );
    }
    if (settings != null) {
      final shipping = settings.shippingFor(order.subtotal);
      final tax = settings.taxFor(order.subtotal);
      if ((shipping - order.shippingFee).abs() > 0.009) {
        issues.add(
          PriceIssue(
            "Shipping is \$${order.shippingFee.toStringAsFixed(2)}; the store's "
            "settings give \$${shipping.toStringAsFixed(2)}.",
          ),
        );
      }
      if ((tax - order.taxFee).abs() > 0.011) {
        issues.add(
          PriceIssue(
            "Tax is \$${order.taxFee.toStringAsFixed(2)}; the store's "
            "settings give \$${tax.toStringAsFixed(2)}.",
          ),
        );
      }
    }
    if (order.discount > 0) {
      final coupon = coupons[order.couponCode];
      if (order.couponCode.isEmpty) {
        issues.add(
          PriceIssue(
            "A discount of \$${order.discount.toStringAsFixed(2)} without a promo code.",
          ),
        );
      } else if (coupon == null) {
        issues.add(
          PriceIssue('The promo code "${order.couponCode}" does not exist.'),
        );
      } else {
        final expected = coupon.discountFor(order.subtotal, order.orderDate);
        if ((expected - order.discount).abs() > 0.009) {
          issues.add(
            PriceIssue(
              '"${coupon.code}" gives \$${expected.toStringAsFixed(2)} on this '
              "order, not \$${order.discount.toStringAsFixed(2)}.",
            ),
          );
        }
      }
    }
    return issues;
  }
}
