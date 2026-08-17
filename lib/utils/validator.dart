class Validators {
  // 1. Name Validation (e.g., "John Doe")
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 3) {
      return 'Name must be at least 3 characters';
    }
    if (value.length > 50) {
      return 'Name is too long';
    }
    // Regex: Allow letters, spaces, and hyphens only (No numbers or symbols)
    final nameExp = RegExp(r"^[a-zA-Z\s-]+$");
    if (!nameExp.hasMatch(value)) {
      return 'Name can only contain letters';
    }
    return null; // Return null means "Valid"
  }

  // 2. Email Validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    // Standard Email Regex
    final emailExp = RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
    if (!emailExp.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  // 3. Password Validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  // 4. Amount Validation (Money)
  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Amount is required';
    }
    final amount = double.tryParse(value);
    if (amount == null) {
      return 'Please enter a valid number';
    }
    if (amount <= 0) {
      return 'Amount must be greater than 0';
    }
    return null;
  }
}