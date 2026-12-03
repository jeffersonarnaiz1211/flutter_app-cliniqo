// WEEK 15 - Forms: validator functions.
//
// A validator takes what the user typed and returns an error message, or null
// when the value is fine. Flutter's TextFormField calls it and shows the
// message under the field. They are plain Dart functions, so they can be unit
// tested without a screen (see test/widget_test.dart).
//
// The rules copy the server's rules (server/util.js). Checking here gives the
// student instant feedback; the server still checks again, because the app is
// never the only way to reach the API.

typedef Validator = String? Function(String? value);

/// The field must not be empty or only spaces.
Validator notEmpty(String label) =>
    (value) => (value ?? '').trim().isEmpty ? 'Enter $label.' : null;

/// A person's name: letters, spaces, dots, apostrophes and hyphens.
Validator personName(String label) => (value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Enter $label.';
  if (!RegExp(r"^[\p{L}][\p{L} .'\-]*$", unicode: true).hasMatch(text)) {
    return '$label can only contain letters, spaces, dots, apostrophes '
        'and hyphens.';
  }
  return null;
};

/// "2024-00123" or nine digits, like the server accepts.
String? studentNumber(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Enter your student number.';
  if (!RegExp(r'^(\d{4}-\d{5}|\d{9})$').hasMatch(text)) {
    return 'Student numbers look like 2024-00123 or 424005074.';
  }
  return null;
}

/// New password: 8 to 72 characters with at least one letter and one number.
String? newPassword(String? value) {
  final text = value ?? '';
  if (text.isEmpty) return 'Enter a password.';
  if (text.length < 8) return 'Password must be at least 8 characters.';
  if (text.length > 72) return 'Password is too long (maximum 72 characters).';
  if (!RegExp(r'[A-Za-z]').hasMatch(text) || !RegExp(r'\d').hasMatch(text)) {
    return 'Password must include at least one letter and one number.';
  }
  return null;
}

/// The second password box must match the first. [original] is a function
/// (not a value) so it reads what is typed at the moment of checking.
Validator sameAs(String Function() original) => (value) {
  if ((value ?? '').isEmpty) return 'Confirm your password.';
  return value == original() ? null : 'Passwords do not match.';
};
