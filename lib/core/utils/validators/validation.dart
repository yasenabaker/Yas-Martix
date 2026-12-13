class YValidator {
  static String? validateEmptyText(String fieldName, String? value) {
    if (value == null || value.trim().isEmpty) {
      return "$fieldName is required";
    }
    return null;
  }

  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return "Email is required";
    }

    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegExp.hasMatch(email)) {
      return "Invalid email address";
    }
    return null;
  }

  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return "Password is required";
    }
    if (password.length < 6) {
      return "Password must be at least 6 characters long.";
    }
    if (!password.contains(RegExp(r"[A-Z]"))) {
      return "Password must contain at least one uppercase letter.";
    }
    if (!password.contains(RegExp(r"[0-9]"))) {
      return "Password must contain at least one number.";
    }
    if (!password.contains(RegExp(r'[!@#\$%^&*(),.?":<>{}]'))) {
      return "Password must contain at least one special character.";
    }
    return null;
  }

  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return "Phone number is required";
    }

    // 10 to 15 digits, an optional leading +, spaces and dashes allowed.
    final digits = value.replaceAll(RegExp(r'[\s-]'), '');
    final phoneRegExp = RegExp(r'^\+?\d{10,15}$');
    if (!phoneRegExp.hasMatch(digits)) {
      return "Enter a valid phone number (10 to 15 digits)";
    }
    return null;
  }
}
