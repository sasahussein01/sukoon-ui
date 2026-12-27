/// Sukoon Auth Plus (v73) — Google / Apple sign-in with Arabic
/// errors and a token bridge the host feeds to Supabase/Firebase.
/// Setup the host must do: OAuth client IDs + SHA-1 (Android),
/// iOS URL scheme, Sign in with Apple capability/entitlements,
/// passkey domain association files. No keys live in this package.
library;

import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

const sukoonAuthPlusVersion = '73.0.0';

/// Normalized social credential for the host backend bridge.
class SukoonSocialCredential {
  const SukoonSocialCredential({
    required this.provider,
    this.idToken,
    this.accessToken,
    this.email,
    this.displayName,
  });
  final String provider; // google | apple
  final String? idToken;
  final String? accessToken;
  final String? email;
  final String? displayName;
}

abstract final class SukoonSocialAuth {
  static bool _googleReady = false;

  static Future<SukoonResult<SukoonSocialCredential>> google({
    String? serverClientId,
  }) async {
    try {
      if (!_googleReady) {
        await GoogleSignIn.instance.initialize(
          serverClientId: serverClientId,
        );
        _googleReady = true;
      }
      final account = await GoogleSignIn.instance.authenticate();
      final auth = account.authentication;
      return SukoonOk(SukoonSocialCredential(
        provider: 'google',
        idToken: auth.idToken,
        email: account.email,
        displayName: account.displayName,
      ));
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const SukoonErr('اتلغى تسجيل الدخول');
      }
      return const SukoonErr('تعذر تسجيل الدخول بجوجل، حاول تاني');
    } catch (_) {
      return const SukoonErr('تعذر تسجيل الدخول بجوجل، حاول تاني');
    }
  }

  static Future<SukoonResult<SukoonSocialCredential>> apple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final name = [credential.givenName, credential.familyName]
          .whereType<String>()
          .join(' ')
          .trim();
      return SukoonOk(SukoonSocialCredential(
        provider: 'apple',
        idToken: credential.identityToken,
        email: credential.email,
        displayName: name.isEmpty ? null : name,
      ));
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return const SukoonErr('اتلغى تسجيل الدخول');
      }
      return const SukoonErr('تعذر تسجيل الدخول بآبل، حاول تاني');
    } catch (_) {
      return const SukoonErr('تعذر تسجيل الدخول بآبل، حاول تاني');
    }
  }

  static Future<void> signOutGoogle() => GoogleSignIn.instance.signOut();
}
