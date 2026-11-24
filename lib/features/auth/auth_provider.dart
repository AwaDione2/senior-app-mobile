import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';

/// The stub token from POST /auth/login — read by any authenticated
/// call (ApiClient(token: ref.watch(authTokenProvider))) until
/// AuthService issues real JWTs.
class AuthTokenController extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? token) => state = token;
}

final authTokenProvider = NotifierProvider<AuthTokenController, String?>(AuthTokenController.new);

/// Phone + PIN, held client-side across the whole signup wizard
/// (Inscription → Profil → Centres d'intérêt). Nothing is sent to the
/// API until the very last step — see interests_screen.dart's
/// "Créer mon compte", which is the only place that calls
/// AuthController.register(). Going "back" through any earlier step
/// before that is always safe: no account exists yet to conflict with.
class SignupCredentials {
  const SignupCredentials({this.phone = '', this.pin = ''});
  final String phone;
  final String pin;
}

class SignupCredentialsController extends Notifier<SignupCredentials> {
  @override
  SignupCredentials build() => const SignupCredentials();

  void set({required String phone, required String pin}) {
    state = SignupCredentials(phone: phone, pin: pin);
  }
}

final signupCredentialsProvider =
    NotifierProvider<SignupCredentialsController, SignupCredentials>(
        SignupCredentialsController.new);

/// Talks to POST /auth/login and POST /auth/register (see the
/// "Modules back-end" table in the technical proposal doc).
class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> login({required String phone, required String pin}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await ApiClient().post('/auth/login', {'phone': phone, 'pin': pin});
      ref.read(authTokenProvider.notifier).set(res['token'] as String);
    });
  }

  Future<void> register({required String phone, required String pin}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ApiClient().post('/auth/register', {'phone': phone, 'pin': pin});
      // Registering doesn't return a token (see AuthService) — log in right after.
      final res = await ApiClient().post('/auth/login', {'phone': phone, 'pin': pin});
      ref.read(authTokenProvider.notifier).set(res['token'] as String);
    });
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);
