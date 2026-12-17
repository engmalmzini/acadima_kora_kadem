import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/guest_session_service.dart';

final guestSessionServiceProvider =
    Provider<GuestSessionService>((ref) => GuestSessionService());
