/// مفاتيح المراكز الداخلية — تُخزَّن في SharedPreferences وتُترجم عند العرض.
class PositionKeys {
  PositionKeys._();

  static const goalkeeper = 'goalkeeper';
  static const defender = 'defender';
  static const midfielder = 'midfielder';
  static const forward = 'forward';

  static const all = [goalkeeper, defender, midfielder, forward];

  static String? keyFromArabicLabel(String position) {
    switch (position) {
      case 'حارس مرمى':
        return goalkeeper;
      case 'مدافع':
        return defender;
      case 'لاعب وسط':
        return midfielder;
      case 'مهاجم':
        return forward;
      default:
        return null;
    }
  }

  static String normalize(String? value) {
    if (value == null || value.isEmpty) return midfielder;
    if (all.contains(value)) return value;
    return keyFromArabicLabel(value) ?? midfielder;
  }
}
