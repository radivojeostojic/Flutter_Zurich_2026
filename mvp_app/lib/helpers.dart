import 'constants.dart';

/// Mixed utility bag — discount logic, formatting, validation all in one file.
/// The talk mentions: "Where does the cart feature live?"
/// One developer answers "helpers.dart, because that's where the discount
/// calculation ended up."

String formatPrice(double price) {
  return '$currencySymbol ${price.toStringAsFixed(2)}';
}

bool validateEmail(String email) {
  return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
}

double calculateDiscount(double price, double? discountPercent) {
  if (discountPercent == null || discountPercent <= 0) return price;
  return price * (1 - discountPercent / 100);
}

String formatOrderStatus(String status) {
  switch (status) {
    case 'pending':
      return 'Pending';
    case 'paid':
      return 'Payment received';
    case 'shipped':
      return 'On its way';
    case 'delivered':
      return 'Delivered';
    default:
      return status;
  }
}

bool isValidSwissPostcode(String postcode) {
  return RegExp(r'^\d{4}$').hasMatch(postcode);
}
