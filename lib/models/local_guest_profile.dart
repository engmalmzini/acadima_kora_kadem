import '../../l10n/app_localizations.dart';

class LocalGuestProfile {
  final String displayName;
  final String rank;
  final String deviceId;

  const LocalGuestProfile({
    required this.displayName,
    required this.rank,
    required this.deviceId,
  });

  Map<String, dynamic> toJson() => {
        'displayName': displayName,
        'rank': rank,
        'deviceId': deviceId,
      };

  factory LocalGuestProfile.fromJson(Map<String, dynamic> json) {
    return LocalGuestProfile(
      displayName: json['displayName'] as String? ??
          AppLocalizations.current.guestDefaultName,
      rank: json['rank'] as String? ?? AppLocalizations.current.rankBeginner,
      deviceId: json['deviceId'] as String? ?? '',
    );
  }
}
