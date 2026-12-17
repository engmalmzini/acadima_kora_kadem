import '../../l10n/app_localizations.dart';

/// @deprecated Use [AppLocalizations.of] or `context.l10n` instead.
@Deprecated('Use AppLocalizations.of(context) or context.l10n')
class AppStrings {
  static AppLocalizations get _l => AppLocalizations.current;

  static String get appName => _l.appName;
  static String get goalkeeper => _l.goalkeeper;
  static String get defender => _l.defender;
  static String get midfielder => _l.midfielder;
  static String get forward => _l.forward;
  static List<String> get positions => [
        goalkeeper,
        defender,
        midfielder,
        forward,
      ];
  static String get rankBeginner => _l.rankBeginner;
  static String get rankAmateur => _l.rankAmateur;
  static String get rankIntermediate => _l.rankIntermediate;
  static String get rankProfessional => _l.rankProfessional;
  static String get rankStar => _l.rankStar;
  static List<String> get guestRanks => [
        rankBeginner,
        rankAmateur,
        rankIntermediate,
        rankProfessional,
        rankStar,
      ];
  static String get invalidCredentials => _l.invalidCredentials;
  static String get wrongPassword => _l.wrongPassword;
  static String get accountSuspended => _l.accountSuspended;
  static String get usernameTaken => _l.usernameReserved;
  static String get usernameAvailable => _l.usernameAvailable;
  static String get usernameReserved => _l.usernameReserved;
  static String get googleSignInFailed => _l.googleSignInFailed;
  static String get googleNoEmail => _l.googleNoEmail;
  static String get guestPostsClaimTitle => _l.guestPostsClaimTitle;
  static String guestPostsClaimBody(int count) => _l.guestPostsClaimBody(count);
  static String get guestPostsClaimYes => _l.guestPostsClaimYes;
  static String get guestPostsClaimNo => _l.guestPostsClaimNo;
  static String guestPostsLinked(int count) => _l.guestPostsLinked(count);
  static String get guestPostsKeptAnonymous => _l.guestPostsKeptAnonymous;
  static String get linkGuestPostsSettingTitle => _l.linkGuestPostsSettingTitle;
  static String get linkGuestPostsSettingSubtitle =>
      _l.linkGuestPostsSettingSubtitle;
  static String get linkGuestPostsEnabled => _l.linkGuestPostsEnabled;
  static String get linkGuestPostsDisabled => _l.linkGuestPostsDisabled;
  static String get participationIntroTitle => _l.participationIntroTitle;
  static String get participationIntroBody => _l.participationIntroBody;
  static String get continueAsGuest => _l.continueAsGuest;
  static String get loginOrRegister => _l.loginOrRegister;
  static String get guestSetupTitle => _l.guestSetupTitle;
  static String get guestSetupSubtitle => _l.guestSetupSubtitle;
  static String get guestDisplayNameLabel => _l.guestDisplayNameLabel;
  static String get follow => _l.follow;
  static String get unfollow => _l.unfollow;
  static String get followers => _l.followers;
  static String get guestAccountNote => _l.guestAccountNote;
  static String get videoWarningTitle => _l.videoWarningTitle;
  static String get videoWarningBody => _l.videoWarningBody;
  static String get compressingMedia => _l.compressingMedia;
  static String get uploadingImage => _l.uploadingImage;
  static String get uploadingVideo => _l.uploadingVideo;
  static String get videoTooLong => _l.videoTooLong;
}
