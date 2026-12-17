import '../../l10n/app_localizations.dart';

class Validators {
  static final _emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,4}$');
  static final _usernameRegex = RegExp(r'^[a-zA-Z0-9]+$');
  // Dart RegExp does not support inline (?i); use caseSensitive: false.
  static final _urlPatterns = [
    RegExp(r'(?:https?|ftp)://\S+', caseSensitive: false),
    RegExp(r'\bwww\.\S+', caseSensitive: false),
    RegExp(
      r'\b(?:t\.me|wa\.me|youtu\.be|bit\.ly|tinyurl\.com|goo\.gl)/\S+',
      caseSensitive: false,
    ),
    RegExp(
      r'\b[\w-]+(?:\.[\w-]+)*\.(?:com|net|org|io|co|me|app|dev|info|shop|link|tv|xyz|online|site|sa|ae|eg|ma|tn|dz|lb|jo|kw|qa|bh|om|ly|sd|ye|ps|tr|pk|in|br|de|fr|es|it|ru|uk|us|ca|au|nl|pl|cz|at|ch|be|se|no|fi|gr|pt|jp|kr|cn|id|my|sg|ph|th|vn|za|ng|ke|mx|ar|cl|pe|ve|ec|uy|py|bo)(?:/\S*)?\b',
      caseSensitive: false,
    ),
  ];

  static bool containsUrl(String? text) {
    if (text == null || text.trim().isEmpty) return false;
    return _urlPatterns.any((pattern) => pattern.hasMatch(text));
  }

  static String? email(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.emailRequired;
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return l10n.emailInvalid;
    }
    return null;
  }

  static String? username(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.usernameRequired;
    }
    if (value.length < 3 || value.length > 20) {
      return l10n.usernameLength;
    }
    if (!_usernameRegex.hasMatch(value)) {
      return l10n.usernameChars;
    }
    return null;
  }

  static String? password(String? value, AppLocalizations l10n) {
    if (value == null || value.isEmpty) {
      return l10n.passwordRequired;
    }
    if (value.length < 8) {
      return l10n.passwordMinLength;
    }
    return null;
  }

  static String? confirmPassword(
    String? value,
    String password,
    AppLocalizations l10n,
  ) {
    if (value != password) {
      return l10n.passwordMismatch;
    }
    return null;
  }

  static String? displayName(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.displayNameRequired;
    }
    return null;
  }

  static String? required(String? value, String fieldName, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.fieldRequiredNamed(fieldName);
    }
    return null;
  }

  static String? postContent(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) return null;
    if (containsUrl(value)) {
      return l10n.postLinksNotAllowed;
    }
    return null;
  }
}
