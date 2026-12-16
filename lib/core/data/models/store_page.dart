/// A text page of the store (privacy policy, terms, help...), kept at
/// `pages/{id}`, written in the admin panel and read in the app.
///
/// The body is plain text: blank lines separate paragraphs and a line
/// starting with "# " is a heading.
class StorePage {
  final String id;
  final String title;
  final String body;
  final DateTime? updatedAt;

  const StorePage({
    required this.id,
    required this.title,
    required this.body,
    this.updatedAt,
  });

  static const int maxTitle = 80;
  static const int maxBody = 20000;

  Map<String, dynamic> toJson() => {"title": title, "body": body};

  factory StorePage.fromJson(String id, Map<String, dynamic>? json) {
    final fallback = defaults[id];
    final title = (json?["title"] as String?)?.trim() ?? "";
    final body = (json?["body"] as String?)?.trim() ?? "";
    return StorePage(
      id: id,
      title: title.isEmpty ? fallback?.title ?? id : title,
      body: body.isEmpty ? fallback?.body ?? "" : body,
    );
  }

  StorePage copyWith({String? title, String? body}) =>
      StorePage(id: id, title: title ?? this.title, body: body ?? this.body);

  /// The pages, in menu order.
  static const List<String> ids = [
    "help",
    "shipping",
    "privacy",
    "terms",
    "about",
  ];

  /// Shown until the store saves its own text. Sample wording for a
  /// demo store: the owner should have it reviewed before going live.
  static const Map<String, StorePage> defaults = {
    "help": StorePage(
      id: "help",
      title: "Help & Support",
      body: '''# How do I place an order?
Add products to your cart, open the cart and tap Checkout. Choose your address and payment method, then confirm.

# Can I change or cancel my order?
While the order is Pending you can ask us to change or cancel it. Once it is Shipped it can be returned instead (see Shipping & Returns).

# How do promo codes work?
Type the code at checkout and tap Apply. The discount shows in the order summary before you confirm. Some codes need a minimum order.

# How do I contact you?
Email support@yasmartix.com or call 0100 000 0000, Saturday to Thursday, 10 am to 8 pm (Cairo time).''',
    ),
    "shipping": StorePage(
      id: "shipping",
      title: "Shipping & Returns",
      body: '''# Delivery
We deliver all over Egypt. Orders in Cairo and Giza usually arrive in 2-3 working days, other governorates in 3-5 working days.

# Shipping fees
The fee is shown at checkout before you pay. Orders above the free-shipping amount ship free.

# Returns
You can return an unused item in its original packaging within 14 days of delivery. Contact support with your order number and we will arrange the pickup.

# Refunds
Refunds go back to the original payment method within 7-14 days after we receive the item.''',
    ),
    "privacy": StorePage(
      id: "privacy",
      title: "Privacy Policy",
      body: '''# What we collect
Your name, email, phone number and delivery addresses, and the orders you place. We do not store your card number.

# Why we use it
To deliver your orders, contact you about them, and keep your account secure.

# Who sees it
Only our team and the delivery company that brings your order. We never sell your data.

# Your choices
You can edit your profile and addresses in the app at any time, and you can delete your account from your profile.

# Contact
Questions about your data: privacy@yasmartix.com''',
    ),
    "terms": StorePage(
      id: "terms",
      title: "Terms of Use",
      body: '''# Your account
Keep your password private. You are responsible for orders placed from your account.

# Prices and stock
Prices are in US dollars and include the taxes shown at checkout. If an item runs out after you order it, we tell you and refund it.

# Orders
An order is confirmed when its status changes to Processing. We may cancel an order with a wrong price or suspected fraud and refund it in full.

# Reviews
Reviews must be honest and about the product. We may remove reviews that are abusive or off-topic.

# Changes
We may update these terms. The date of the latest change is shown in the app.''',
    ),
    "about": StorePage(
      id: "about",
      title: "About Yas Martix",
      body:
          '''Yas Martix is an online store for shoes, clothes, electronics and more, from brands you know.

# Our promise
Original products, clear prices, fast delivery, and real people to help when you need them.

# Find us
support@yasmartix.com
Cairo, Egypt''',
    ),
  };
}
