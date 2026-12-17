import 'package:flutter/material.dart';

import '../core/constants/app_info.dart';
import 'app_translations.dart';

class AppLocalizations {
  AppLocalizations(this._languageCode);

  final String _languageCode;

  static String currentLanguageCode = 'ar';

  static void updateOverlay(Locale locale) {
    currentLanguageCode = locale.languageCode;
  }

  static AppLocalizations get current => forLanguage(currentLanguageCode);

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static AppLocalizations forLanguage(String code) {
    if (code == 'en' ||
        code == 'fr' ||
        code == 'es' ||
        code == 'de' ||
        code == 'it' ||
        code == 'tr' ||
        code == 'pt' ||
        code == 'zh' ||
        code == 'ko' ||
        code == 'ja' ||
        code == 'ru' ||
        code == 'id' ||
        code == 'hi' ||
        code == 'vi') {
      return AppLocalizations(code);
    }
    return AppLocalizations('ar');
  }

  Map<String, String> get _s {
    switch (_languageCode) {
      case 'en':
        return AppTranslations.en;
      case 'fr':
        return AppTranslations.fr;
      case 'es':
        return AppTranslations.es;
      case 'de':
        return AppTranslations.de;
      case 'it':
        return AppTranslations.it;
      case 'tr':
        return AppTranslations.tr;
      case 'pt':
        return AppTranslations.pt;
      case 'zh':
        return AppTranslations.zh;
      case 'ko':
        return AppTranslations.ko;
      case 'ja':
        return AppTranslations.ja;
      case 'ru':
        return AppTranslations.ru;
      case 'id':
        return AppTranslations.id;
      case 'hi':
        return AppTranslations.hi;
      case 'vi':
        return AppTranslations.vi;
      default:
        return AppTranslations.ar;
    }
  }

  String _t(String key) =>
      _s[key] ?? AppTranslations.en[key] ?? AppTranslations.ar[key] ?? key;

  String _fmt(String key, Map<String, Object> params) {
    var value = _t(key);
    params.forEach((k, v) {
      value = value.replaceAll('{$k}', '$v');
    });
    return value;
  }

  // App
  String get appName => _t('appName');
  String get version => _t('version');

  // Positions
  String positionLabel(String key) => _t('position_$key');
  String get goalkeeper => positionLabel('goalkeeper');
  String get defender => positionLabel('defender');
  String get midfielder => positionLabel('midfielder');
  String get forward => positionLabel('forward');

  // Ranks
  String get rankBeginner => _t('rankBeginner');
  String get rankAmateur => _t('rankAmateur');
  String get rankIntermediate => _t('rankIntermediate');
  String get rankProfessional => _t('rankProfessional');
  String get rankStar => _t('rankStar');
  String rankFromPoints(int points) {
    if (points < 100) return rankBeginner;
    if (points < 300) return rankAmateur;
    if (points < 600) return rankIntermediate;
    if (points < 1000) return rankProfessional;
    return rankStar;
  }

  // Auth errors
  String get invalidCredentials => _t('invalidCredentials');
  String get wrongPassword => _t('wrongPassword');
  String get accountSuspended => _t('accountSuspended');
  String get usernameAvailable => _t('usernameAvailable');
  String get usernameReserved => _t('usernameReserved');
  String get googleSignInFailed => _t('googleSignInFailed');
  String get appleSignInFailed => _t('appleSignInFailed');
  String get googleSignInDeveloperError => _t('googleSignInDeveloperError');
  String get googleNoEmail => _t('googleNoEmail');

  // Guest posts
  String get guestPostsClaimTitle => _t('guestPostsClaimTitle');
  String guestPostsClaimBody(int count) =>
      _fmt('guestPostsClaimBody', {'count': count});
  String get guestPostsClaimYes => _t('guestPostsClaimYes');
  String get guestPostsClaimNo => _t('guestPostsClaimNo');
  String guestPostsLinked(int count) =>
      _fmt('guestPostsLinked', {'count': count});
  String get guestPostsKeptAnonymous => _t('guestPostsKeptAnonymous');
  String get linkGuestPostsSettingTitle => _t('linkGuestPostsSettingTitle');
  String get linkGuestPostsSettingSubtitle =>
      _t('linkGuestPostsSettingSubtitle');
  String linkGuestPostsSettingSubtitleWithCount(int count) =>
      _fmt('linkGuestPostsSettingSubtitleWithCount', {'count': count});
  String get linkGuestPostsEnabled => _t('linkGuestPostsEnabled');
  String get linkGuestPostsDisabled => _t('linkGuestPostsDisabled');

  // Guest participation
  String get participationIntroTitle => _t('participationIntroTitle');
  String get participationIntroBody => _t('participationIntroBody');
  String get continueAsGuest => _t('continueAsGuest');
  String get loginOrRegister => _t('loginOrRegister');
  String get guestSetupTitle => _t('guestSetupTitle');
  String get guestSetupSubtitle => _t('guestSetupSubtitle');
  String get guestDisplayNameLabel => _t('guestDisplayNameLabel');
  String get follow => _t('follow');
  String get unfollow => _t('unfollow');
  String get followers => _t('followers');
  String get following => _t('following');
  String get joinCircle => _t('joinCircle');
  String get leaveCircle => _t('leaveCircle');
  String get inTheirCircle => _t('inTheirCircle');
  String get theirCircles => _t('theirCircles');
  String get mutualTraining => _t('mutualTraining');
  String get emptyCircle => _t('emptyCircle');
  String get emptyFollowing => _t('emptyFollowing');
  String get guestAccountNote => _t('guestAccountNote');
  String get setPasswordTitle => _t('setPasswordTitle');
  String get setPasswordSubtitle => _t('setPasswordSubtitle');
  String get setPasswordCta => _t('setPasswordCta');
  String get setPasswordSuccess => _t('setPasswordSuccess');
  String get setPasswordFailed => _t('setPasswordFailed');
  String get setPasswordOnlyGuest => _t('setPasswordOnlyGuest');
  String get guestAnonymousRequired => _t('guestAnonymousRequired');
  String get emailAlreadyInUse => _t('emailAlreadyInUse');
  String get guestNeedsPasswordToLogin => _t('guestNeedsPasswordToLogin');

  // Media
  String get videoWarningTitle => _t('videoWarningTitle');
  String get videoWarningBody => _t('videoWarningBody');
  String get compressingMedia => _t('compressingMedia');
  String get uploadingImage => _t('uploadingImage');
  String get uploadingVideo => _t('uploadingVideo');
  String get videoTooLong => _t('videoTooLong');

  // Navigation
  String get navTraining => _t('navTraining');
  String get navCommunity => _t('navCommunity');
  String get navProfile => _t('navProfile');
  String get navAdmin => _t('navAdmin');
  String get navSettings => _t('navSettings');

  // Settings
  String get settingsTitle => _t('settingsTitle');
  String get settingsYourSettings => _t('settingsYourSettings');
  String get settingsCustomize => _t('settingsCustomize');
  String get settingsTrainingSection => _t('settingsTrainingSection');
  String get settingsTrainingSectionSub => _t('settingsTrainingSectionSub');
  String get settingsPlanLevel => _t('settingsPlanLevel');
  String get settingsCurrentPosition => _t('settingsCurrentPosition');
  String get settingsPositionQuiz => _t('settingsPositionQuiz');
  String get settingsPositionQuizSub => _t('settingsPositionQuizSub');
  String get settingsChangePosition => _t('settingsChangePosition');
  String get settingsChangePositionSub => _t('settingsChangePositionSub');
  String get settingsResetProgress => _t('settingsResetProgress');
  String get settingsResetProgressSub => _t('settingsResetProgressSub');
  String get resetProgressTitle => _t('resetProgressTitle');
  String resetProgressMessage(String position, String level) =>
      _fmt('resetProgressMessage', {'position': position, 'level': level});
  String get resetProgressConfirm => _t('resetProgressConfirm');
  String get resetProgressSuccess => _t('resetProgressSuccess');
  String get settingsDeleteAccount => _t('settingsDeleteAccount');
  String get settingsDeleteAccountSub => _t('settingsDeleteAccountSub');
  String get deleteAccountTitle => _t('deleteAccountTitle');
  String get deleteAccountMessage => _t('deleteAccountMessage');
  String get deleteAccountConfirm => _t('deleteAccountConfirm');
  String get deleteAccountSuccess => _t('deleteAccountSuccess');
  String get deleteAccountRequiresReauth => _t('deleteAccountRequiresReauth');
  String get authTermsConsentPrefix => _t('authTermsConsentPrefix');
  String get authTermsPrivacyLink => _t('authTermsPrivacyLink');
  String get authTermsAnd => _t('authTermsAnd');
  String get authTermsTermsLink => _t('authTermsTermsLink');
  String get settingsTerms => _t('settingsTerms');
  String get settingsTermsSub => _t('settingsTermsSub');
  String get settingsTrainingPlan => _t('settingsTrainingPlan');
  String trainingPlanDaysSubtitle(int days) =>
      _fmt('settingsTrainingPlanSub', {'days': days});
  String get settingsAboutSection => _t('settingsAboutSection');
  String get settingsAboutUs => _t('settingsAboutUs');
  String get settingsAboutUsSub => _t('settingsAboutUsSub');
  String get settingsPrivacy => _t('settingsPrivacy');
  String get settingsPrivacySub => _t('settingsPrivacySub');
  String get settingsPositionsAvailable => _t('settingsPositionsAvailable');
  String get settingsPositionsAvailableSub =>
      _t('settingsPositionsAvailableSub');
  String get settingsRankSystem => _t('settingsRankSystem');
  String get settingsRankSystemSub => _t('settingsRankSystemSub');
  String get settingsAccountSection => _t('settingsAccountSection');
  String get settingsLogin => _t('settingsLogin');
  String get settingsLoginSub => _t('settingsLoginSub');
  String get settingsRegister => _t('settingsRegister');
  String get settingsRegisterSub => _t('settingsRegisterSub');
  String get settingsMyProfile => _t('settingsMyProfile');
  String get settingsMyProfileSub => _t('settingsMyProfileSub');
  String get settingsEditProfile => _t('settingsEditProfile');
  String get settingsLogout => _t('settingsLogout');
  String get settingsBackToTraining => _t('settingsBackToTraining');
  String get settingsLogoutSub => _t('settingsLogoutSub');
  String get settingsContinueGuestSub => _t('settingsContinueGuestSub');
  String get languageTitle => _t('languageTitle');
  String get languageArabic => _t('languageArabic');
  String get languageEnglish => _t('languageEnglish');
  String get languageFrench => _t('languageFrench');
  String get languageSpanish => _t('languageSpanish');
  String get languageGerman => _t('languageGerman');
  String get languageItalian => _t('languageItalian');
  String get languageTurkish => _t('languageTurkish');
  String get languagePortuguese => _t('languagePortuguese');
  String get languageChinese => _t('languageChinese');
  String get languageKorean => _t('languageKorean');
  String get languageJapanese => _t('languageJapanese');
  String get languageRussian => _t('languageRussian');
  String get languageIndonesian => _t('languageIndonesian');
  String get languageHindi => _t('languageHindi');
  String get languageVietnamese => _t('languageVietnamese');

  // Auth screens
  String get loginTitle => _t('loginTitle');
  String get loginWelcome => _t('loginWelcome');
  String get loginSubtitle => _t('loginSubtitle');
  String get emailOrUsername => _t('emailOrUsername');
  String get password => _t('password');
  String get loginButton => _t('loginButton');
  String get noAccountRegister => _t('noAccountRegister');
  String get registerTitle => _t('registerTitle');
  String get registerWelcome => _t('registerWelcome');
  String get registerSubtitle => _t('registerSubtitle');
  String get registerSetupPhotoHint => _t('registerSetupPhotoHint');
  String get email => _t('email');
  String get username => _t('username');
  String get displayName => _t('displayName');
  String get confirmPassword => _t('confirmPassword');
  String get photoSelected => _t('photoSelected');
  String get uploadPhotoOptional => _t('uploadPhotoOptional');
  String get positionLabelField => _t('positionLabelField');
  String get choosePosition => _t('choosePosition');
  String get createAccountButton => _t('createAccountButton');
  String registerFailed(String error) =>
      _fmt('registerFailed', {'error': error});
  String get fieldRequired => _t('fieldRequired');

  // Validators
  String get emailRequired => _t('emailRequired');
  String get emailInvalid => _t('emailInvalid');
  String get usernameRequired => _t('usernameRequired');
  String get usernameLength => _t('usernameLength');
  String get usernameChars => _t('usernameChars');
  String get passwordRequired => _t('passwordRequired');
  String get passwordMinLength => _t('passwordMinLength');
  String get passwordMismatch => _t('passwordMismatch');
  String get displayNameRequired => _t('displayNameRequired');
  String fieldRequiredNamed(String fieldName) =>
      _fmt('fieldRequiredNamed', {'field': fieldName});

  // Training levels
  String trainingLevelLabel(String key) => _t('level_${key}_label');
  String trainingLevelDescription(String key) =>
      _t('level_${key}_description');
  String trainingLevelDuration(String key) => _t('level_${key}_duration');

  // Post categories
  String postCategoryLabel(String key) => _t('postCat_${key}_label');
  String postCategoryFilterLabel(String key) =>
      _t('postCat_${key}_filter');
  String postCategoryHint(String key) => _t('postCat_${key}_hint');

  // Helpers
  String formatDuration(int seconds) {
    if (seconds >= 60) {
      final mins = seconds ~/ 60;
      final secs = seconds % 60;
      if (secs == 0) return durationMinutes(mins);
      return '$mins:${secs.toString().padLeft(2, '0')}';
    }
    return durationSeconds(seconds);
  }

  String durationMinutes(int mins) =>
      _fmt('durationMinutes', {'mins': mins});
  String durationSeconds(int secs) =>
      _fmt('durationSeconds', {'secs': secs});
  String formatSetsReps(int sets, int reps) {
    if (reps == 0) return _t('oneSet');
    return '$sets × $reps';
  }

  String displayPosition(String stored) {
    final key = AppTranslations.normalizePositionKey(stored);
    return positionLabel(key);
  }

  String displayRank(String stored, {int? points}) {
    if (points != null) return rankFromPoints(points);
    return stored;
  }

  // Difficulty
  String get difficultyEasy => _t('difficultyEasy');
  String get difficultyMedium => _t('difficultyMedium');
  String get difficultyHard => _t('difficultyHard');
  String difficultyLabel(String key) {
    switch (key) {
      case 'easy':
        return difficultyEasy;
      case 'hard':
        return difficultyHard;
      default:
        return difficultyMedium;
    }
  }

  String get muscleGroupWarmup => _t('muscleGroupWarmup');

  // Exercises
  String exerciseName(String code) {
    final names = switch (_languageCode) {
      'en' => AppTranslations.exerciseNamesEn,
      'fr' => AppTranslations.exerciseNamesFr,
      'es' => AppTranslations.exerciseNamesEs,
      'de' => AppTranslations.exerciseNamesDe,
      'it' => AppTranslations.exerciseNamesIt,
      'tr' => AppTranslations.exerciseNamesTr,
      'pt' => AppTranslations.exerciseNamesPt,
      'zh' => AppTranslations.exerciseNamesZh,
      'ko' => AppTranslations.exerciseNamesKo,
      'ja' => AppTranslations.exerciseNamesJa,
      'ru' => AppTranslations.exerciseNamesRu,
      'id' => AppTranslations.exerciseNamesId,
      'hi' => AppTranslations.exerciseNamesHi,
      'vi' => AppTranslations.exerciseNamesVi,
      _ => AppTranslations.exerciseNamesAr,
    };
    return names[code] ?? _t('defaultExerciseName');
  }

  String exerciseDescription(String code) {
    final desc = switch (_languageCode) {
      'en' => AppTranslations.exerciseDescriptionsEn,
      'fr' => AppTranslations.exerciseDescriptionsFr,
      'es' => AppTranslations.exerciseDescriptionsEs,
      'de' => AppTranslations.exerciseDescriptionsDe,
      'it' => AppTranslations.exerciseDescriptionsIt,
      'tr' => AppTranslations.exerciseDescriptionsTr,
      'pt' => AppTranslations.exerciseDescriptionsPt,
      'zh' => AppTranslations.exerciseDescriptionsZh,
      'ko' => AppTranslations.exerciseDescriptionsKo,
      'ja' => AppTranslations.exerciseDescriptionsJa,
      'ru' => AppTranslations.exerciseDescriptionsRu,
      'id' => AppTranslations.exerciseDescriptionsId,
      'hi' => AppTranslations.exerciseDescriptionsHi,
      'vi' => AppTranslations.exerciseDescriptionsVi,
      _ => AppTranslations.exerciseDescriptionsAr,
    };
    return desc[code] ?? _t('defaultExerciseDescription');
  }

  static String? videoCodeFromAsset(String videoAsset) {
    final match = RegExp(r'/([a-zA-Z0-9_]+)\.mp4$').firstMatch(videoAsset);
    return match?.group(1);
  }

  // Training days
  String trainingDayTitle(int day) {
    final titles = switch (_languageCode) {
      'en' => AppTranslations.trainingDayTitlesEn,
      'fr' => AppTranslations.trainingDayTitlesFr,
      'es' => AppTranslations.trainingDayTitlesEs,
      'de' => AppTranslations.trainingDayTitlesDe,
      'it' => AppTranslations.trainingDayTitlesIt,
      'tr' => AppTranslations.trainingDayTitlesTr,
      'pt' => AppTranslations.trainingDayTitlesPt,
      'zh' => AppTranslations.trainingDayTitlesZh,
      'ko' => AppTranslations.trainingDayTitlesKo,
      'ja' => AppTranslations.trainingDayTitlesJa,
      'ru' => AppTranslations.trainingDayTitlesRu,
      'id' => AppTranslations.trainingDayTitlesId,
      'hi' => AppTranslations.trainingDayTitlesHi,
      'vi' => AppTranslations.trainingDayTitlesVi,
      _ => AppTranslations.trainingDayTitlesAr,
    };
    if (day < 1 || day > titles.length) return _t('trainingDayDefault');
    return titles[day - 1];
  }

  String trainingDayFocus(int day) {
    if (day <= 7) return _t('trainingFocusWeek1');
    if (day <= 14) return _t('trainingFocusWeek2');
    if (day <= 21) return _t('trainingFocusWeek3');
    return _t('trainingFocusWeek4');
  }

  // Position quiz
  String quizQuestion(int index) => _t('quiz_${index}_question');
  String quizSubtitle(int index) => _t('quiz_${index}_subtitle');
  String quizOption(int qIndex, int oIndex) =>
      _t('quiz_${qIndex}_option_$oIndex');
  String positionQuizDescription(String positionKey) =>
      _t('positionDesc_$positionKey');
  String get positionQuizDefaultDesc => _t('positionDesc_default');
  String get quizResultTitle => _t('quizResultTitle');
  String get quizScreenTitle => _t('quizScreenTitle');
  String get quizYourPosition => _t('quizYourPosition');
  String get quizApplySettings => _t('quizApplySettings');
  String get quizApplyOnboarding => _t('quizApplyOnboarding');
  String get quizChooseManual => _t('quizChooseManual');

  // Onboarding
  String get welcomeTitle => _t('welcomeTitle');
  String get changePositionTitle => _t('changePositionTitle');
  String get chooseNewPosition => _t('chooseNewPosition');
  String get choosePositionOnboarding => _t('choosePositionOnboarding');
  String get positionUpdateHint => _t('positionUpdateHint');
  String get positionCustomizeHint => _t('positionCustomizeHint');
  String get takePositionQuiz => _t('takePositionQuiz');
  String get savePosition => _t('savePosition');
  String get trainingLevelTitle => _t('trainingLevelTitle');
  String get trainingLevelSettingsTitle => _t('trainingLevelSettingsTitle');
  String get changePlanLevel => _t('changePlanLevel');
  String get choosePlanLevel => _t('choosePlanLevel');
  String get planLevelHint => _t('planLevelHint');
  String get planLevelOnboardingHint => _t('planLevelOnboardingHint');
  String get continueButton => _t('continueButton');
  String get selectLevelFirst => _t('selectLevelFirst');

  // Training home
  String get todayTraining => _t('todayTraining');
  String get completedCheck => _t('completedCheck');
  String dayNumber(int day) => _fmt('dayNumber', {'day': day});
  String get startTodayTraining => _t('startTodayTraining');
  String get reviewTraining => _t('reviewTraining');
  String get halfDayDone => _t('halfDayDone');
  String get exercisesLabel => _t('exercisesLabel');
  String get minutesLabel => _t('minutesLabel');
  String get dayLabel => _t('dayLabel');
  String get warmupSection => _t('warmupSection');
  String get positionExercisesSection => _t('positionExercisesSection');
  String get dayCompleteTitle => _t('dayCompleteTitle');
  String get dayCompleteBody => _t('dayCompleteBody');
  String get ok => _t('ok');
  String get shareInCommunity => _t('shareInCommunity');

  // Common
  String get cancel => _t('cancel');
  String get understoodContinue => _t('understoodContinue');
  String get player => _t('player');
  String copySuccess(String text) => _fmt('copySuccess', {'text': text});
  String get linkOpenFailed => _t('linkOpenFailed');

  // Language
  String get localeArabicLabel => languageArabic;
  String get localeEnglishLabel => languageEnglish;
  String get localeFrenchLabel => languageFrench;
  String get localeSpanishLabel => languageSpanish;
  String get localeGermanLabel => languageGerman;
  String get localeItalianLabel => languageItalian;
  String get localeTurkishLabel => languageTurkish;
  String get localePortugueseLabel => languagePortuguese;
  String get localeChineseLabel => languageChinese;
  String get localeKoreanLabel => languageKorean;
  String get localeJapaneseLabel => languageJapanese;
  String get localeRussianLabel => languageRussian;
  String get localeIndonesianLabel => languageIndonesian;
  String get localeHindiLabel => languageHindi;
  String get localeVietnameseLabel => languageVietnamese;

  String languageLabelForCode(String code) {
    switch (code) {
      case 'en':
        return languageEnglish;
      case 'fr':
        return languageFrench;
      case 'es':
        return languageSpanish;
      case 'de':
        return languageGerman;
      case 'it':
        return languageItalian;
      case 'tr':
        return languageTurkish;
      case 'pt':
        return languagePortuguese;
      case 'zh':
        return languageChinese;
      case 'ko':
        return languageKorean;
      case 'ja':
        return languageJapanese;
      case 'ru':
        return languageRussian;
      case 'id':
        return languageIndonesian;
      case 'hi':
        return languageHindi;
      case 'vi':
        return languageVietnamese;
      default:
        return languageArabic;
    }
  }

  // Extended UI
  String get splashTagline => _t('splashTagline');
  String get haveAccountLogin => _t('haveAccountLogin');
  String get continueWithGoogle => _t('continueWithGoogle');
  String get continueWithApple => _t('continueWithApple');
  String get orDivider => _t('orDivider');
  String get savePositionAndStart => _t('savePositionAndStart');
  String get positionQuizHint => _t('positionQuizHint');
  String get fullAccountSignedIn => _t('fullAccountSignedIn');
  String get profileUpdated => _t('profileUpdated');
  String profileUpdateFailed(String error) =>
      _fmt('profileUpdateFailed', {'error': error});
  String get saveChanges => _t('saveChanges');
  String get editProfileTitle => _t('editProfileTitle');
  String appVersionFooter(String appName, String version) =>
      _fmt('appVersionFooter', {'appName': appName, 'version': version});
  String get communityTitle => _t('communityTitle');
  String get newPost => _t('newPost');
  String get newPostTitle => _t('newPostTitle');
  String get chooseContentType => _t('chooseContentType');
  String get postType => _t('postType');
  String get postTypeHelp => _t('postTypeHelp');
  String get publish => _t('publish');
  String get imageLabel => _t('imageLabel');
  String get videoLabel => _t('videoLabel');
  String get confirmUpload => _t('confirmUpload');
  String get mediaPrepFailedImage => _t('mediaPrepFailedImage');
  String get mediaPrepFailedVideo => _t('mediaPrepFailedVideo');
  String get noFileToUpload => _t('noFileToUpload');
  String get mustLoginOrGuest => _t('mustLoginOrGuest');
  String get postPublishedReview => _t('postPublishedReview');
  String get postLinksNotAllowed => _t('postLinksNotAllowed');
  String postFailed(String error) => _fmt('postFailed', {'error': error});
  String noPostsInCategory(String category) =>
      _fmt('noPostsInCategory', {'category': category});
  String get beFirstToShare => _t('beFirstToShare');
  String get showAll => _t('showAll');
  String get failedLoadPosts => _t('failedLoadPosts');
  String get retrying => _t('retrying');
  String get retry => _t('retry');
  String get firestorePermissionError => _t('firestorePermissionError');
  String firestoreIndexError(String details) =>
      _fmt('firestoreIndexError', {'details': details});
  String get checkInternetError => _t('checkInternetError');
  String get guestCreated => _t('guestCreated');
  String guestCreateFailed(String error) =>
      _fmt('guestCreateFailed', {'error': error});
  String guestLocalCreated(String error) =>
      _fmt('guestLocalCreated', {'error': error});
  String get signInOrGuestToParticipate => _t('signInOrGuestToParticipate');
  String get editPost => _t('editPost');
  String get postText => _t('postText');
  String get save => _t('save');
  String get postUpdated => _t('postUpdated');
  String commentSendFailed(String error) =>
      _fmt('commentSendFailed', {'error': error});
  String get likeRequiresAccount => _t('likeRequiresAccount');
  String get rewardedAdTitle => _t('rewardedAdTitle');
  String rewardedAdBody(int points) =>
      _fmt('rewardedAdBody', {'points': points});
  String get rewardedAdWatch => _t('rewardedAdWatch');
  String get rewardedAdSkip => _t('rewardedAdSkip');
  String rewardedAdEarned(int points) =>
      _fmt('rewardedAdEarned', {'points': points});
  String get postDetails => _t('postDetails');
  String get postNotFound => _t('postNotFound');
  String get editPostTooltip => _t('editPostTooltip');
  String commentsCount(int count) => _fmt('commentsCount', {'count': count});
  String get noCommentsYet => _t('noCommentsYet');
  String get beFirstComment => _t('beFirstComment');
  String replyTo(String name) => _fmt('replyTo', {'name': name});
  String get writeReply => _t('writeReply');
  String get addComment => _t('addComment');
  String get like => _t('like');
  String get reply => _t('reply');
  String get loginToLikeComments => _t('loginToLikeComments');
  String viewReplies(int count) => _fmt('viewReplies', {'count': count});
  String get hideReplies => _t('hideReplies');
  String get replyingAsBanner => _t('replyingAsBanner');
  String get pushJoinedCircleTitle => _t('pushJoinedCircleTitle');
  String pushJoinedCircleBody(String name) =>
      _fmt('pushJoinedCircleBody', {'name': name});
  String get pushLikedPostTitle => _t('pushLikedPostTitle');
  String pushLikedPostBody(String name) =>
      _fmt('pushLikedPostBody', {'name': name});
  String get pushLikedCommentTitle => _t('pushLikedCommentTitle');
  String pushLikedCommentBody(String name) =>
      _fmt('pushLikedCommentBody', {'name': name});
  String get pushCommentedTitle => _t('pushCommentedTitle');
  String pushCommentedBody(String name) =>
      _fmt('pushCommentedBody', {'name': name});
  String get pushRepliedTitle => _t('pushRepliedTitle');
  String pushRepliedBody(String name) =>
      _fmt('pushRepliedBody', {'name': name});
  String get pushNewPostTitle => _t('pushNewPostTitle');
  String pushNewPostBody(String name) =>
      _fmt('pushNewPostBody', {'name': name});
  String get myProfile => _t('myProfile');
  String get settingsTooltip => _t('settingsTooltip');
  String get loadingProfile => _t('loadingProfile');
  String get trainingDaysLabel => _t('trainingDaysLabel');
  String get postsLabel => _t('postsLabel');
  String get pointsLabel => _t('pointsLabel');
  String get planProgress => _t('planProgress');
  String get editProfile => _t('editProfile');
  String get communityNav => _t('communityNav');
  String get myPosts => _t('myPosts');
  String get noPostsYet => _t('noPostsYet');
  String get shareInCommunityPrompt => _t('shareInCommunityPrompt');
  String get createPost => _t('createPost');
  String get failedLoadYourPosts => _t('failedLoadYourPosts');
  String genericError(String error) => _fmt('genericError', {'error': error});
  String exercisesCompleted(int done, int total) =>
      _fmt('exercisesCompleted', {'done': done, 'total': total});
  String get exerciseTitle => _t('exerciseTitle');
  String get exerciseNotFound => _t('exerciseNotFound');
  String dayLabelShort(int day) => _fmt('dayLabelShort', {'day': day});
  String get exerciseCompleted => _t('exerciseCompleted');
  String get canRedoExercise => _t('canRedoExercise');
  String get timerEndedConfirm => _t('timerEndedConfirm');
  String get followVideoTimer => _t('followVideoTimer');
  String get skipToNext => _t('skipToNext');
  String get skipBackToList => _t('skipBackToList');
  String get redoExercise => _t('redoExercise');
  String get exerciseDoneCheck => _t('exerciseDoneCheck');
  String get exerciseFinishedCheck => _t('exerciseFinishedCheck');
  String dayTrainingAppBar(int day) => _fmt('dayTrainingAppBar', {'day': day});
  String get warmupSubtitle => _t('warmupSubtitle');
  String get positionExercisesSubtitle => _t('positionExercisesSubtitle');
  String get dayAutoComplete => _t('dayAutoComplete');
  String get halfDayRemaining => _t('halfDayRemaining');
  String get completeExercisesToFinish => _t('completeExercisesToFinish');
  String greeting(String name) => _fmt('greeting', {'name': name});
  String levelDayHeader(String level, int day) =>
      _fmt('levelDayHeader', {'level': level, 'day': day});
  String get timerDone => _t('timerDone');
  String get timerRemaining => _t('timerRemaining');
  String exerciseProgress(int current, int total) =>
      _fmt('exerciseProgress', {'current': current, 'total': total});
  String get progressTitle => _t('progressTitle');
  String get completedDays => _t('completedDays');
  String get remainingDays => _t('remainingDays');
  String get fullPlan => _t('fullPlan');
  String get todayExercises => _t('todayExercises');
  String get guestBadge => _t('guestBadge');
  String get adminDashboard => _t('adminDashboard');
  String get adminLoginTitle => _t('adminLoginTitle');
  String get adminLoginSubtitle => _t('adminLoginSubtitle');
  String get adminUsername => _t('adminUsername');
  String get adminPassword => _t('adminPassword');
  String get adminLoginButton => _t('adminLoginButton');
  String get adminLoginFailed => _t('adminLoginFailed');
  String get settingsAdminPanel => _t('settingsAdminPanel');
  String get settingsAdminPanelSub => _t('settingsAdminPanelSub');
  String get adminAllPostsTab => _t('adminAllPostsTab');
  String get adminUsersTab => _t('adminUsersTab');
  String get adminAdsTab => _t('adminAdsTab');
  String get adminAdsTitle => _t('adminAdsTitle');
  String get adminAdsSubtitle => _t('adminAdsSubtitle');
  String get adminAdsEnabledLabel => _t('adminAdsEnabledLabel');
  String get adminAdsOnHint => _t('adminAdsOnHint');
  String get adminAdsOffHint => _t('adminAdsOffHint');
  String get adminAppDisabledLabel => _t('adminAppDisabledLabel');
  String get adminAppDisabledOnHint => _t('adminAppDisabledOnHint');
  String get adminAppDisabledOffHint => _t('adminAppDisabledOffHint');
  String get adminConfigSaved => _t('adminConfigSaved');
  String get adminConfigFailed => _t('adminConfigFailed');
  String get adminRemoteControlsTitle => _t('adminRemoteControlsTitle');
  String get settingsSearchHint => _t('settingsSearchHint');
  String get settingsSearchNoResults => _t('settingsSearchNoResults');
  String get adminEditPost => _t('adminEditPost');
  String get adminEditUser => _t('adminEditUser');
  String get adminSuspendUser => _t('adminSuspendUser');
  String get adminNoPosts => _t('adminNoPosts');
  String get adminNoUsers => _t('adminNoUsers');
  String get adminLoadFailed => _t('adminLoadFailed');
  String get adminPublishRulesHint => _t('adminPublishRulesHint');
  String get adminUsePanelHint => _t('adminUsePanelHint');
  String get adminFirebaseSetupRequired => _t('adminFirebaseSetupRequired');
  String get adminPendingTab => _t('adminPendingTab');
  String get adminSuspendedTab => _t('adminSuspendedTab');
  String get noPendingPosts => _t('noPendingPosts');
  String get noSuspendedAccounts => _t('noSuspendedAccounts');
  String get liftSuspension => _t('liftSuspension');
  String adminQueueItem(String postId) =>
      _fmt('adminQueueItem', {'postId': postId});
  String adminQueueReason(String reason) =>
      _fmt('adminQueueReason', {'reason': reason});
  String get postKept => _t('postKept');
  String get postDeleted => _t('postDeleted');
  String get reviewPost => _t('reviewPost');
  String postAuthor(String name) => _fmt('postAuthor', {'name': name});
  String get keepPost => _t('keepPost');
  String get deletePost => _t('deletePost');
  String get aboutTitle => _t('aboutTitle');
  String get aboutIntro => _t('aboutIntro');
  String get aboutVisionTitle => _t('aboutVisionTitle');
  String get aboutVisionBody => _t('aboutVisionBody');
  String get aboutFeaturesTitle => _t('aboutFeaturesTitle');
  String get aboutFeaturesBody => _t('aboutFeaturesBody');
  String get aboutBullet1 => _t('aboutBullet1');
  String get aboutBullet2 => _t('aboutBullet2');
  String get aboutBullet3 => _t('aboutBullet3');
  String get aboutBullet4 => _t('aboutBullet4');
  String get aboutBullet5 => _t('aboutBullet5');
  String get aboutFeature1Title => _t('aboutFeature1Title');
  String get aboutFeature1Sub => _t('aboutFeature1Sub');
  String get aboutFeature2Title => _t('aboutFeature2Title');
  String get aboutFeature2Sub => _t('aboutFeature2Sub');
  String get aboutFeature3Title => _t('aboutFeature3Title');
  String get aboutFeature3Sub => _t('aboutFeature3Sub');
  String get aboutFeature4Title => _t('aboutFeature4Title');
  String get aboutFeature4Sub => _t('aboutFeature4Sub');
  String get aboutDeveloper => _t('aboutDeveloper');
  String get aboutAdsTitle => _t('aboutAdsTitle');
  String get aboutAdsBody => _t('aboutAdsBody');
  String get contactWhatsApp => _t('contactWhatsApp');
  String get contactTelegram => _t('contactTelegram');
  String get contactEmail => _t('contactEmail');
  String get privacyTitle => _t('privacyTitle');
  String get privacyIntroTitle => _t('privacyIntroTitle');
  String privacyIntroBody(String appName) =>
      _fmt('privacyIntroBody', {'appName': appName});
  String privacyLastUpdated(String date) =>
      _fmt('privacyLastUpdated', {'date': date});
  String get privacyS1Title => _t('privacyS1Title');
  String get privacyS1Body => _t('privacyS1Body');
  String get privacyS2Title => _t('privacyS2Title');
  String get privacyS2Body => _t('privacyS2Body');
  String get privacyS2B1 => _t('privacyS2B1');
  String get privacyS2B2 => _t('privacyS2B2');
  String get privacyS2B3 => _t('privacyS2B3');
  String get privacyS2B4 => _t('privacyS2B4');
  String get privacyS2B5 => _t('privacyS2B5');
  String get privacyS2B6 => _t('privacyS2B6');
  String get privacyS3Title => _t('privacyS3Title');
  String get privacyS3Body => _t('privacyS3Body');
  String get privacyS3B1 => _t('privacyS3B1');
  String get privacyS3B2 => _t('privacyS3B2');
  String get privacyS3B3 => _t('privacyS3B3');
  String get privacyS3B4 => _t('privacyS3B4');
  String get privacyS3B5 => _t('privacyS3B5');
  String get privacyS4Title => _t('privacyS4Title');
  String get privacyS4Body => _t('privacyS4Body');
  String get privacyS5Title => _t('privacyS5Title');
  String get privacyS5Body => _t('privacyS5Body');
  String get privacyS6Title => _t('privacyS6Title');
  String get privacyS6Body => _t('privacyS6Body');
  String get privacyS7Title => _t('privacyS7Title');
  String get privacyS7Body => _t('privacyS7Body');
  String get privacyS7B1 => _t('privacyS7B1');
  String get privacyS7B2 => _t('privacyS7B2');
  String get privacyS7B3 => _t('privacyS7B3');
  String get privacyS7B4 => _t('privacyS7B4');
  String get privacyS8Title => _t('privacyS8Title');
  String get privacyS8Body => _t('privacyS8Body');
  String get privacyS9Title => _t('privacyS9Title');
  String get privacyS9Body => _t('privacyS9Body');
  String get privacyS10Title => _t('privacyS10Title');
  String get privacyS10Body => _t('privacyS10Body');
  String get privacyS11Title => _t('privacyS11Title');
  String privacyS11Body(String developer) =>
      _fmt('privacyS11Body', {'developer': developer});
  String get termsTitle => _t('termsTitle');
  String get termsIntroTitle => _t('termsIntroTitle');
  String termsIntroBody(String appName) =>
      _fmt('termsIntroBody', {'appName': appName});
  String termsLastUpdated(String date) =>
      _fmt('termsLastUpdated', {'date': date});
  String get termsS1Title => _t('termsS1Title');
  String get termsS1Body => _t('termsS1Body');
  String get termsS2Title => _t('termsS2Title');
  String get termsS2Body => _t('termsS2Body');
  String get termsS2B1 => _t('termsS2B1');
  String get termsS2B2 => _t('termsS2B2');
  String get termsS2B3 => _t('termsS2B3');
  String get termsS2B4 => _t('termsS2B4');
  String get termsS3Title => _t('termsS3Title');
  String get termsS3Body => _t('termsS3Body');
  String get termsS4Title => _t('termsS4Title');
  String get termsS4Body => _t('termsS4Body');
  String get termsS5Title => _t('termsS5Title');
  String get termsS5Body => _t('termsS5Body');
  String get adminAutoReview => _t('adminAutoReview');
  String unlinkedCount(int count) => _fmt('unlinkedCount', {'count': count});
  String get motivationKeepGoing => _t('motivationKeepGoing');
  String get motivationHalfway => _t('motivationHalfway');
  String get motivationChampion => _t('motivationChampion');
  String get calendarTitle => _t('calendarTitle');
  String dayInvalidRange(int total) =>
      _fmt('dayInvalidRange', {'total': total});
  String get settingsLoading => _t('settingsLoading');
  String get guestPostsLinkedToName => _t('guestPostsLinkedToName');
  String get later => _t('later');
  String get optionalPhoto => _t('optionalPhoto');
  String get guestDefaultName => _t('guestDefaultName');
  String get startParticipating => _t('startParticipating');
  String planLevelDaysIndependent(int days) =>
      _fmt('planLevelDaysIndependent', {'days': days});
  String planLevelDaysOnboarding(int days) =>
      _fmt('planLevelDaysOnboarding', {'days': days});
  String get saveLevel => _t('saveLevel');
  String get nextChoosePosition => _t('nextChoosePosition');
  String get motivationTipTitle => _t('motivationTipTitle');
  String motivationTip(int index) => _t('motivationTip$index');
  String get calendarJourneyTitle => _t('calendarJourneyTitle');
  String get calendarPickDaySubtitle => _t('calendarPickDaySubtitle');
  String get calendarLegendCurrent => _t('calendarLegendCurrent');
  String get calendarLegendCompleted => _t('calendarLegendCompleted');
  String get calendarLegendUpcoming => _t('calendarLegendUpcoming');
  String get nextExerciseLabel => _t('nextExerciseLabel');
  String setsGroups(int sets) => _fmt('setsGroups', {'sets': sets});
  String exercisesInDayCount(int count) =>
      _fmt('exercisesInDayCount', {'count': count});
  String communityPostsSubtitle(int count) =>
      _fmt('communityPostsSubtitle', {'count': count});
  String likesAndComments(int likes, int comments) =>
      _fmt('likesAndComments', {'likes': likes, 'comments': comments});
  String get continueTraining => _t('continueTraining');
  String fullPlanDaysCount(int days) =>
      _fmt('fullPlanDaysCount', {'days': days});
  String dayProgressPercent(int percent) =>
      _fmt('dayProgressPercent', {'percent': percent});
  String rankYour(String rank) => _fmt('rankYour', {'rank': rank});
  String get rankMaxReached => _t('rankMaxReached');
  String rankNext(String rank) => _fmt('rankNext', {'rank': rank});
  String rankPointsCount(int points) =>
      _fmt('rankPointsCount', {'points': points});
  String rankPointsToNext(int points) =>
      _fmt('rankPointsToNext', {'points': points});
  String get buildAthleteProfile => _t('buildAthleteProfile');
  String get loginToSaveProgress => _t('loginToSaveProgress');
  String get noAccountNoProgress => _t('noAccountNoProgress');
  String get userNotFound => _t('userNotFound');
  String get personalNameLabel => _t('personalNameLabel');
  String get positionFieldLabel => _t('positionFieldLabel');
  String get developerLabel => _t('developerLabel');
  String get developerName => _t('developerName');
  String get developerRole => _t('developerRole');
  String get privacyUpdatedDate => _t('privacyUpdatedDate');
  String adminUidLabel(String uid) => _fmt('adminUidLabel', {'uid': uid});
  String get firestorePostsIndexSteps => _t('firestorePostsIndexSteps');
  String get firestoreIndexLinkHint => _t('firestoreIndexLinkHint');
  String contactEmailSubject(String appName) =>
      _fmt('contactEmailSubject', {'appName': appName});
  String get aboutAdsContactTitle => _t('aboutAdsContactTitle');
  String get aboutAdsContactBody => _t('aboutAdsContactBody');
  String durationMinutesShort(int mins) =>
      _fmt('durationMinutesShort', {'mins': mins});
  String remainingExercises(int count) =>
      _fmt('remainingExercises', {'count': count});
  String get communityWaitingTitle => _t('communityWaitingTitle');
  String get communityEmptyBody => _t('communityEmptyBody');
  String get createFirstPost => _t('createFirstPost');
  String get postCopyrightFlag => _t('postCopyrightFlag');
  String get videoPlaybackFailed => _t('videoPlaybackFailed');
  String get videoNotDownloaded => _t('videoNotDownloaded');
  String get downloadVideo => _t('downloadVideo');
  String get downloadingVideo => _t('downloadingVideo');
  String get compressImageFailed => _t('compressImageFailed');
  String get compressVideoFailed => _t('compressVideoFailed');
  String get videoProcessFailed => _t('videoProcessFailed');
  String get uploadTimeoutError => _t('uploadTimeoutError');
  String uploadAuthFailed(String message) =>
      _fmt('uploadAuthFailed', {'message': message});
  String uploadHttpFailed(int status, String message) =>
      _fmt('uploadHttpFailed', {'status': status, 'message': message});
  String get uploadInvalidResponse => _t('uploadInvalidResponse');
  String get uploadFileFailed => _t('uploadFileFailed');
  String get uploadNoUrl => _t('uploadNoUrl');
  String uploadConnectionFailed(String error) =>
      _fmt('uploadConnectionFailed', {'error': error});
  String get uploadConfigEndpoint => _t('uploadConfigEndpoint');
  String get uploadConfigApiKey => _t('uploadConfigApiKey');
  String get emptyCommentError => _t('emptyCommentError');
  String get copyrightReportReason => _t('copyrightReportReason');
  String get copyrightQueueReason => _t('copyrightQueueReason');

  String get ratingTestTitle => _t('ratingTestTitle');
  String get ratingTestCta => _t('ratingTestCta');
  String get ratingAdBadge => _t('ratingAdBadge');
  String get ratingAdTitle => _t('ratingAdTitle');
  String get ratingAdBody => _t('ratingAdBody');
  String get ratingAdCta => _t('ratingAdCta');
  String get ratingAdPendingBadge => _t('ratingAdPendingBadge');
  String get ratingAdPendingTitle => _t('ratingAdPendingTitle');
  String get ratingAdPendingBody => _t('ratingAdPendingBody');
  String get ratingAdPendingCta => _t('ratingAdPendingCta');
  String get ratingAdResultBadge => _t('ratingAdResultBadge');
  String get ratingAdResultTitle => _t('ratingAdResultTitle');
  String get ratingAdResultBody => _t('ratingAdResultBody');
  String get ratingAdResultCta => _t('ratingAdResultCta');
  String get ratingAdSubmittedBadge => _t('ratingAdSubmittedBadge');
  String get ratingAdSubmittedTitle => _t('ratingAdSubmittedTitle');
  String get ratingAdSubmittedCta => _t('ratingAdSubmittedCta');
  String get ratingTestSendFailed => _t('ratingTestSendFailed');
  String get ratingGoHome => _t('ratingGoHome');
  String get ratingTestIntro =>
      _fmt('ratingTestIntro', {'handle': AppInfo.instagramHandle});
  String get ratingTestRulesTitle => _t('ratingTestRulesTitle');
  String get ratingTestRulesBody =>
      _fmt('ratingTestRulesBody', {'handle': AppInfo.instagramHandle});
  String get ratingTestTermsTitle => _t('ratingTestTermsTitle');
  String get ratingTestTermsBody =>
      _fmt('ratingTestTermsBody', {'handle': AppInfo.instagramHandle});
  String get ratingTestTermsAgree => _t('ratingTestTermsAgree');
  String get ratingTestStart => _t('ratingTestStart');
  String ratingTestQuestionOf(int current, int total) =>
      _fmt('ratingTestQuestionOf', {'current': current, 'total': total});
  String get ratingTestMarkDone => _t('ratingTestMarkDone');
  String get ratingTestNext => _t('ratingTestNext');
  String get ratingTestFinish => _t('ratingTestFinish');
  String get ratingTestSendTitle => _t('ratingTestSendTitle');
  String get ratingTestSendBody => _t('ratingTestSendBody');
  String get ratingTestIgOptional => _t('ratingTestIgOptional');
  String get ratingTestIgOptionalHint =>
      _fmt('ratingTestIgOptionalHint', {'handle': AppInfo.instagramHandle});
  String get ratingTestNameMustMatch => _t('ratingTestNameMustMatch');
  String ratingTestReadyMessage({
    required String name,
    required String username,
    required String code,
  }) =>
      _fmt('ratingTestReadyMessage', {
        'name': name,
        'username': username,
        'code': code,
      });
  String get ratingTestCopyDetails => _t('ratingTestCopyDetails');
  String get ratingTestOpenInstagram => _t('ratingTestOpenInstagram');
  String get ratingTestIgConfirmTitle => _t('ratingTestIgConfirmTitle');
  String get ratingTestIgConfirmBody =>
      _fmt('ratingTestIgConfirmBody', {'handle': AppInfo.instagramHandle});
  String get ratingTestIgConfirmButton => _t('ratingTestIgConfirmButton');
  String get ratingTestIgCopiedHint => _t('ratingTestIgCopiedHint');
  String get ratingTestSubmit => _t('ratingTestSubmit');
  String get ratingTestReviewTitle => _t('ratingTestReviewTitle');
  String get ratingTestReviewBody => _t('ratingTestReviewBody');
  String get ratingTestSubmitted => _t('ratingTestSubmitted');
  String ratingTestCooldown(int days) =>
      _fmt('ratingTestCooldown', {'days': days});
  String get ratingTestPending => _t('ratingTestPending');
  String get ratingTestLoginRequired => _t('ratingTestLoginRequired');
  String get ratingTestCopied => _t('ratingTestCopied');
  String get ratingCardTitle => _t('ratingCardTitle');
  String get ratingCardReady => _t('ratingCardReady');
  String get ratingCardSharePost => _t('ratingCardSharePost');
  String get ratingCardShareInstagram => _t('ratingCardShareInstagram');
  String get ratingCardWaiting => _t('ratingCardWaiting');
  String get ratingCardRewardedTitle => _t('ratingCardRewardedTitle');
  String get ratingCardRewardedBody => _t('ratingCardRewardedBody');
  String get ratingCardRewardedWatch => _t('ratingCardRewardedWatch');
  String get ratingPostPrivate => _t('ratingPostPrivate');
  String get ratingMakePublic => _t('ratingMakePublic');
  String get ratingMadePublic => _t('ratingMadePublic');
  String get adminRatingTests => _t('adminRatingTests');
  String get adminRatingEmpty => _t('adminRatingEmpty');
  String get adminRatingLoadFailed => _t('adminRatingLoadFailed');
  String get adminRatingSubmitted => _t('adminRatingSubmitted');
  String get adminRatingPendingReview => _t('adminRatingPendingReview');
  String get adminRatingPublished => _t('adminRatingPublished');
  String get adminRatingRejected => _t('adminRatingRejected');
  String get adminRatingScores => _t('adminRatingScores');
  String get adminRatingOverall => _t('adminRatingOverall');
  String get adminRatingOverallHint => _t('adminRatingOverallHint');
  String get adminRatingFillAll => _t('adminRatingFillAll');
  String get ratingProfileTitle => _t('ratingProfileTitle');
  String get adminRatingGenerate => _t('adminRatingGenerate');
  String get adminRatingApprove => _t('adminRatingApprove');
  String get adminRatingReject => _t('adminRatingReject');
  String get adminRatingPickPhoto => _t('adminRatingPickPhoto');
  String get adminRatingDownloadPhoto => _t('adminRatingDownloadPhoto');
  String get adminRatingPhotoSaved => _t('adminRatingPhotoSaved');
  String get adminRatingNoPhoto => _t('adminRatingNoPhoto');
  String get adminRatingPhotoFailed => _t('adminRatingPhotoFailed');
  String get adminRatingPickCard => _t('adminRatingPickCard');
  String get adminRatingPickCardHint => _t('adminRatingPickCardHint');
  String get adminRatingSendImage => _t('adminRatingSendImage');
  String get adminRatingSent => _t('adminRatingSent');
  String get adminRatingGenerated => _t('adminRatingGenerated');
  String get adminRatingPublishedOk => _t('adminRatingPublishedOk');
  String get adminRatingScoreRange => _t('adminRatingScoreRange');
  String get pushRatingCardTitle => _t('pushRatingCardTitle');
  String get pushRatingCardBody => _t('pushRatingCardBody');
  String ratingStatLabel(String key) => _t(key);
  String ratingHowTo(String key) => _t(key);
  String get ratingHowToTitle => _t('ratingHowToTitle');
  String ratingSharePostContent(int overall) =>
      _fmt('ratingSharePostContent', {'overall': overall});
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'ar' ||
      locale.languageCode == 'en' ||
      locale.languageCode == 'fr' ||
      locale.languageCode == 'es' ||
      locale.languageCode == 'de' ||
      locale.languageCode == 'it' ||
      locale.languageCode == 'tr' ||
      locale.languageCode == 'pt' ||
      locale.languageCode == 'zh' ||
      locale.languageCode == 'ko' ||
      locale.languageCode == 'ja' ||
      locale.languageCode == 'ru' ||
      locale.languageCode == 'id' ||
      locale.languageCode == 'hi' ||
      locale.languageCode == 'vi';

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations.forLanguage(locale.languageCode);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
