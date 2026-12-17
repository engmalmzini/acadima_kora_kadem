import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../l10n/app_localizations.dart';
import '../core/constants/position_keys.dart';
import '../models/google_auth_result.dart';
import '../models/user_model.dart';
import 'fcm_service.dart';
import 'storage_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId:
        '831685604564-bn2rfbe3bg5ob9j31sts55ps21suhj4b.apps.googleusercontent.com',
  );

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> registerWithEmail(String email, String password) {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> loginWithEmail(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> logout() async {
    await FcmService.onUserSignedOut();
    await _auth.signOut();
    try {
      await _googleSignIn.signOut();
      await _googleSignIn.disconnect();
    } catch (_) {
      // disconnect قد يفشل إن لم يكن هناك جلسة Google نشطة
    }
  }

  bool get isSignedIn => _auth.currentUser != null;

  bool get isAnonymousGuest =>
      _auth.currentUser != null && _auth.currentUser!.isAnonymous;

  bool get isRegisteredAccount => isSignedIn && !isAnonymousGuest;

  /// تسجيل الدخول بجوجل. إن لم يكن للمستخدم ملف في Firestore يُنشأ تلقائياً.
  /// يُرجع null إذا ألغى المستخدم نافذة جوجل.
  Future<GoogleAuthResult?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;
    if (googleAuth.idToken == null && googleAuth.accessToken == null) {
      throw FirebaseAuthException(
        code: 'google-token-missing',
        message: AppLocalizations.current.googleSignInFailed,
      );
    }

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final anonymous = _auth.currentUser;
    final linkingAnonymous = anonymous != null && anonymous.isAnonymous;

    late final UserCredential userCredential;
    if (linkingAnonymous) {
      try {
        userCredential = await anonymous.linkWithCredential(credential);
      } on FirebaseAuthException catch (e) {
        // حساب جوجل موجود مسبقاً — لا يمكن دمجه مع الضيف الحالي.
        if (e.code == 'credential-already-in-use' ||
            e.code == 'email-already-in-use' ||
            e.code == 'provider-already-linked') {
          userCredential = await _auth.signInWithCredential(credential);
        } else {
          rethrow;
        }
      }
    } else {
      userCredential = await _auth.signInWithCredential(credential);
    }

    final firebaseUser = userCredential.user;
    if (firebaseUser == null) {
      throw FirebaseAuthException(
        code: 'google-sign-in-failed',
        message: AppLocalizations.current.googleSignInFailed,
      );
    }

    final isNewAuthUser =
        userCredential.additionalUserInfo?.isNewUser ?? false;

    UserModel? existing;
    try {
      existing = await getUserProfile(firebaseUser.uid);
    } catch (e, st) {
      debugPrint('getUserProfile failed after Google sign-in: $e\n$st');
      existing = null;
    }

    if (existing != null) {
      if (existing.isSuspended) {
        await logout();
        throw FirebaseAuthException(
          code: 'account-suspended',
          message: AppLocalizations.current.accountSuspended,
        );
      }
      if (existing.isGuest || linkingAnonymous) {
        await _firestore.collection('users').doc(firebaseUser.uid).set(
          {
            'isGuest': false,
            if ((firebaseUser.email ?? '').isNotEmpty)
              'email': firebaseUser.email,
            if ((firebaseUser.photoURL ?? '').isNotEmpty &&
                (existing.photoUrl == null || existing.photoUrl!.isEmpty))
              'photoUrl': firebaseUser.photoURL,
          },
          SetOptions(merge: true),
        );
        existing = existing.copyWith(
          isGuest: false,
          email: (firebaseUser.email ?? '').isNotEmpty
              ? firebaseUser.email!
              : existing.email,
        );
      }
      await FcmService.bindUser(firebaseUser.uid);
      return GoogleAuthResult(
        credential: userCredential,
        isNewUser: false,
        profile: existing,
      );
    }

    final email = firebaseUser.email ?? googleUser.email;
    if (email.isEmpty) {
      await logout();
      throw FirebaseAuthException(
        code: 'google-no-email',
        message: AppLocalizations.current.googleNoEmail,
      );
    }

    final displayName = (firebaseUser.displayName ?? googleUser.displayName)
                ?.trim()
                .isNotEmpty ==
            true
        ? (firebaseUser.displayName ?? googleUser.displayName)!.trim()
        : email.split('@').first;

    final username = await _generateUniqueUsernameSafe(
      email,
      displayName,
      firebaseUser.uid,
    );

    final profile = UserModel(
      uid: firebaseUser.uid,
      email: email,
      username: username,
      displayName: displayName,
      photoUrl: firebaseUser.photoURL ?? googleUser.photoUrl,
      position: PositionKeys.midfielder,
      rank: AppLocalizations.current.rankBeginner,
      rankPoints: 0,
      createdAt: DateTime.now(),
    );

    await _ensureUserProfile(profile);
    await FcmService.bindUser(firebaseUser.uid);

    return GoogleAuthResult(
      credential: userCredential,
      isNewUser: isNewAuthUser,
      profile: profile,
    );
  }

  static String _randomNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  static String _sha256of(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }

  /// تسجيل الدخول بـ Apple. مطلوب على iOS لأن التطبيق يوفّر Google Sign-In.
  Future<GoogleAuthResult?> signInWithApple() async {
    final rawNonce = _randomNonce();
    final nonce = _sha256of(rawNonce);

    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: nonce,
    );

    final idToken = appleCredential.identityToken;
    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(
        code: 'apple-token-missing',
        message: AppLocalizations.current.appleSignInFailed,
      );
    }

    final oauthCredential = OAuthProvider('apple.com').credential(
      idToken: idToken,
      rawNonce: rawNonce,
      accessToken: appleCredential.authorizationCode,
    );

    final anonymous = _auth.currentUser;
    final linkingAnonymous = anonymous != null && anonymous.isAnonymous;

    late final UserCredential userCredential;
    if (linkingAnonymous) {
      try {
        userCredential = await anonymous.linkWithCredential(oauthCredential);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'credential-already-in-use' ||
            e.code == 'email-already-in-use' ||
            e.code == 'provider-already-linked') {
          userCredential = await _auth.signInWithCredential(oauthCredential);
        } else {
          rethrow;
        }
      }
    } else {
      userCredential = await _auth.signInWithCredential(oauthCredential);
    }

    final firebaseUser = userCredential.user;
    if (firebaseUser == null) {
      throw FirebaseAuthException(
        code: 'apple-sign-in-failed',
        message: AppLocalizations.current.appleSignInFailed,
      );
    }

    final isNewAuthUser =
        userCredential.additionalUserInfo?.isNewUser ?? false;

    UserModel? existing;
    try {
      existing = await getUserProfile(firebaseUser.uid);
    } catch (e, st) {
      debugPrint('getUserProfile failed after Apple sign-in: $e\n$st');
      existing = null;
    }

    final appleName = [
      appleCredential.givenName,
      appleCredential.familyName,
    ].whereType<String>().where((part) => part.trim().isNotEmpty).join(' ').trim();

    if (appleName.isNotEmpty) {
      try {
        await firebaseUser.updateDisplayName(appleName);
      } catch (_) {}
    }

    if (existing != null) {
      if (existing.isSuspended) {
        await logout();
        throw FirebaseAuthException(
          code: 'account-suspended',
          message: AppLocalizations.current.accountSuspended,
        );
      }
      if (existing.isGuest || linkingAnonymous) {
        await _firestore.collection('users').doc(firebaseUser.uid).set(
          {
            'isGuest': false,
            if ((firebaseUser.email ?? '').isNotEmpty)
              'email': firebaseUser.email,
            if (appleName.isNotEmpty && existing.displayName.trim().isEmpty)
              'displayName': appleName,
          },
          SetOptions(merge: true),
        );
        existing = existing.copyWith(
          isGuest: false,
          email: (firebaseUser.email ?? '').isNotEmpty
              ? firebaseUser.email!
              : existing.email,
          displayName: appleName.isNotEmpty && existing.displayName.trim().isEmpty
              ? appleName
              : existing.displayName,
        );
      }
      await FcmService.bindUser(firebaseUser.uid);
      return GoogleAuthResult(
        credential: userCredential,
        isNewUser: false,
        profile: existing,
      );
    }

    final email = firebaseUser.email ?? '';
    if (email.isEmpty) {
      await logout();
      throw FirebaseAuthException(
        code: 'apple-no-email',
        message: AppLocalizations.current.googleNoEmail,
      );
    }

    final displayName = appleName.isNotEmpty
        ? appleName
        : ((firebaseUser.displayName ?? '').trim().isNotEmpty
            ? firebaseUser.displayName!.trim()
            : email.split('@').first);

    final username = await _generateUniqueUsernameSafe(
      email,
      displayName,
      firebaseUser.uid,
    );

    final profile = UserModel(
      uid: firebaseUser.uid,
      email: email,
      username: username,
      displayName: displayName,
      photoUrl: firebaseUser.photoURL,
      position: PositionKeys.midfielder,
      rank: AppLocalizations.current.rankBeginner,
      rankPoints: 0,
      createdAt: DateTime.now(),
    );

    await _ensureUserProfile(profile);
    await FcmService.bindUser(firebaseUser.uid);

    return GoogleAuthResult(
      credential: userCredential,
      isNewUser: isNewAuthUser,
      profile: profile,
    );
  }

  /// ترقية ضيف Firebase Anonymous إلى حساب بكلمة مرور (نفس الـ uid).
  /// يسمح لاحقاً بتسجيل الدخول من أي جهاز عبر البريد أو اسم المستخدم.
  Future<UserModel> upgradeGuestWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final user = _auth.currentUser;
    if (user == null || !user.isAnonymous) {
      throw StateError(AppLocalizations.current.setPasswordOnlyGuest);
    }

    final normalizedEmail = email.trim();
    final credential = EmailAuthProvider.credential(
      email: normalizedEmail,
      password: password,
    );
    await user.linkWithCredential(credential);

    await _firestore.collection('users').doc(user.uid).set(
      {
        'email': normalizedEmail,
        'isGuest': false,
      },
      SetOptions(merge: true),
    );

    await FcmService.bindUser(user.uid);
    final profile = await getUserProfile(user.uid);
    if (profile == null) {
      throw StateError(AppLocalizations.current.googleSignInFailed);
    }
    return profile.copyWith(email: normalizedEmail, isGuest: false);
  }

  Future<void> _ensureUserProfile(UserModel user) async {
    try {
      await createUserProfile(user);
    } catch (e, st) {
      debugPrint('createUserProfile failed: $e\n$st');
      try {
        await _firestore.collection('users').doc(user.uid).set(
          {
            'uid': user.uid,
            'email': user.email,
            'username': user.username,
            'displayName': user.displayName,
            'photoUrl': user.photoUrl,
            'position': user.position,
            'rank': user.rank,
            'rankPoints': user.rankPoints,
            'createdAt': user.createdAt.toIso8601String(),
          },
          SetOptions(merge: true),
        );
      } catch (e2, st2) {
        debugPrint('createUserProfile merge fallback failed: $e2\n$st2');
      }
    }
  }

  Future<String> _generateUniqueUsernameSafe(
    String email,
    String displayName,
    String uid,
  ) async {
    try {
      return await _generateUniqueUsername(email, displayName);
    } catch (e, st) {
      debugPrint('username lookup failed: $e\n$st');
      var fallback = email.split('@').first.toLowerCase();
      fallback = fallback.replaceAll(RegExp(r'[^a-z0-9]'), '');
      if (fallback.length < 3) {
        fallback = 'player${uid.substring(0, 6)}';
      }
      if (fallback.length > 16) {
        fallback = fallback.substring(0, 16);
      }
      return fallback;
    }
  }

  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists || doc.data() == null) return null;
      final data = Map<String, dynamic>.from(doc.data()!);
      data['uid'] ??= uid;
      return UserModel.fromJson(data);
    } catch (e, st) {
      debugPrint('getUserProfile parse/read error for $uid: $e\n$st');
      return null;
    }
  }

  Future<void> createUserProfile(UserModel user) async {
    await _firestore.collection('users').doc(user.uid).set(user.toJson());
  }

  /// إنشاء حساب ضيف مرتبط بالجهاز (Firebase Anonymous Auth).
  Future<UserModel> createGuestAccount({
    required String displayName,
    File? photo,
    required String position,
    required String rank,
    required int rankPoints,
    required String guestDeviceId,
  }) async {
    if (_auth.currentUser != null && !_auth.currentUser!.isAnonymous) {
      throw StateError(AppLocalizations.current.fullAccountSignedIn);
    }

    if (_auth.currentUser?.isAnonymous != true) {
      await _auth.signInAnonymously();
    }

    final uid = _auth.currentUser!.uid;
    String? photoUrl;
    if (photo != null) {
      try {
        photoUrl = await StorageService().uploadProfilePhoto(uid, photo);
      } catch (e, st) {
        debugPrint('Guest photo upload failed: $e\n$st');
      }
    }

    final username = await _generateGuestUsername(displayName, uid);

    final profile = UserModel(
      uid: uid,
      email: '',
      username: username,
      displayName: displayName,
      photoUrl: photoUrl,
      position: position,
      rank: rank,
      rankPoints: rankPoints,
      isGuest: true,
      guestDeviceId: guestDeviceId,
      createdAt: DateTime.now(),
    );

    await _ensureUserProfile(profile);
    await FcmService.bindUser(uid);
    return profile;
  }

  Future<void> syncGuestRankFromProgress({
    required int rankPoints,
    required String rank,
  }) async {
    final user = _auth.currentUser;
    if (user == null || !user.isAnonymous) return;
    await _firestore.collection('users').doc(user.uid).set(
      {'rankPoints': rankPoints, 'rank': rank},
      SetOptions(merge: true),
    );
  }

  Future<String> _generateGuestUsername(String displayName, String uid) async {
    var base = displayName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (base.length < 3) base = 'guest';
    if (base.length > 12) base = base.substring(0, 12);
    var candidate = base;
    var suffix = 0;
    while (!await isUsernameAvailable(candidate)) {
      suffix++;
      candidate = '$base$suffix';
    }
    return candidate;
  }

  Future<String> _generateUniqueUsername(String email, String displayName) async {
    var base = email.split('@').first.toLowerCase();
    base = base.replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (base.length < 3) {
      base = displayName
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]'), '');
    }
    if (base.length < 3) {
      base = 'player';
    }
    if (base.length > 16) {
      base = base.substring(0, 16);
    }

    var candidate = base;
    var suffix = 0;
    while (!await isUsernameAvailable(candidate)) {
      suffix++;
      final trimmed = base.substring(0, base.length.clamp(3, 14));
      candidate = '$trimmed$suffix';
    }
    return candidate;
  }

  Future<bool> isUsernameAvailable(String username) async {
    final snapshot = await _firestore
        .collection('users')
        .where('username', isEqualTo: username.toLowerCase())
        .limit(1)
        .get();
    return snapshot.docs.isEmpty;
  }

  Future<UserCredential> loginWithEmailOrUsername(
    String input,
    String password,
  ) async {
    String email;
    if (input.contains('@')) {
      email = input.trim();
    } else {
      final snapshot = await _firestore
          .collection('users')
          .where('username', isEqualTo: input.trim().toLowerCase())
          .limit(1)
          .get();
      if (snapshot.docs.isEmpty) {
        throw FirebaseAuthException(
          code: 'user-not-found',
          message: AppLocalizations.current.invalidCredentials,
        );
      }
      final data = snapshot.docs.first.data();
      email = (data['email'] as String?)?.trim() ?? '';

      final isSuspended = data['isSuspended'] as bool? ?? false;
      if (isSuspended) {
        throw FirebaseAuthException(
          code: 'account-suspended',
          message: AppLocalizations.current.accountSuspended,
        );
      }
      if (email.isEmpty || (data['isGuest'] as bool? ?? false)) {
        throw FirebaseAuthException(
          code: 'guest-needs-password',
          message: AppLocalizations.current.guestNeedsPasswordToLogin,
        );
      }
    }

    try {
      return await loginWithEmail(email, password);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        throw FirebaseAuthException(
          code: e.code,
          message: AppLocalizations.current.invalidCredentials,
        );
      }
      if (e.code == 'wrong-password') {
        throw FirebaseAuthException(
          code: e.code,
          message: AppLocalizations.current.wrongPassword,
        );
      }
      throw e;
    }
  }
}
