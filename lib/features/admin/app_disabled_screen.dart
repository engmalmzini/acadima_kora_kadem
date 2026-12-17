import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/admin_config.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/locale_provider.dart';
import '../settings/widgets/settings_search_bar.dart';
import 'admin_access.dart';

/// شاشة بيضاء لجميع المستخدمين عند تفعيل إيقاف التطبيق — مع مربع بحث يبدو كإعدادات.
class AppDisabledScreen extends ConsumerStatefulWidget {
  const AppDisabledScreen({super.key});

  @override
  ConsumerState<AppDisabledScreen> createState() => _AppDisabledScreenState();
}

class _AppDisabledScreenState extends ConsumerState<AppDisabledScreen> {
  final _searchController = TextEditingController();
  final _navigatorKey = GlobalKey<NavigatorState>();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _tryAdminAccess(String value) {
    final opened = tryOpenHiddenAdminPanel(
      value,
      navigator: _navigatorKey.currentState,
    );
    if (!opened) return;

    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  void _onSearchChanged(String value) {
    if (isAdminAccessCode(value)) {
      _tryAdminAccess(value);
      return;
    }
    setState(() => _searchQuery = value);
  }

  void _onSearchSubmitted(String value) => _tryAdminAccess(value);

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final l10n = AppLocalizations.forLanguage(locale.languageCode);
    final isSearching =
        _searchQuery.trim().isNotEmpty && !isAdminAccessCode(_searchQuery);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
        Locale('fr'),
        Locale('es'),
        Locale('de'),
        Locale('it'),
        Locale('tr'),
        Locale('pt'),
        Locale('zh'),
        Locale('ko'),
        Locale('ja'),
        Locale('ru'),
        Locale('id'),
        Locale('hi'),
        Locale('vi'),
      ],
      home: Directionality(
        textDirection: locale.languageCode == 'ar'
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF111111),
            elevation: 0,
            centerTitle: true,
            title: Text(
              l10n.settingsTitle,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: Color(0xFF111111),
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                l10n.settingsYourSettings,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                  color: Color(0xFF111111),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.settingsCustomize,
                style: const TextStyle(
                  color: Color(0xFF666666),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              SettingsSearchBar(
                controller: _searchController,
                onChanged: _onSearchChanged,
                onSubmitted: _onSearchSubmitted,
                onClear: _clearSearch,
                lightStyle: true,
              ),
              if (isSearching)
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.settingsSearchNoResults,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
