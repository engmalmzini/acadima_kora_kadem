import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import '../models/post_model.dart';

class GuestIdentity {
  final String name;
  final String rank;

  GuestIdentity({required this.name, required this.rank});

  factory GuestIdentity.defaults() => GuestIdentity(
        name: AppLocalizations.current.guestDefaultName,
        rank: AppLocalizations.current.rankBeginner,
      );
}

final guestIdentityProvider =
    StateNotifierProvider<GuestIdentityNotifier, GuestIdentity?>((ref) {
  return GuestIdentityNotifier();
});

class GuestIdentityNotifier extends StateNotifier<GuestIdentity?> {
  GuestIdentityNotifier() : super(null);

  void setGuest(String name, String rank) {
    state = GuestIdentity(name: name, rank: rank);
  }

  void clear() => state = null;
}

final selectedPostProvider = StateProvider<PostModel?>((ref) => null);
