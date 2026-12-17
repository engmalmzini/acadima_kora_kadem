import '../core/constants/position_keys.dart';
import '_exercise_maps.dart';
import '_extended_ui_maps.dart';
import '_rating_maps.dart';
import '_locale_fr.dart';
import '_locale_es.dart';
import '_locale_de.dart';
import '_locale_it.dart';
import '_locale_tr.dart';
import '_locale_pt.dart';
import '_locale_zh.dart';
import '_locale_ko.dart';
import '_locale_ja.dart';
import '_locale_ru.dart';
import '_locale_id.dart';
import '_locale_hi.dart';
import '_locale_vi.dart';

/// All localized strings for ar/en/fr/es/de/it/tr/pt/zh/ko/ja/ru/id/hi/vi.
class AppTranslations {
  AppTranslations._();

  static const ar = {
    'appName': 'أكاديمية تدريب كرة القدم',
    'version': 'الإصدار 1.0.11',
    'position_goalkeeper': 'حارس مرمى',
    'position_defender': 'مدافع',
    'position_midfielder': 'لاعب وسط',
    'position_forward': 'مهاجم',
    'rankBeginner': 'مبتدئ',
    'rankAmateur': 'هاوي',
    'rankIntermediate': 'متوسط',
    'rankProfessional': 'محترف',
    'rankStar': 'نجم',
    'invalidCredentials': 'اسم المستخدم أو البريد الإلكتروني غير صحيح',
    'wrongPassword': 'كلمة المرور غير صحيحة',
    'accountSuspended': 'هذا الحساب موقوف مؤقتاً للمراجعة',
    'usernameAvailable': 'متاح',
    'usernameReserved': 'محجوز',
    'googleSignInFailed': 'تعذّر تسجيل الدخول عبر Google. حاول مجدداً.',
    'appleSignInFailed': 'تعذّر تسجيل الدخول عبر Apple. حاول مجدداً.',
    'googleSignInDeveloperError':
        'إعداد Google غير مكتمل. أضف بصمة SHA-1 في Firebase ثم حمّل google-services.json من جديد.',
    'googleNoEmail': 'حساب Google لا يحتوي على بريد إلكتروني. استخدم طريقة أخرى.',
    'guestPostsClaimTitle': 'منشوراتك كضيف',
    'guestPostsClaimBody': 'لديك {count} منشورات نُشرت قبل تسجيل الدخول.\n\nهل تريد أن تظهر باسمك وصورتك بدلاً من اسم الضيف؟\nيمكنك تغيير هذا لاحقاً من الإعدادات.',
    'guestPostsClaimYes': 'نعم، باسمي',
    'guestPostsClaimNo': 'لا، أبقِها كضيف',
    'guestPostsLinked': 'تم ربط {count} منشورات بحسابك.',
    'guestPostsKeptAnonymous': 'ستبقى منشوراتك القديمة باسم ضيف. يمكنك تعديلها أو ربطها لاحقاً من الإعدادات.',
    'linkGuestPostsSettingTitle': 'ربط منشورات الضيف',
    'linkGuestPostsSettingSubtitle': 'عرض المنشورات القديمة (قبل التسجيل) باسمك',
    'linkGuestPostsSettingSubtitleWithCount': 'عرض المنشورات القديمة (قبل التسجيل) باسمك ({count} غير مربوطة)',
    'linkGuestPostsEnabled': 'ستظهر منشوراتك القديمة باسمك في المجتمع والملف الشخصي.',
    'linkGuestPostsDisabled': 'ستبقى منشوراتك القديمة باسم ضيف. يمكنك تعديلها في أي وقت.',
    'participationIntroTitle': 'انضم للمجتمع',
    'participationIntroBody': 'شارك تقدمك وتفاعل مع اللاعبين.\nيمكنك المتابعة كضيف (مرتبط بهذا الجهاز) أو إنشاء حساب كامل.',
    'continueAsGuest': 'متابعة كضيف',
    'loginOrRegister': 'تسجيل الدخول / إنشاء حساب',
    'guestSetupTitle': 'ملف الضيف',
    'guestSetupSubtitle': 'رتبتك تُحسب تلقائياً من تقدمك التدريبي على هذا الجهاز.',
    'guestDisplayNameLabel': 'اسم العرض',
    'follow': 'متابعة',
    'unfollow': 'إلغاء المتابعة',
    'followers': 'متابعون',
    'following': 'يتابع',
    'guestAccountNote':
        'حساب ضيف على هذا الجهاز فقط — لديك اسم مستخدم وملف وصورة وإشعارات. أضف بريداً وكلمة مرور للدخول من أي جهاز آخر.',
    'setPasswordTitle': 'تأمين الحساب',
    'setPasswordSubtitle':
        'أضف بريداً وكلمة مرور للدخول من أجهزة أخرى. اسم المستخدم والملف والمنشورات تبقى كما هي.',
    'setPasswordCta': 'حفظ كلمة المرور',
    'setPasswordSuccess': 'تم تأمين الحساب. يمكنك الآن تسجيل الدخول من أي جهاز.',
    'setPasswordFailed': 'تعذّر تأمين الحساب. حاول مرة أخرى.',
    'setPasswordOnlyGuest': 'هذه الخطوة مخصصة لحساب الضيف فقط.',
    'guestAnonymousRequired':
        'تعذّر إنشاء حساب الضيف. فعّل Anonymous Auth في Firebase أو سجّل حساباً كاملاً.',
    'emailAlreadyInUse': 'هذا البريد مستخدم بالفعل. جرّب بريداً آخر أو سجّل الدخول.',
    'guestNeedsPasswordToLogin':
        'هذا حساب ضيف على جهاز آخر. أضف كلمة مرور من الجهاز الأصلي ثم سجّل الدخول.',
    'videoWarningTitle': 'تحذير مهم',
    'videoWarningBody': 'لا يُسمح بنشر فيديوهات من مباريات رسمية أو محتوى محمي بحقوق الملكية. المحتوى الشخصي فقط مسموح. الانتهاك يؤدي لإيقاف حسابك مؤقتاً للمراجعة.\n\nالحد الأقصى: دقيقة واحدة وحجم أقل من 10 ميجابايت بعد الضغط.',
    'compressingMedia': 'جاري ضغط الملف...',
    'uploadingImage': 'جاري رفع الصورة...',
    'uploadingVideo': 'جاري رفع الفيديو...',
    'videoTooLong': 'مدة الفيديو يجب ألا تتجاوز دقيقة واحدة',
    'navTraining': 'التدريب',
    'navCommunity': 'المجتمع',
    'navProfile': 'ملفي',
    'navAdmin': 'الأدمن',
    'navSettings': 'الإعدادات',
    'settingsTitle': 'الإعدادات',
    'settingsYourSettings': 'إعداداتك',
    'settingsCustomize': 'خصّص تجربتك التدريبية',
    'settingsTrainingSection': 'التدريب والملعب',
    'settingsTrainingSectionSub': 'إعدادات خطة التدريب',
    'settingsPlanLevel': 'مستوى الخطة',
    'settingsCurrentPosition': 'المركز الحالي',
    'settingsPositionQuiz': 'اختبار تحديد المركز',
    'settingsPositionQuizSub': 'اكتشف المركز المناسب لأسلوب لعبك',
    'settingsChangePosition': 'تغيير المركز',
    'settingsChangePositionSub': 'اختر مركزاً مختلفاً للتدريب',
    'settingsResetProgress': 'إعادة تعيين التقدم',
    'settingsResetProgressSub': 'احذف تقدمك في المركز والمستوى الحاليين وابدأ من جديد',
    'resetProgressTitle': 'إعادة تعيين التقدم؟',
    'resetProgressMessage':
        'سيتم حذف كل تقدمك في {position} — مستوى {level}. لا يمكن التراجع عن هذا الإجراء.',
    'resetProgressConfirm': 'إعادة التعيين',
    'resetProgressSuccess': 'تم حذف التقدم بنجاح',
    'settingsDeleteAccount': 'حذف الحساب / الملف الشخصي',
    'settingsDeleteAccountSub':
        'حذف بياناتك من السحابة وإعادة التطبيق من البداية — يبقى تقدمك التدريبي على الجهاز',
    'deleteAccountTitle': 'حذف الحساب؟',
    'deleteAccountMessage':
        'سيتم حذف حسابك وملفك الشخصي نهائياً من السحابة وإعادة التطبيق من البداية. تقدمك التدريبي المحفوظ على هذا الجهاز لن يُحذف.',
    'deleteAccountConfirm': 'حذف نهائي',
    'deleteAccountSuccess': 'تم حذف الحساب — أهلاً بك من جديد',
    'deleteAccountRequiresReauth':
        'لأسباب أمنية، سجّل خروجك ثم ادخل مجدداً قبل حذف الحساب',
    'authTermsConsentPrefix': 'بمجرد تسجيلك في الأكاديمية فأنت توافق على ',
    'authTermsPrivacyLink': 'سياسة الخصوصية',
    'authTermsAnd': ' و',
    'authTermsTermsLink': 'الشروط والأحكام',
    'settingsTerms': 'الشروط والأحكام',
    'settingsTermsSub': 'اطلع على شروط استخدام التطبيق',
    'settingsTrainingPlan': 'خطة التدريب',
    'settingsTrainingPlanSub': '{days} يوم تدريبي متكامل',
    'settingsAboutSection': 'عن التطبيق',
    'settingsAboutUs': 'من نحن',
    'settingsAboutUsSub': 'تعرّف على التطبيق والمطوّر',
    'settingsPrivacy': 'سياسة الخصوصية',
    'settingsPrivacySub': 'كيف نحمي بياناتك',
    'settingsPositionsAvailable': 'المراكز المتاحة',
    'settingsPositionsAvailableSub': 'حارس • مدافع • وسط • مهاجم',
    'settingsRankSystem': 'نظام الرتب',
    'settingsRankSystemSub': 'مبتدئ → هاوي → متوسط → محترف → نجم',
    'settingsAccountSection': 'الحساب',
    'settingsLogin': 'تسجيل الدخول',
    'settingsLoginSub': 'احفظ تقدمك ورتبتك',
    'settingsRegister': 'إنشاء حساب',
    'settingsRegisterSub': 'ابدأ رحلتك التدريبية',
    'settingsMyProfile': 'ملفي الشخصي',
    'settingsMyProfileSub': 'عرض وتعديل بياناتك',
    'settingsEditProfile': 'تعديل الملف الشخصي',
    'settingsLogout': 'تسجيل الخروج',
    'settingsBackToTraining': 'العودة للتدريب',
    'settingsLogoutSub': 'تسجيل الخروج من الحساب',
    'settingsContinueGuestSub': 'متابعة التدريب كزائر',
    'languageTitle': 'اللغة',
    'languageArabic': 'العربية',
    'languageEnglish': 'English',
    'languageFrench': 'Français',
    'languageSpanish': 'Español',
    'languageGerman': 'Deutsch',
    'languageItalian': 'Italiano',
    'languageTurkish': 'Türkçe',
    'languagePortuguese': 'Português',
    'languageChinese': '中文',
    'languageKorean': '한국어',
    'languageJapanese': '日本語',
    'languageRussian': 'Русский',
    'languageIndonesian': 'Bahasa Indonesia',
    'languageHindi': 'हिन्दी',
    'languageVietnamese': 'Tiếng Việt',
    'loginTitle': 'تسجيل الدخول',
    'loginWelcome': 'مرحباً بعودتك!',
    'loginSubtitle': 'سجّل دخولك لمتابعة تقدمك',
    'emailOrUsername': 'البريد الإلكتروني أو اسم المستخدم',
    'password': 'كلمة المرور',
    'loginButton': 'تسجيل الدخول',
    'noAccountRegister': 'ليس لديك حساب؟ أنشئ حساباً',
    'registerTitle': 'إنشاء حساب',
    'registerWelcome': 'انضم للأكاديمية!',
    'registerSubtitle': 'أنشئ حسابك وتابع تقدمك مع المجتمع',
    'registerSetupPhotoHint': 'مرحباً! اضغط على الصورة لإضافة صورتك الشخصية',
    'email': 'البريد الإلكتروني',
    'username': 'اسم المستخدم',
    'displayName': 'الاسم الشخصي',
    'confirmPassword': 'تأكيد كلمة المرور',
    'photoSelected': 'تم اختيار الصورة',
    'uploadPhotoOptional': 'رفع صورة (اختياري)',
    'positionLabelField': 'المركز',
    'choosePosition': 'اختر مركزك',
    'createAccountButton': 'إنشاء الحساب',
    'registerFailed': 'فشل إنشاء الحساب: {error}',
    'fieldRequired': 'هذا الحقل',
    'emailRequired': 'البريد الإلكتروني مطلوب',
    'emailInvalid': 'صيغة البريد الإلكتروني غير صحيحة',
    'usernameRequired': 'اسم المستخدم مطلوب',
    'usernameLength': 'يجب أن يكون بين 3 و 20 حرفاً',
    'usernameChars': 'أحرف إنجليزية وأرقام فقط',
    'passwordRequired': 'كلمة المرور مطلوبة',
    'passwordMinLength': 'لا تقل عن 8 أحرف',
    'passwordMismatch': 'كلمة المرور غير متطابقة',
    'displayNameRequired': 'الاسم الشخصي مطلوب',
    'fieldRequiredNamed': '{field} مطلوب',
    'level_beginner_label': 'مبتدئ',
    'level_intermediate_label': 'متوسط',
    'level_skilled_label': 'مهاري',
    'level_professional_label': 'محترف',
    'level_beginner_description': 'مناسب لمن يبدأ رحلة التدريب — تمارين أساسية بمدة قصيرة وبناء تدريجي.',
    'level_intermediate_description': 'لمن لديه أساس جيد — تمارين أطول قليلاً مع زيادة في الشدة.',
    'level_skilled_description': 'للاعب المهاري — تمارين متقدمة تتطلب لياقة وتقنية أعلى.',
    'level_professional_description': 'أعلى مستوى — خطة مكثفة لمدة أطول وتمارين أقرب لاحتياجات المحترفين.',
    'level_beginner_duration': '15–25 دقيقة / يوم',
    'level_intermediate_duration': '20–30 دقيقة / يوم',
    'level_skilled_duration': '25–35 دقيقة / يوم',
    'level_professional_duration': '30–45 دقيقة / يوم',
    'postCat_all_label': 'الكل',
    'postCat_post_label': 'منشور',
    'postCat_skill_label': 'مهارة',
    'postCat_experience_label': 'تجربة',
    'postCat_question_label': 'سؤال',
    'postCat_all_filter': 'الكل',
    'postCat_post_filter': 'منشورات',
    'postCat_skill_filter': 'مهارات',
    'postCat_experience_filter': 'تجارب',
    'postCat_question_filter': 'أسئلة',
    'postCat_skill_hint': 'شارك مهارة تعلمتها أو تمريناً أتقنته...',
    'postCat_experience_hint': 'شارك تجربتك التدريبية مع المجتمع...',
    'postCat_question_hint': 'اطرح سؤالك على اللاعبين والمدربين...',
    'postCat_post_hint': 'شارك تقدمك أو أفكارك مع المجتمع...',
    'durationMinutes': '{mins} دقيقة',
    'durationSeconds': '{secs} ثانية',
    'oneSet': 'مجموعة واحدة',
    'difficultyEasy': 'سهل',
    'difficultyMedium': 'متوسط',
    'difficultyHard': 'صعب',
    'muscleGroupWarmup': 'إحماء',
    'defaultExerciseName': 'تمرين تدريبي',
    'defaultExerciseDescription': 'اتبع الفيديو وأدِ التمرين بدقة.',
    'trainingFocusWeek1': 'الأساسيات والإحماء',
    'trainingFocusWeek2': 'التحكم بالكرة والتمرير',
    'trainingFocusWeek3': 'السرعة والقدرة البدنية',
    'trainingFocusWeek4': 'التكتيك والمهارات المتقدمة',
    'trainingDayDefault': 'يوم تدريبي',
    'quizResultTitle': 'نتيجة الاختبار',
    'quizScreenTitle': 'اختبار تحديد المركز',
    'quizYourPosition': 'مركزك المناسب',
    'quizApplySettings': 'اعتماد هذا المركز',
    'quizApplyOnboarding': 'ابدأ التدريب بهذا المركز',
    'quizChooseManual': 'اختر مركزاً آخر بنفسك',
    'welcomeTitle': 'مرحباً بك',
    'changePositionTitle': 'تغيير المركز',
    'chooseNewPosition': 'اختر مركزك الجديد',
    'choosePositionOnboarding': 'ما هو مركزك؟',
    'positionUpdateHint': 'سيتم تحديث خطة التدريب حسب المركز المختار',
    'positionCustomizeHint': 'اختر مركزك لتخصيص التدريب',
    'takePositionQuiz': 'اختبار تحديد المركز',
    'savePosition': 'حفظ المركز',
    'trainingLevelTitle': 'اختر مستوى التدريب',
    'trainingLevelSettingsTitle': 'مستوى الخطة',
    'changePlanLevel': 'غيّر مستوى خطتك',
    'choosePlanLevel': 'ما مستوى خطتك التدريبية؟',
    'planLevelHint': 'يمكنك تغيير المستوى لاحقاً من الإعدادات',
    'planLevelOnboardingHint': 'اختر المستوى المناسب لخبرتك الحالية',
    'continueButton': 'متابعة',
    'selectLevelFirst': 'اختر مستوى أولاً',
    'todayTraining': 'تدريب اليوم',
    'completedCheck': 'مكتمل ✓',
    'dayNumber': 'اليوم {day}',
    'startTodayTraining': 'ابدأ تدريب اليوم',
    'reviewTraining': 'مراجعة التدريب',
    'halfDayDone': 'أنجزت نصف اليوم! أكمل التمارين المتبقية لتحسب يوماً كاملاً.',
    'exercisesLabel': 'تمارين',
    'minutesLabel': 'دقيقة',
    'dayLabel': 'يوم',
    'warmupSection': 'الإحماء',
    'positionExercisesSection': 'تمارين المركز',
    'dayCompleteTitle': 'أكملت يوم التدريب 🎉',
    'dayCompleteBody': 'رائع! استمر في التدريب وشارك تقدمك مع المجتمع.',
    'ok': 'حسناً',
    'shareInCommunity': 'شارك في المجتمع',
    'cancel': 'إلغاء',
    'understoodContinue': 'فهمت، أكمل',
    'player': 'لاعب',
    'copySuccess': 'تم نسخ: {text}',
    'linkOpenFailed': 'تعذّر فتح الرابط',
    'positionDesc_goalkeeper': 'تتميز بالتركيز وردود الفعل السريعة. حارس المرمى مناسب لمن يحب أن يكون آخر خط دفاع ويتحمل مسؤولية كبيرة.',
    'positionDesc_defender': 'تتميز بالتمركز والقوة في المواجهات. المدافع يبني الأساس الذي يعتمد عليه الفريق في الدفاع والانطلاق.',
    'positionDesc_midfielder': 'تتميز بالرؤية وربط اللعب. لاعب الوسط يربط الدفاع والهجوم ويوجه إيقاع المباراة.',
    'positionDesc_forward': 'تتميز بالسرعة والجرأة أمام المرمى. المهاجم يخلق الفرص ويحولها إلى أهداف.',
    'positionDesc_default': 'مركز مناسب لأسلوب لعبك.',
    'quiz_0_question': 'ما الذي تستمتع بفعله أكثر في الملعب؟',
    'quiz_0_subtitle': 'اختر الإجابة التي تعكس أسلوبك الحقيقي',
    'quiz_0_option_0': 'صد التسديدات والانطلاقات السريعة',
    'quiz_0_option_1': 'اعتراض الكرات والتغطية الدفاعية',
    'quiz_0_option_2': 'توزيع اللعب وربط الدفاع مع الهجوم',
    'quiz_0_option_3': 'التسجيل وخلق الفرص أمام المرمى',
    'quiz_1_question': 'أين تكون عادةً أثناء المباراة؟',
    'quiz_1_subtitle': 'فكر في موقعك الطبيعي بدون تفكير كثير',
    'quiz_1_option_0': 'داخل منطقة الجزاء أمام المرمى',
    'quiz_1_option_1': 'في الخط الخلفي قرب المدافعين',
    'quiz_1_option_2': 'في وسط الملعب بين الفريقين',
    'quiz_1_option_3': 'قريب من مرمى الخصم',
    'quiz_2_question': 'ما أبرز مهارة لديك؟',
    'quiz_2_subtitle': 'المهارة التي يثني عليك فيها زملاؤك',
    'quiz_2_option_0': 'ردود الفعل والتوقيت والتركيز',
    'quiz_2_option_1': 'القوة في المواجهات والتمركز الدفاعي',
    'quiz_2_option_2': 'الرؤية والتمرير والتحكم باللعب',
    'quiz_2_option_3': 'السرعة والمراوغة والتهديف',
    'quiz_3_question': 'عندما يهاجم الخصم، ماذا تفعل أولاً؟',
    'quiz_3_subtitle': 'رد فعلك الطبيعي تحت الضغط',
    'quiz_3_option_0': 'أتأهب وأراقب مسار الكرة نحو المرمى',
    'quiz_3_option_1': 'أغلق المساحات وأعترض التمريرات',
    'quiz_3_option_2': 'أضغط أو أستعيد الكرة في الوسط',
    'quiz_3_option_3': 'أبقى جاهزاً للانطلاقة المرتدة',
    'quiz_4_question': 'ما نوع التدريب الذي يثيرك أكثر؟',
    'quiz_4_subtitle': 'النشاط الذي تحب ممارسته في التدريب',
    'quiz_4_option_0': 'تدريبات الحركة والقفز والإمساك',
    'quiz_4_option_1': 'المواجهات والتغطية والكرات العالية',
    'quiz_4_option_2': 'التمرير والتحكم والتحرك بين المساحات',
    'quiz_4_option_3': 'السرعة والتسديد والمراوغة',
    'quiz_5_question': 'كيف تصف أسلوبك في اللعب؟',
    'quiz_5_subtitle': 'الصفة التي تميزك عن الآخرين',
    'quiz_5_option_0': 'هادئ ومركز — آخر خط دفاع',
    'quiz_5_option_1': 'صلب ومنظم — أساس الفريق',
    'quiz_5_option_2': 'مبدع وموجه — قلب الفريق',
    'quiz_5_option_3': 'جريء ومباشر — يبحث عن الهدف',
    'ratingTestTitle': 'اختبار التقييم',
    'ratingTestCta': 'اختبار التقييم الأسبوعي',
    'ratingAdBadge': 'تحدي هذا الأسبوع',
    'ratingAdTitle': 'أثبت مستواك',
    'ratingAdBody':
        'ستة تمارين حماسية. أدِّ الاختبار داخل التطبيق. إرسال الفيديو اختياري. بطاقتك في الطريق.',
    'ratingAdCta': 'ابدأ',
    'ratingAdPendingBadge': 'قيد المراجعة',
    'ratingAdPendingTitle': 'اختبارك قيد المراجعة',
    'ratingAdPendingBody':
        'يجري تقييم أدائك الآن. ستظهر النتيجة خلال 48 ساعة مع إشعار.',
    'ratingAdPendingCta': 'الحالة',
    'ratingAdResultBadge': 'النتيجة جاهزة',
    'ratingAdResultTitle': 'بطاقتك جاهزة',
    'ratingAdResultBody': 'أنهيت الاختبار. اضغط لعرض نتيجة التقييم وبطاقتك.',
    'ratingAdResultCta': 'عرض',
    'ratingAdSubmittedBadge': 'تم الإرسال',
    'ratingAdSubmittedTitle': 'اختبارك قيد المراجعة',
    'ratingAdSubmittedCta': 'متابعة',
    'ratingTestSendFailed': 'تعذر إرسال الاختبار. تحقق من الاتصال ثم أعد المحاولة.',
    'ratingGoHome': 'الرئيسية',
    'adminRatingLoadFailed':
        'تعذر تحميل الاختبارات. أعد تسجيل دخول الأدمن ثم حاول مرة أخرى.',
    'ratingTestIntro':
        'ستة تمارين حسب مركزك. شاهد المثال، أدِّ التمرين، ثم أكّد الاختبار داخل التطبيق. مرة واحدة كل أسبوع. إرسال الفيديوهات إلى إنستقرام اختياري.',
    'ratingTestRulesTitle': 'تعليمات الاختبار',
    'ratingTestRulesBody':
        '1) شاهد فيديو المثال في كل تمرين واتبع الشرح تحته (ملعب أو منزل / سطح / حديقة).\n'
        '2) أدِّ التمرين بأمان. إن صوّرت نفسك فلا تقطع الفيديو ولا تتوقف بين التكرارات المطلوبة.\n'
        '3) بعد التمارين الستة أكّد الاختبار من التطبيق. إرسال الفيديوهات إلى خاص @{handle} اختياري ويساعد على تقييم أدق.\n'
        '4) المراجعة خلال 48 ساعة. الاختبار مرة واحدة كل أسبوع.\n'
        '5) بين التمارين قد يظهر إعلان، وقبل فتح البطاقة الذهبية إعلان مكافأة.\n'
        '6) اختر أرضاً مستوية وآمنة. لا تؤدِّ التمرين إن كان المكان خطراً.',
    'ratingTestTermsTitle': 'شروط الاختبار',
    'ratingTestTermsBody':
        'أقرّ أن الأداء حقيقي. إن أرسلت فيديوهات فهي لي ودون مونتاج مضلل. إرسالها لصفحة إنستقرام @{handle} اختياري. أوافق على مراجعة المدربين خلال 48 ساعة مع قبول النتيجة أو رفضها. أفهم أن الاختبار أسبوعي وأن الإعلانات جزء من التجربة.',
    'ratingTestTermsAgree': 'أوافق على تعليمات الاختبار وشروطه',
    'ratingTestStart': 'بدء الاختبار',
    'ratingTestQuestionOf': 'التمرين {current} من {total}',
    'ratingTestMarkDone': 'أتممت هذا التمرين',
    'ratingTestNext': 'التالي',
    'ratingTestFinish': 'إنهاء التمارين',
    'ratingTestSendTitle': 'أكملت التمارين الستة',
    'ratingTestSendBody':
        'يمكنك تأكيد الاختبار الآن داخل التطبيق. إرسال الفيديوهات على إنستقرام اختياري وليس شرطاً لإنهاء الاختبار.',
    'ratingTestIgOptional': 'اختياري',
    'ratingTestIgOptionalHint':
        'إن أردت تقييماً أدق، أرسل فيديوهات التمارين إلى خاص @{handle} مع اسمك كما في التطبيق. يمكنك تخطي هذه الخطوة.',
    'ratingTestNameMustMatch':
        'إذا أرسلت الفيديوهات: اكتب اسمك كما يظهر أعلاه. أي اختلاف يمنع المطابقة.',
    'ratingTestReadyMessage':
        'اختبار التقييم\nالاسم: {name}\nالمستخدم: @{username}\nالكود: {code}\nمرفق فيديوهات التمارين الستة بالترتيب.',
    'ratingTestCopyDetails': 'نسخ الرسالة الجاهزة',
    'ratingTestOpenInstagram': 'إرسال الفيديوهات على إنستقرام',
    'ratingTestIgConfirmTitle': 'أرسل الفيديوهات على إنستقرام',
    'ratingTestIgConfirmBody':
        'سيتم فتح خاص @{handle} ونسخ رسالة جاهزة فيها اسمك كما في التطبيق. الصق الرسالة في المحادثة وأرفق فيديوهات التمارين الستة.',
    'ratingTestIgConfirmButton': 'فتح إنستقرام',
    'ratingTestIgCopiedHint': 'تم نسخ الرسالة. الصقها في المحادثة وأرفق الفيديوهات.',
    'ratingTestSubmit': 'تأكيد إنهاء الاختبار',
    'ratingTestReviewTitle': 'جاري المراجعة',
    'ratingTestReviewBody':
        'يجري مراجعة أدائك من قبل مدربين وخبراء تدريب. ستظهر النتيجة خلال 48 ساعة، وسنرسل لك إشعاراً عند الجاهزية.',
    'ratingTestSubmitted':
        'يجري مراجعة أدائك من قبل مدربين وخبراء تدريب. ستظهر النتيجة خلال 48 ساعة وسنرسل لك إشعاراً.',
    'ratingTestCooldown': 'يمكنك أداء الاختبار مرة كل أسبوع. المتبقي: {days} يوم.',
    'ratingTestPending':
        'يجري مراجعة أدائك من قبل مدربين وخبراء تدريب. ستظهر النتيجة خلال 48 ساعة وسنرسل لك إشعاراً.',
    'ratingTestLoginRequired': 'سجّل الدخول لأداء اختبار التقييم.',
    'ratingTestCopied': 'تم النسخ',
    'ratingCardTitle': 'بطاقة التقييم',
    'ratingCardReady': 'بطاقتك جاهزة',
    'ratingCardSharePost': 'مشاركة كمنشور',
    'ratingCardShareInstagram': 'مشاركة على إنستقرام',
    'ratingCardWaiting': 'البطاقة بانتظار المراجعة النهائية.',
    'ratingCardRewardedTitle': 'شاهد إعلاناً لفتح البطاقة الذهبية',
    'ratingCardRewardedBody':
        'بطاقتك جاهزة. شاهد إعلان المكافأة كاملاً ثم تظهر بطاقتك الذهبية.',
    'ratingCardRewardedWatch': 'مشاهدة الإعلان وفتح البطاقة',
    'ratingPostPrivate': 'خاص',
    'ratingMakePublic': 'عام',
    'ratingMadePublic': 'تم نشر البطاقة للعامة.',
    'adminRatingTests': 'اختبارات التقييم',
    'adminRatingEmpty': 'لا توجد اختبارات بعد.',
    'adminRatingSubmitted': 'بانتظار التقييم',
    'adminRatingPendingReview': 'بانتظار المراجعة',
    'adminRatingPublished': 'منشورة',
    'adminRatingRejected': 'مرفوضة',
    'adminRatingScores': 'درجات المهارات',
    'adminRatingOverall': 'التقييم العام',
    'adminRatingOverallHint': 'اتركه فارغاً ليُحسب من متوسط الدرجات',
    'adminRatingFillAll': 'أدخل كل الدرجات وارفع صورة البطاقة قبل الإرسال',
    'adminRatingSendImage': 'إرسال البطاقة والتقييم',
    'ratingProfileTitle': 'تقييم المهارات',
    'adminRatingGenerate': 'توليد البطاقة',
    'adminRatingApprove': 'اعتماد ونشر',
    'adminRatingReject': 'رفض',
    'adminRatingPickPhoto': 'إضافة صورة',
    'adminRatingDownloadPhoto': 'تنزيل صورة الملف الشخصي',
    'adminRatingPhotoSaved': 'تم حفظ صورة اللاعب في المعرض.',
    'adminRatingNoPhoto': 'لا توجد صورة ملف شخصي لهذا اللاعب.',
    'adminRatingPhotoFailed': 'تعذر تنزيل الصورة. حاول مرة أخرى.',
    'adminRatingPickCard': 'رفع بطاقة PNG بدون خلفية',
    'adminRatingPickCardHint':
        'ارفع صورة البطاقة بخلفية شفافة (PNG). عند اللاعب تظهر بحركة ميلان وتوهج.',
    'adminRatingSent': 'تم إرسال البطاقة والتقييم. المنشور خاص حتى ينشره اللاعب.',
    'adminRatingGenerated': 'تم توليد البطاقة وهي بانتظار المراجعة.',
    'adminRatingPublishedOk': 'تم نشر البطاقة وإشعار اللاعب.',
    'adminRatingScoreRange': 'أدخل رقماً بين 40 و99',
    'pushRatingCardTitle': 'صورتك جاهزة',
    'pushRatingCardBody': 'وصلت بطاقة التقييم. يمكنك مشاهدتها، وهي خاصة حتى تنشرها للعامة.',
    'ratingStatPace': 'سرعة',
    'ratingStatShooting': 'تسديد',
    'ratingStatPassing': 'تمرير',
    'ratingStatDribbling': 'مراوغة',
    'ratingStatDefending': 'دفاع',
    'ratingStatPhysical': 'لياقة',
    'ratingStatGkStance': 'وقفة',
    'ratingStatGkReflexes': 'رد فعل',
    'ratingStatGkHandling': 'مسك',
    'ratingStatGkCrosses': 'عرضيات',
    'ratingStatGkKicking': 'ركل',
    'ratingStatGkFocus': 'تركيز',
    'ratingHowToTitle': 'كيف تؤدي هذا الاختبار',
    'ratingHowToPace':
        'اختبار سرعة ذهاب وإياب 10 مرات على 10 أمتار.\n'
        'الوقت: نحو 30 ثانية جري + دقيقة تجهيز وتصوير.\n'
        'الأدوات: حذاء رياضي، هاتف للتصوير (ثبّته أو اطلب من أحد أن يصوّر)، مؤقت، وعلامتان بدائيتان (حذاءان أو زجاجتان أو حجران أو علبتان).\n'
        'في الملعب: ضع العلامتين على بعد 10 أمتار. ابدأ من وضعية الانطلاق عند العلامة الأولى. اجرِ ذهاباً وإياباً 10 مرات بأقصى سرعة دون توقف بين الأشواط (100 متر إجمالي). صوّر من الجانب حتى تظهر العلامتان والجسم كامل.\n'
        'في المنزل / السطح / الحديقة: اختر أرضاً مستوية وآمنة. قِس تقريباً 10 خطوات كبيرة بين العلامتين (نحو 10 أمتار). إذا المساحة أقصر (ممر أو سطح)، نفّذ نفس العدد على أطول مسافة متاحة واكتب المسافة في رسالة إنستقرام. لا تقطع الفيديو ولا تمشِ بين الأشواط.',
    'ratingHowToShooting':
        'اختبار تسديد على هدف.\n'
        'الوقت: 2–3 دقائق.\n'
        'الأدوات: كرة واحدة، وحذاء رياضي. هدف بدائي: جدار، باب مرآب، أو حذاءان/حجران كقائمين.\n'
        'في الملعب: 6–8 تسديدات من 8–10 خطوات على المرمى أو على هدف واضح. صوّر بحيث تظهر الكرة والهدف وإصابتك.\n'
        'في المنزل / السطح / الحديقة: حدّد جداراً قوياً أو قائمين من أحذية. سدد بقوة ودقة من 8–10 خطوات. إن لم توجد كرة قدم استخدم أي كرة متوسطة الحجم واذكر ذلك في الرسالة.',
    'ratingHowToPassing':
        'اختبار تمرير قصير ودقة لمسة أولى.\n'
        'الوقت: نحو دقيقتين.\n'
        'الأدوات: كرة واحدة. شريك إن وُجد، أو جدار كبديل.\n'
        'في الملعب: 10 تمريرات قصيرة دقيقة بكلتا القدمين مع سيطرة من لمسة أولى.\n'
        'في المنزل / السطح / الحديقة: قف على 4–6 خطوات من جدار أو باب. مرّر واستقبل 10 مرات متتالية. الهدف أن تبقى الكرة قريبة من القدم ولا تهرب. صوّر الجسم والكرة والجدار.',
    'ratingHowToDribbling':
        'اختبار مراوغة بين علامات ثم انطلاق.\n'
        'الوقت: 1–2 دقيقة.\n'
        'الأدوات: كرة واحدة + 4 إلى 6 علامات بدائية (زجاجات ماء، أحذية، علب، حجارة).\n'
        'في الملعب: مراوغة زجزاج بين الشواخص ثم انطلاق 10 أمتار مع الكرة.\n'
        'في المنزل / السطح / الحديقة: صفّ العلامات بمسافة خطوة تقريباً. ادفع الكرة بينها دون لمسها ثم انطلق لأبعد نقطة متاحة. صوّر المسار كاملاً.',
    'ratingHowToDefending':
        'اختبار اقتراب وقطع نظيف ثم عودة.\n'
        'الوقت: نحو دقيقتين.\n'
        'الأدوات: كرة إن توفرت، وعلامة واحدة كخصم وهمي (حذاء أو زجاجة). لا تحتاج ملعباً.\n'
        'في الملعب: اقترب من الخصم/العلامة، اقطع الكرة بتدخل خفيف نظيف، ثم عد بسرعة لتنظيم الوقفة.\n'
        'في المنزل / السطح / الحديقة: ضع علامة أمامك بـ 6–8 خطوات. انطلق، أبطئ، ادفع الكرة أو المس العلامة بقدم التحكم ثم ارجع للخلف بسرعة. كرر 6 مرات. صوّر الاقتراب والعودة.',
    'ratingHowToPhysical':
        'اختبار لياقة بدون أدوات.\n'
        'الوقت: 30–45 ثانية أداء مستمر.\n'
        'الأدوات: لا شيء سوى مساحة صغيرة وحذاء رياضي إن وُجد.\n'
        'في الملعب أو المنزل أو السطح أو الحديقة: 30 ثانية متواصلة من قفزات أو سكوات أو بيربي حسب ما يظهر في الفيديو. لا تتوقف، لا تستخدم أثقالاً أو أجهزة. صوّر الجسم كاملاً من الجانب.',
    'ratingHowToStance':
        'اختبار وقفة الحارس مع الكرة على الجدار.\n'
        'الوقت: نحو 30 ثانية.\n'
        'الأدوات: كرة واحدة + جدار (بيت، مرآب، سطح، حديقة). قفازات إن وُجدت.\n'
        'قف على بعد نحو 3 أمتار من الجدار بوضعية SET: منخفض، كعبان مرفوعان، يدان جاهزتان. ارِم الكرة على الجدار والتقطها بسرعة ثم عد فوراً للوقفة. كرر دون راحة. صوّر الجسم والجدار والكرة.',
    'ratingHowToReflexes':
        'اختبار رد فعل الحارس مع الكرة (15 ثانية).\n'
        'الوقت: 15 ثانية فقط.\n'
        'الأدوات: كرة واحدة + جدار. قفازات إن وُجدت.\n'
        'في المنزل / السطح / الحديقة: نفس مسافة 3 أمتار. ارمِ بقوة على ارتفاعات واتجاهات مختلفة والتقط أو ابعد ثم أمسك فوراً. لا تتوقف. صوّر الجسم كاملاً.',
    'ratingHowToHandling':
        'اختبار مسك الكرة وتنظيفها للحارس (15 ثانية).\n'
        'الوقت: نحو 15 ثانية.\n'
        'الأدوات: كرة واحدة + جدار. قفازات إن وُجدت.\n'
        'ارمِ على الجدار وامسك بكلتا اليدين إلى الصدر: صدر، عالية، أرضية، يمين ويسار. إذا أفلتت ارمِ جسمك عليها فوراً. الهدف إغلاق الكرة لا لكمها. صوّر اليدين والكرة.',
    'ratingSharePostContent':
        'أتممت اختبار التقييم الأسبوعي. تقييمي العام {overall}.',
    ...ExtendedUiMaps.ar,
  };

  static const en = {
    'appName': 'Football Training Academy',
    'version': 'Version 1.0.11',
    'position_goalkeeper': 'Goalkeeper',
    'position_defender': 'Defender',
    'position_midfielder': 'Midfielder',
    'position_forward': 'Forward',
    'rankBeginner': 'Beginner',
    'rankAmateur': 'Amateur',
    'rankIntermediate': 'Intermediate',
    'rankProfessional': 'Professional',
    'rankStar': 'Star',
    'invalidCredentials': 'Invalid username or email',
    'wrongPassword': 'Incorrect password',
    'accountSuspended': 'This account is temporarily suspended for review',
    'usernameAvailable': 'Available',
    'usernameReserved': 'Taken',
    'googleSignInFailed': 'Google sign-in failed. Please try again.',
    'appleSignInFailed': 'Apple sign-in failed. Please try again.',
    'googleSignInDeveloperError':
        'Google setup is incomplete. Add your SHA-1 fingerprint in Firebase, then re-download google-services.json.',
    'googleNoEmail': 'Google account has no email. Use another method.',
    'guestPostsClaimTitle': 'Your guest posts',
    'guestPostsClaimBody': 'You have {count} post(s) published before signing in.\n\nShow them under your name and photo instead of guest?\nYou can change this later in Settings.',
    'guestPostsClaimYes': 'Yes, under my name',
    'guestPostsClaimNo': 'No, keep as guest',
    'guestPostsLinked': 'Linked {count} post(s) to your account.',
    'guestPostsKeptAnonymous': 'Old posts stay as guest. You can edit or link them later in Settings.',
    'linkGuestPostsSettingTitle': 'Link guest posts',
    'linkGuestPostsSettingSubtitle': 'Show old posts (before sign-up) under your name',
    'linkGuestPostsSettingSubtitleWithCount': 'Show old posts under your name ({count} unlinked)',
    'linkGuestPostsEnabled': 'Old posts will appear under your name in community and profile.',
    'linkGuestPostsDisabled': 'Old posts stay as guest. You can change this anytime.',
    'participationIntroTitle': 'Join the community',
    'participationIntroBody': 'Share progress and connect with players.\nContinue as guest (this device) or create a full account.',
    'continueAsGuest': 'Continue as guest',
    'loginOrRegister': 'Sign in / Create account',
    'guestSetupTitle': 'Guest profile',
    'guestSetupSubtitle': 'Your rank is calculated from training progress on this device.',
    'guestDisplayNameLabel': 'Display name',
    'follow': 'Follow',
    'unfollow': 'Unfollow',
    'followers': 'Followers',
    'following': 'Following',
    'guestAccountNote':
        'Guest account on this device only — you have a username, profile, photo, and notifications. Add email and password to sign in on other devices.',
    'setPasswordTitle': 'Secure your account',
    'setPasswordSubtitle':
        'Add an email and password to sign in on other devices. Your username, profile, and posts stay the same.',
    'setPasswordCta': 'Save password',
    'setPasswordSuccess':
        'Account secured. You can now sign in from any device.',
    'setPasswordFailed': 'Could not secure the account. Try again.',
    'setPasswordOnlyGuest': 'This step is only for guest accounts.',
    'guestAnonymousRequired':
        'Could not create a guest account. Enable Anonymous Auth in Firebase or register a full account.',
    'emailAlreadyInUse':
        'This email is already in use. Try another email or sign in.',
    'guestNeedsPasswordToLogin':
        'This is a guest account on another device. Add a password from the original device, then sign in.',
    'videoWarningTitle': 'Important warning',
    'videoWarningBody': 'Do not post official match footage or copyrighted content. Personal content only. Violations may suspend your account.\n\nMax: 1 minute and under 10 MB after compression.',
    'compressingMedia': 'Compressing file...',
    'uploadingImage': 'Uploading image...',
    'uploadingVideo': 'Uploading video...',
    'videoTooLong': 'Video must not exceed one minute',
    'navTraining': 'Training',
    'navCommunity': 'Community',
    'navProfile': 'Profile',
    'navAdmin': 'Admin',
    'navSettings': 'Settings',
    'settingsTitle': 'Settings',
    'settingsYourSettings': 'Your settings',
    'settingsCustomize': 'Customize your training experience',
    'settingsTrainingSection': 'Training & pitch',
    'settingsTrainingSectionSub': 'Training plan settings',
    'settingsPlanLevel': 'Plan level',
    'settingsCurrentPosition': 'Current position',
    'settingsPositionQuiz': 'Position quiz',
    'settingsPositionQuizSub': 'Find the best position for your style',
    'settingsChangePosition': 'Change position',
    'settingsChangePositionSub': 'Pick a different training position',
    'settingsResetProgress': 'Reset progress',
    'settingsResetProgressSub':
        'Delete progress for your current position and level and start over',
    'resetProgressTitle': 'Reset progress?',
    'resetProgressMessage':
        'All progress for {position} — {level} level will be deleted. This cannot be undone.',
    'resetProgressConfirm': 'Reset',
    'resetProgressSuccess': 'Progress reset successfully',
    'settingsDeleteAccount': 'Delete account / profile',
    'settingsDeleteAccountSub':
        'Remove your cloud data and restart the app — training progress on this device is kept',
    'deleteAccountTitle': 'Delete account?',
    'deleteAccountMessage':
        'Your account and profile will be permanently deleted from the cloud and the app will restart from the beginning. Training progress saved on this device will not be deleted.',
    'deleteAccountConfirm': 'Delete permanently',
    'deleteAccountSuccess': 'Account deleted — welcome back',
    'deleteAccountRequiresReauth':
        'For security, sign out and sign in again before deleting your account',
    'authTermsConsentPrefix': 'By signing up for the academy you agree to the ',
    'authTermsPrivacyLink': 'Privacy Policy',
    'authTermsAnd': ' and ',
    'authTermsTermsLink': 'Terms & Conditions',
    'settingsTerms': 'Terms & conditions',
    'settingsTermsSub': 'Read the app terms of use',
    'settingsTrainingPlan': 'Training plan',
    'settingsTrainingPlanSub': '{days}-day complete training plan',
    'settingsAboutSection': 'About',
    'settingsAboutUs': 'About us',
    'settingsAboutUsSub': 'Learn about the app and developer',
    'settingsPrivacy': 'Privacy policy',
    'settingsPrivacySub': 'How we protect your data',
    'settingsPositionsAvailable': 'Available positions',
    'settingsPositionsAvailableSub': 'GK • DEF • MID • FWD',
    'settingsRankSystem': 'Rank system',
    'settingsRankSystemSub': 'Beginner → Amateur → Intermediate → Pro → Star',
    'settingsAccountSection': 'Account',
    'settingsLogin': 'Sign in',
    'settingsLoginSub': 'Save progress and rank',
    'settingsRegister': 'Create account',
    'settingsRegisterSub': 'Start your training journey',
    'settingsMyProfile': 'My profile',
    'settingsMyProfileSub': 'View and edit your info',
    'settingsEditProfile': 'Edit profile',
    'settingsLogout': 'Sign out',
    'settingsBackToTraining': 'Back to training',
    'settingsLogoutSub': 'Sign out of your account',
    'settingsContinueGuestSub': 'Continue training as visitor',
    'languageTitle': 'Language',
    'languageArabic': 'العربية',
    'languageEnglish': 'English',
    'languageFrench': 'Français',
    'languageSpanish': 'Español',
    'languageGerman': 'Deutsch',
    'languageItalian': 'Italiano',
    'languageTurkish': 'Türkçe',
    'languagePortuguese': 'Português',
    'languageChinese': '中文',
    'languageKorean': '한국어',
    'languageJapanese': '日本語',
    'languageRussian': 'Русский',
    'languageIndonesian': 'Bahasa Indonesia',
    'languageHindi': 'हिन्दी',
    'languageVietnamese': 'Tiếng Việt',
    'loginTitle': 'Sign in',
    'loginWelcome': 'Welcome back!',
    'loginSubtitle': 'Sign in to continue your progress',
    'emailOrUsername': 'Email or username',
    'password': 'Password',
    'loginButton': 'Sign in',
    'noAccountRegister': 'No account? Create one',
    'registerTitle': 'Create account',
    'registerWelcome': 'Join the academy!',
    'registerSubtitle': 'Create your account and track progress with the community',
    'registerSetupPhotoHint': 'Welcome! Tap your photo to add a profile picture',
    'email': 'Email',
    'username': 'Username',
    'displayName': 'Display name',
    'confirmPassword': 'Confirm password',
    'photoSelected': 'Photo selected',
    'uploadPhotoOptional': 'Upload photo (optional)',
    'positionLabelField': 'Position',
    'choosePosition': 'Choose your position',
    'createAccountButton': 'Create account',
    'registerFailed': 'Registration failed: {error}',
    'fieldRequired': 'This field',
    'emailRequired': 'Email is required',
    'emailInvalid': 'Invalid email format',
    'usernameRequired': 'Username is required',
    'usernameLength': 'Must be 3–20 characters',
    'usernameChars': 'English letters and numbers only',
    'passwordRequired': 'Password is required',
    'passwordMinLength': 'At least 8 characters',
    'passwordMismatch': 'Passwords do not match',
    'displayNameRequired': 'Display name is required',
    'fieldRequiredNamed': '{field} is required',
    'level_beginner_label': 'Beginner',
    'level_intermediate_label': 'Intermediate',
    'level_skilled_label': 'Skilled',
    'level_professional_label': 'Professional',
    'level_beginner_description': 'For those starting out — basic exercises, short sessions, gradual build-up.',
    'level_intermediate_description': 'Good foundation — slightly longer sessions with more intensity.',
    'level_skilled_description': 'Skilled players — advanced exercises needing higher fitness and technique.',
    'level_professional_description': 'Highest level — intensive plan with pro-level demands.',
    'level_beginner_duration': '15–25 min / day',
    'level_intermediate_duration': '20–30 min / day',
    'level_skilled_duration': '25–35 min / day',
    'level_professional_duration': '30–45 min / day',
    'postCat_all_label': 'All',
    'postCat_post_label': 'Post',
    'postCat_skill_label': 'Skill',
    'postCat_experience_label': 'Experience',
    'postCat_question_label': 'Question',
    'postCat_all_filter': 'All',
    'postCat_post_filter': 'Posts',
    'postCat_skill_filter': 'Skills',
    'postCat_experience_filter': 'Experiences',
    'postCat_question_filter': 'Questions',
    'postCat_skill_hint': 'Share a skill or drill you mastered...',
    'postCat_experience_hint': 'Share your training experience...',
    'postCat_question_hint': 'Ask players and coaches...',
    'postCat_post_hint': 'Share progress or ideas with the community...',
    'durationMinutes': '{mins} min',
    'durationSeconds': '{secs} sec',
    'oneSet': 'One set',
    'difficultyEasy': 'Easy',
    'difficultyMedium': 'Medium',
    'difficultyHard': 'Hard',
    'muscleGroupWarmup': 'Warm-up',
    'defaultExerciseName': 'Training exercise',
    'defaultExerciseDescription': 'Follow the video and perform the drill accurately.',
    'trainingFocusWeek1': 'Basics & warm-up',
    'trainingFocusWeek2': 'Ball control & passing',
    'trainingFocusWeek3': 'Speed & fitness',
    'trainingFocusWeek4': 'Tactics & advanced skills',
    'trainingDayDefault': 'Training day',
    'quizResultTitle': 'Quiz result',
    'quizScreenTitle': 'Position quiz',
    'quizYourPosition': 'Your best position',
    'quizApplySettings': 'Apply this position',
    'quizApplyOnboarding': 'Start training in this position',
    'quizChooseManual': 'Choose another position manually',
    'welcomeTitle': 'Welcome',
    'changePositionTitle': 'Change position',
    'chooseNewPosition': 'Choose your new position',
    'choosePositionOnboarding': 'What is your position?',
    'positionUpdateHint': 'Your plan updates based on the selected position',
    'positionCustomizeHint': 'Choose your position to customize training',
    'takePositionQuiz': 'Position quiz',
    'savePosition': 'Save position',
    'trainingLevelTitle': 'Choose training level',
    'trainingLevelSettingsTitle': 'Plan level',
    'changePlanLevel': 'Change your plan level',
    'choosePlanLevel': 'What is your training level?',
    'planLevelHint': 'You can change level later in Settings',
    'planLevelOnboardingHint': 'Pick the level that matches your experience',
    'continueButton': 'Continue',
    'selectLevelFirst': 'Select a level first',
    'todayTraining': 'Today\'s training',
    'completedCheck': 'Complete ✓',
    'dayNumber': 'Day {day}',
    'startTodayTraining': 'Start today\'s training',
    'reviewTraining': 'Review training',
    'halfDayDone': 'Halfway there! Finish remaining exercises for a full day.',
    'exercisesLabel': 'Exercises',
    'minutesLabel': 'Min',
    'dayLabel': 'Day',
    'warmupSection': 'Warm-up',
    'positionExercisesSection': 'Position drills',
    'dayCompleteTitle': 'Training day complete 🎉',
    'dayCompleteBody': 'Great! Keep training and share progress with the community.',
    'ok': 'OK',
    'shareInCommunity': 'Share in community',
    'cancel': 'Cancel',
    'understoodContinue': 'Got it, continue',
    'player': 'Player',
    'copySuccess': 'Copied: {text}',
    'linkOpenFailed': 'Could not open link',
    'positionDesc_goalkeeper': 'Strong focus and quick reactions. Goalkeeper suits those who want to be the last line of defense.',
    'positionDesc_defender': 'Strong positioning and physical duels. Defenders build the foundation for the team.',
    'positionDesc_midfielder': 'Vision and linking play. Midfielders connect defense and attack and control tempo.',
    'positionDesc_forward': 'Speed and bravery in front of goal. Forwards create and convert chances.',
    'positionDesc_default': 'A position that fits your playing style.',
    'quiz_0_question': 'What do you enjoy most on the pitch?',
    'quiz_0_subtitle': 'Pick what truly reflects your style',
    'quiz_0_option_0': 'Saving shots and quick reflexes',
    'quiz_0_option_1': 'Intercepting and defensive cover',
    'quiz_0_option_2': 'Distributing and linking defense to attack',
    'quiz_0_option_3': 'Scoring and creating chances',
    'quiz_1_question': 'Where are you usually during a match?',
    'quiz_1_subtitle': 'Your natural spot without overthinking',
    'quiz_1_option_0': 'Inside the box in front of goal',
    'quiz_1_option_1': 'Back line with defenders',
    'quiz_1_option_2': 'Midfield between both teams',
    'quiz_1_option_3': 'Near the opponent\'s goal',
    'quiz_2_question': 'What is your standout skill?',
    'quiz_2_subtitle': 'What teammates praise you for',
    'quiz_2_option_0': 'Reactions, timing and focus',
    'quiz_2_option_1': 'Strength in duels and defensive positioning',
    'quiz_2_option_2': 'Vision, passing and controlling play',
    'quiz_2_option_3': 'Speed, dribbling and finishing',
    'quiz_3_question': 'When the opponent attacks, what do you do first?',
    'quiz_3_subtitle': 'Your natural reaction under pressure',
    'quiz_3_option_0': 'Ready and tracking the ball toward goal',
    'quiz_3_option_1': 'Close space and intercept passes',
    'quiz_3_option_2': 'Press or win the ball in midfield',
    'quiz_3_option_3': 'Stay ready for a counter',
    'quiz_4_question': 'Which training excites you most?',
    'quiz_4_subtitle': 'What you love in practice',
    'quiz_4_option_0': 'Movement, jumping and catching drills',
    'quiz_4_option_1': 'Duels, cover and aerial balls',
    'quiz_4_option_2': 'Passing, control and moving between spaces',
    'quiz_4_option_3': 'Speed, shooting and dribbling',
    'quiz_5_question': 'How would you describe your style?',
    'quiz_5_subtitle': 'What sets you apart',
    'quiz_5_option_0': 'Calm and focused — last line',
    'quiz_5_option_1': 'Solid and organized — team foundation',
    'quiz_5_option_2': 'Creative and directing — heart of the team',
    'quiz_5_option_3': 'Bold and direct — hunts the goal',
    'ratingTestTitle': 'Rating test',
    'ratingTestCta': 'Weekly rating test',
    'ratingAdBadge': 'This week\'s challenge',
    'ratingAdTitle': 'Prove your level',
    'ratingAdBody':
        'Six high-energy drills. Complete the test in the app. Sending video is optional. Your card is coming.',
    'ratingAdCta': 'Start',
    'ratingAdPendingBadge': 'Under review',
    'ratingAdPendingTitle': 'Your test is under review',
    'ratingAdPendingBody':
        'Your performance is being reviewed. The result appears within 48 hours with a notification.',
    'ratingAdPendingCta': 'Status',
    'ratingAdResultBadge': 'Result ready',
    'ratingAdResultTitle': 'Your card is ready',
    'ratingAdResultBody': 'You finished the test. Tap to see your rating result and card.',
    'ratingAdResultCta': 'View',
    'ratingAdSubmittedBadge': 'Sent',
    'ratingAdSubmittedTitle': 'Your test is under review',
    'ratingAdSubmittedCta': 'Open',
    'ratingTestSendFailed': 'Could not send the test. Check the connection and try again.',
    'ratingGoHome': 'Home',
    'adminRatingLoadFailed':
        'Could not load tests. Sign in as admin again, then retry.',
    'ratingTestIntro':
        'Six drills for your position. Watch the example, complete each drill, then confirm the test in the app. Once per week. Sending videos on Instagram is optional.',
    'ratingTestRulesTitle': 'Test instructions',
    'ratingTestRulesBody':
        '1) Watch the example video for each drill and follow the how-to under it (pitch or home / rooftop / garden).\n'
        '2) Perform the drill safely. If you film yourself, do not cut the clip and do not walk between required reps.\n'
        '3) After all six drills, confirm the test in the app. Sending videos to @{handle} is optional and helps a more accurate review.\n'
        '4) Review takes up to 48 hours. You can take the test once per week.\n'
        '5) An ad may appear between drills, and a rewarded ad before the golden card.\n'
        '6) Use flat, safe ground. Do not perform a drill if the place is unsafe.',
    'ratingTestTermsTitle': 'Test terms',
    'ratingTestTermsBody':
        'I confirm the performance is genuine. If I send videos, they are of me and have no misleading edits. Sending them to @{handle} on Instagram is optional. I agree to coach review within 48 hours, including accept or reject. I understand the test is weekly and that ads are part of the experience.',
    'ratingTestTermsAgree': 'I agree to the test instructions and terms',
    'ratingTestStart': 'Start test',
    'ratingTestQuestionOf': 'Drill {current} of {total}',
    'ratingTestMarkDone': 'I completed this drill',
    'ratingTestNext': 'Next',
    'ratingTestFinish': 'Finish drills',
    'ratingTestSendTitle': 'You completed the six drills',
    'ratingTestSendBody':
        'You can confirm the test now in the app. Sending videos on Instagram is optional and not required to finish.',
    'ratingTestIgOptional': 'Optional',
    'ratingTestIgOptionalHint':
        'For a more accurate review, send the drill videos to @{handle} with your name as in the app. You can skip this step.',
    'ratingTestNameMustMatch':
        'If you send videos: use your name exactly as shown above. Any difference may block matching.',
    'ratingTestReadyMessage':
        'Rating test\nName: {name}\nUsername: @{username}\nCode: {code}\nSix drill videos attached in order.',
    'ratingTestCopyDetails': 'Copy ready message',
    'ratingTestOpenInstagram': 'Send videos on Instagram',
    'ratingTestIgConfirmTitle': 'Send the videos on Instagram',
    'ratingTestIgConfirmBody':
        'This opens @{handle} inbox and copies a ready message with your in-app name. Paste it in the chat and attach the six videos.',
    'ratingTestIgConfirmButton': 'Open Instagram',
    'ratingTestIgCopiedHint': 'Message copied. Paste it in the chat and attach the videos.',
    'ratingTestSubmit': 'Confirm finishing the test',
    'ratingTestReviewTitle': 'Under review',
    'ratingTestReviewBody':
        'Coaches and training experts are reviewing your performance. The result will appear within 48 hours, and we will send you a notification.',
    'ratingTestSubmitted':
        'Coaches and training experts are reviewing your performance. The result will appear within 48 hours, and we will send you a notification.',
    'ratingTestCooldown': 'You can take the test once a week. Days left: {days}.',
    'ratingTestPending':
        'Coaches and training experts are reviewing your performance. The result will appear within 48 hours, and we will send you a notification.',
    'ratingTestLoginRequired': 'Sign in to take the rating test.',
    'ratingTestCopied': 'Copied',
    'ratingCardTitle': 'Rating card',
    'ratingCardReady': 'Your card is ready',
    'ratingCardSharePost': 'Share as a post',
    'ratingCardShareInstagram': 'Share on Instagram',
    'ratingCardWaiting': 'The card is waiting for final review.',
    'ratingCardRewardedTitle': 'Watch an ad to unlock the golden card',
    'ratingCardRewardedBody':
        'Your card is ready. Watch the rewarded ad to reveal your golden card.',
    'ratingCardRewardedWatch': 'Watch ad and unlock card',
    'ratingPostPrivate': 'Private',
    'ratingMakePublic': 'Public',
    'ratingMadePublic': 'The card was published publicly.',
    'adminRatingTests': 'Rating tests',
    'adminRatingEmpty': 'No tests yet.',
    'adminRatingSubmitted': 'Awaiting scoring',
    'adminRatingPendingReview': 'Awaiting review',
    'adminRatingPublished': 'Published',
    'adminRatingRejected': 'Rejected',
    'adminRatingScores': 'Skill scores',
    'adminRatingOverall': 'Overall rating',
    'adminRatingOverallHint': 'Leave empty to use the average of the scores',
    'adminRatingFillAll': 'Enter every score and upload the card image before sending',
    'ratingProfileTitle': 'Skill rating',
    'adminRatingGenerate': 'Generate card',
    'adminRatingApprove': 'Approve and publish',
    'adminRatingReject': 'Reject',
    'adminRatingPickPhoto': 'Add photo',
    'adminRatingDownloadPhoto': 'Download profile photo',
    'adminRatingPhotoSaved': 'The player photo was saved to the gallery.',
    'adminRatingNoPhoto': 'This player has no profile photo.',
    'adminRatingPhotoFailed': 'Could not download the photo. Try again.',
    'adminRatingPickCard': 'Upload PNG card without background',
    'adminRatingPickCardHint':
        'Upload a transparent PNG of the card. The player sees it with tilt motion and glow.',
    'adminRatingSendImage': 'Send card and ratings',
    'adminRatingSent': 'Card and ratings sent. The post stays private until the player publishes it.',
    'adminRatingGenerated': 'Card generated and waiting for review.',
    'adminRatingPublishedOk': 'Card published and the player was notified.',
    'adminRatingScoreRange': 'Enter a number from 40 to 99',
    'pushRatingCardTitle': 'Your image is ready',
    'pushRatingCardBody': 'Your rating card arrived. It is private until you publish it.',
    'ratingStatPace': 'Pace',
    'ratingStatShooting': 'Shooting',
    'ratingStatPassing': 'Passing',
    'ratingStatDribbling': 'Dribbling',
    'ratingStatDefending': 'Defending',
    'ratingStatPhysical': 'Physical',
    'ratingStatGkStance': 'Stance',
    'ratingStatGkReflexes': 'Reflexes',
    'ratingStatGkHandling': 'Handling',
    'ratingStatGkCrosses': 'Crosses',
    'ratingStatGkKicking': 'Kicking',
    'ratingStatGkFocus': 'Focus',
    'ratingHowToTitle': 'How to take this test',
    'ratingHowToPace':
        '10×10 m shuttle speed test.\n'
        'Time: about 30 seconds of running plus 1 minute to set up and film.\n'
        'Gear: trainers, a phone to film (prop it up or ask someone), a timer, and two homemade markers (shoes, bottles, stones, or cans).\n'
        'On a pitch: place the markers 10 metres apart. Start in a sprint stance. Run 10 round trips at full speed with no rest between shuttles (100 m total). Film from the side so both markers and your full body are visible.\n'
        'At home / rooftop / garden: use flat safe ground. Measure about 10 large steps between markers. If the space is shorter, do the same number of reps on the longest line you have and write the distance in the Instagram message. Do not cut the video and do not walk between shuttles.',
    'ratingHowToShooting':
        'Shooting accuracy test.\n'
        'Time: 2–3 minutes.\n'
        'Gear: one ball and trainers. A homemade goal: a wall, a garage door, or two shoes/stones as posts.\n'
        'On a pitch: take 6–8 shots from 8–10 steps at a clear target. Film the ball, the target, and the result.\n'
        'At home / rooftop / garden: pick a solid wall or two shoe posts. Shoot for power and accuracy from 8–10 steps. If you have no football, use any mid-size ball and mention that in the message.',
    'ratingHowToPassing':
        'Short passing and first-touch test.\n'
        'Time: about 2 minutes.\n'
        'Gear: one ball. A partner if you have one, otherwise a wall.\n'
        'On a pitch: 10 short accurate passes with both feet and a clean first touch.\n'
        'At home / rooftop / garden: stand 4–6 steps from a wall or door. Pass and receive 10 times in a row. Keep the ball close. Film your body, the ball, and the wall.',
    'ratingHowToDribbling':
        'Slalom dribble then a burst.\n'
        'Time: 1–2 minutes.\n'
        'Gear: one ball plus 4 to 6 homemade poles (water bottles, shoes, cans, stones).\n'
        'On a pitch: zigzag through the poles then sprint 10 m with the ball.\n'
        'At home / rooftop / garden: line the markers about one step apart. Weave the ball through without hitting them, then burst to the farthest point you have. Film the full path.',
    'ratingHowToDefending':
        'Close down, clean cut, recover.\n'
        'Time: about 2 minutes.\n'
        'Gear: a ball if you have one, and one marker as a dummy opponent (shoe or bottle). No pitch required.\n'
        'On a pitch: close down the opponent/marker, make a light clean cut, then recover your stance quickly.\n'
        'At home / rooftop / garden: place a marker 6–8 steps away. Accelerate, slow down, nudge the ball or tap the marker, then drop back fast. Repeat 6 times. Film the approach and the recovery.',
    'ratingHowToPhysical':
        'Bodyweight fitness test. No equipment.\n'
        'Time: 30–45 seconds nonstop.\n'
        'Gear: a small space and trainers if you have them.\n'
        'Pitch, home, rooftop, or garden: 30 seconds of jumps, squats, or burpees as shown in the video. Do not stop and do not use weights or machines. Film your full body from the side.',
    'ratingHowToStance':
        'Goalkeeper stance test with a ball against a wall.\n'
        'Time: about 30 seconds.\n'
        'Gear: one ball plus a wall (house, garage, rooftop, garden). Gloves if you have them.\n'
        'Stand about 3 metres from the wall in a SET: low, heels up, hands ready. Throw into the wall, catch, and reset immediately. Repeat with no rest. Film your body, the wall, and the ball.',
    'ratingHowToReflexes':
        'Goalkeeper reflex test with a ball (15 seconds).\n'
        'Time: 15 seconds only.\n'
        'Gear: one ball plus a wall. Gloves if you have them.\n'
        'At home / rooftop / garden: same 3-metre gap. Throw hard at mixed heights and sides, catch or parry then secure immediately. Do not stop. Film your full body.',
    'ratingHowToHandling':
        'Goalkeeper handling test (15 seconds).\n'
        'Time: about 15 seconds.\n'
        'Gear: one ball plus a wall. Gloves if you have them.\n'
        'Throw into the wall and lock the ball to your chest with two hands: chest, high, low, right and left. If it spills, smother it at once. Catching, not punching. Film the hands and the ball.',
    'ratingSharePostContent':
        'I completed the weekly rating test. My overall rating is {overall}.',
    ...ExtendedUiMaps.en,
  };

  static const fr = {
    ...LocaleFr.core,
    ...ExtendedUiMaps.fr,
    ...RatingL10nMaps.fr,
  };

  static const es = {
    ...LocaleEs.core,
    ...ExtendedUiMaps.es,
    ...RatingL10nMaps.es,
  };

  static const de = {
    ...LocaleDe.core,
    ...ExtendedUiMaps.de,
    ...RatingL10nMaps.de,
  };

  static const it = {
    ...LocaleIt.core,
    ...ExtendedUiMaps.it,
    ...RatingL10nMaps.it,
  };

  static const tr = {
    ...LocaleTr.core,
    ...ExtendedUiMaps.tr,
    ...RatingL10nMaps.tr,
  };

  static const pt = {
    ...LocalePt.core,
    ...ExtendedUiMaps.pt,
    ...RatingL10nMaps.pt,
  };

  static const zh = {
    ...LocaleZh.core,
    ...ExtendedUiMaps.zh,
    ...RatingL10nMaps.zh,
  };

  static const ko = {
    ...LocaleKo.core,
    ...ExtendedUiMaps.ko,
    ...RatingL10nMaps.ko,
  };

  static const ja = {
    ...LocaleJa.core,
    ...ExtendedUiMaps.ja,
    ...RatingL10nMaps.ja,
  };

  static const ru = {
    ...LocaleRu.core,
    ...ExtendedUiMaps.ru,
    ...RatingL10nMaps.ru,
  };

  static const id = {
    ...LocaleId.core,
    ...ExtendedUiMaps.id,
    ...RatingL10nMaps.id,
  };

  static const hi = {
    ...LocaleHi.core,
    ...ExtendedUiMaps.hi,
    ...RatingL10nMaps.hi,
  };

  static const vi = {
    ...LocaleVi.core,
    ...ExtendedUiMaps.vi,
    ...RatingL10nMaps.vi,
  };

  static const trainingDayTitlesAr = [
    'بداية قوية',
    'تنشيط العضلات',
    'مرونة وتوازن',
    'قوة أساسية',
    'تحكم أولي',
    'استمرارية',
    'مراجعة الأسبوع الأول',
    'تمرير قصير',
    'تمرير طويل',
    'استلام وتمرير',
    'تحكم بالكرة',
    'مراوغة بسيطة',
    'تكتيك تمرير',
    'مراجعة الأسبوع الثاني',
    'سرعة انطلاق',
    'تغيير اتجاه',
    'قدرة تحمل',
    'قفز وقوة',
    'تسارع',
    'رد فعل',
    'لياقة عالية',
    'مراجعة الأسبوع الثالث',
    'مهارات متقدمة',
    'تكتيك هجومي',
    'تكتيك دفاعي',
    'لعب جماعي',
    'إنهاء هجوم',
    'ضغط عالي',
    'محاكاة مباراة',
    'التحدي النهائي',
  ];

  static const trainingDayTitlesEn = [
    'Strong start',
    'Muscle activation',
    'Flexibility & balance',
    'Core strength',
    'Initial control',
    'Consistency',
    'Week 1 review',
    'Short passing',
    'Long passing',
    'Receive & pass',
    'Ball control',
    'Simple dribbling',
    'Passing tactics',
    'Week 2 review',
    'Sprint speed',
    'Change of direction',
    'Endurance',
    'Jump & power',
    'Acceleration',
    'Reaction',
    'High fitness',
    'Week 3 review',
    'Advanced skills',
    'Attacking tactics',
    'Defensive tactics',
    'Team play',
    'Finishing',
    'High press',
    'Match simulation',
    'Final challenge',
  ];

  static const trainingDayTitlesFr = LocaleFr.trainingDayTitles;
  static const trainingDayTitlesEs = LocaleEs.trainingDayTitles;
  static const trainingDayTitlesDe = LocaleDe.trainingDayTitles;
  static const trainingDayTitlesIt = LocaleIt.trainingDayTitles;
  static const trainingDayTitlesTr = LocaleTr.trainingDayTitles;
  static const trainingDayTitlesPt = LocalePt.trainingDayTitles;
  static const trainingDayTitlesZh = LocaleZh.trainingDayTitles;
  static const trainingDayTitlesKo = LocaleKo.trainingDayTitles;
  static const trainingDayTitlesJa = LocaleJa.trainingDayTitles;
  static const trainingDayTitlesRu = LocaleRu.trainingDayTitles;
  static const trainingDayTitlesId = LocaleId.trainingDayTitles;
  static const trainingDayTitlesHi = LocaleHi.trainingDayTitles;
  static const trainingDayTitlesVi = LocaleVi.trainingDayTitles;

  static const exerciseNamesAr = ExerciseTranslationMaps.arNames;
  static const exerciseNamesEn = ExerciseTranslationMaps.enNames;
  static const exerciseNamesFr = ExerciseTranslationMaps.frNames;
  static const exerciseNamesEs = ExerciseTranslationMaps.esNames;
  static const exerciseNamesDe = ExerciseTranslationMaps.deNames;
  static const exerciseNamesIt = ExerciseTranslationMaps.itNames;
  static const exerciseNamesTr = ExerciseTranslationMaps.trNames;
  static const exerciseNamesPt = ExerciseTranslationMaps.ptNames;
  static const exerciseNamesZh = ExerciseTranslationMaps.zhNames;
  static const exerciseNamesKo = ExerciseTranslationMaps.koNames;
  static const exerciseNamesJa = ExerciseTranslationMaps.jaNames;
  static const exerciseNamesRu = ExerciseTranslationMaps.ruNames;
  static const exerciseNamesId = ExerciseTranslationMaps.idNames;
  static const exerciseNamesHi = ExerciseTranslationMaps.hiNames;
  static const exerciseNamesVi = ExerciseTranslationMaps.viNames;
  static const exerciseDescriptionsAr = ExerciseTranslationMaps.arDescriptions;
  static const exerciseDescriptionsEn = ExerciseTranslationMaps.enDescriptions;
  static const exerciseDescriptionsFr = ExerciseTranslationMaps.frDescriptions;
  static const exerciseDescriptionsEs = ExerciseTranslationMaps.esDescriptions;
  static const exerciseDescriptionsDe = ExerciseTranslationMaps.deDescriptions;
  static const exerciseDescriptionsIt = ExerciseTranslationMaps.itDescriptions;
  static const exerciseDescriptionsTr = ExerciseTranslationMaps.trDescriptions;
  static const exerciseDescriptionsPt = ExerciseTranslationMaps.ptDescriptions;
  static const exerciseDescriptionsZh = ExerciseTranslationMaps.zhDescriptions;
  static const exerciseDescriptionsKo = ExerciseTranslationMaps.koDescriptions;
  static const exerciseDescriptionsJa = ExerciseTranslationMaps.jaDescriptions;
  static const exerciseDescriptionsRu = ExerciseTranslationMaps.ruDescriptions;
  static const exerciseDescriptionsId = ExerciseTranslationMaps.idDescriptions;
  static const exerciseDescriptionsHi = ExerciseTranslationMaps.hiDescriptions;
  static const exerciseDescriptionsVi = ExerciseTranslationMaps.viDescriptions;

  static String normalizePositionKey(String? value) =>
      PositionKeys.normalize(value);

  static String? positionKeyFromArabic(String position) =>
      PositionKeys.keyFromArabicLabel(position);
}
