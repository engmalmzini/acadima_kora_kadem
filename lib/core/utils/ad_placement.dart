/// قواعد مواضع الإعلانات داخل التطبيق.
abstract final class AdPlacement {
  static const Set<int> rewardedMilestoneDays = {5, 10, 15, 20, 25, 30};

  /// عرض *اختياري* لإعلان المكافأة عند الدخول للتمرين.
  /// يجب أن يبقى التمرين متاحاً حتى لو رفض المستخدم المشاهدة.
  /// - التمرين الثاني (index 1) في كل يوم
  /// - التمرين الأول (index 0) في الأيام 5، 10، 15، 20، 25، 30
  static bool requiresRewardedOnExerciseEntry(
    int dayNumber,
    int exerciseIndex,
  ) {
    if (exerciseIndex == 1) return true;
    if (exerciseIndex == 0 && rewardedMilestoneDays.contains(dayNumber)) {
      return true;
    }
    return false;
  }

  /// إعلان بيني عند الانتقال لتمرين تالٍ — ما عدا التمارين التي تتطلب مكافأة.
  static bool shouldShowInterstitialOnExerciseTransition(
    int dayNumber,
    int nextExerciseIndex,
  ) {
    return !requiresRewardedOnExerciseEntry(dayNumber, nextExerciseIndex);
  }

  /// إعلان بيني بين أسئلة اختبار التقييم (بعد كل سؤال ما عدا الأخير).
  static bool shouldShowInterstitialOnRatingQuestion({
    required int currentIndex,
    required int total,
  }) {
    return currentIndex >= 1 && currentIndex < total;
  }
}
