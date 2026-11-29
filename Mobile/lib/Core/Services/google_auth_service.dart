import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  Future<String> signIn() async {
    if (!_googleSignIn.supportsAuthenticate()) {
      throw UnsupportedError(
        'Google authentication is not supported on this platform.',
      );
    }

    final account = await _googleSignIn.authenticate();

    final idToken = account.authentication.idToken;

    if (idToken == null) {
      throw Exception('Google ID token is null');
    }

    return idToken;
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }
}
