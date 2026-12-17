import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/guest_post_service.dart';

final guestPostServiceProvider =
    Provider<GuestPostService>((ref) => GuestPostService());
