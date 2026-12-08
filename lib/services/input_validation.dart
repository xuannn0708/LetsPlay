/// Shared validation rules used before submitting authentication forms.
class InputValidation {
  InputValidation._();

  static String? emailError(String value) {
    final email = value.trim();
    if (email.isEmpty) return 'Please enter your email';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? passwordError(String value) {
    if (value.trim().isEmpty) return 'Please enter your password';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? confirmationError(String password, String confirmation) {
    if (confirmation.isEmpty) return 'Please confirm your password';
    if (password != confirmation) return 'Password and confirm do not match.';
    return null;
  }
}
