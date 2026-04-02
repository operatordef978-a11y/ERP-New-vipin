class AppValidator {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) return 'Enter a valid email';
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'Phone number is required';
    final phoneRegex = RegExp(r'^\d{10}$');
    if (!phoneRegex.hasMatch(value)) return 'Enter a 10-digit phone number';
    return null;
  }

  static String? validateEnrollmentId(String? value) {
    if (value == null || value.isEmpty) return 'Enrollment ID is required';
    // Format validation based on institution type could be added here
    return null;
  }

  static String sanitizeInput(String input) {
    // Basic sanitization: strip HTML tags and leading/trailing whitespace
    return input.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '').trim();
  }
}
