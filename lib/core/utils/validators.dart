class Validators {
  Validators._();

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Citizen name is required';
    if (text.length < 3) return 'Name must be at least 3 characters';
    if (!RegExp(r"^[A-Za-z .']+$").hasMatch(text)) {
      return 'Name can contain only letters';
    }
    return null;
  }

  static String? mobile(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Mobile number is required';
    if (!RegExp(r'^\d{10}$').hasMatch(text)) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  /// Used for dropdowns (client, ward, category) and the sentiment chip.
  static String? required(Object? value, String fieldName) {
    if (value == null || (value is String && value.trim().isEmpty)) {
      return 'Please select $fieldName';
    }
    return null;
  }

  static String? notes(String? value) {
    if ((value ?? '').length > 300) {
      return 'Notes can be at most 300 characters';
    }
    return null; // notes are optional
  }
}