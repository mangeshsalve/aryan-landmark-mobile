/// Lightweight client-side validators shared across forms.
///
/// Client-side validation only improves UX; the backend remains the
/// authoritative source of truth (CLAUDE.md section 13).
abstract final class Validators {
  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
}
