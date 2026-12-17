import 'package:firebase_auth/firebase_auth.dart';
import 'user_model.dart';

class GoogleAuthResult {
  final UserCredential credential;
  final bool isNewUser;
  final UserModel profile;

  const GoogleAuthResult({
    required this.credential,
    required this.isNewUser,
    required this.profile,
  });
}
