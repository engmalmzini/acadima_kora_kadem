class AppConfigModel {
  const AppConfigModel({
    required this.adsEnabled,
    required this.appDisabled,
  });

  final bool adsEnabled;
  final bool appDisabled;

  static const defaults = AppConfigModel(
    adsEnabled: true,
    appDisabled: false,
  );

  AppConfigModel copyWith({
    bool? adsEnabled,
    bool? appDisabled,
  }) {
    return AppConfigModel(
      adsEnabled: adsEnabled ?? this.adsEnabled,
      appDisabled: appDisabled ?? this.appDisabled,
    );
  }
}
