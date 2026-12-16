import 'package:firebase_auth/firebase_auth.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// The signed-in account, without any Firebase type leaking into the app.
class AuthUser {
  final String uid;
  final String email;
  final bool emailVerified;

  const AuthUser({
    required this.uid,
    required this.email,
    required this.emailVerified,
  });
}

/// Every call throws [AppException] only.
abstract class AuthRepository {
  AuthUser? get currentUser;

  /// Waits until Firebase has restored the saved session. On the web the
  /// session loads asynchronously, so [currentUser] is null at first.
  Future<AuthUser?> waitForSession();

  Future<AuthUser> signUp({required String email, required String password});

  Future<AuthUser> signIn({required String email, required String password});

  Future<void> sendEmailVerification();

  /// Reloads the account from the server and returns it, so a link
  /// clicked in the email is seen without signing in again.
  Future<AuthUser?> reloadUser();

  Future<void> sendPasswordResetEmail(String email);

  /// Needed by Firebase before deleting the account or changing the email.
  Future<void> reauthenticate({required String password});

  Future<void> deleteAccount();

  Future<void> signOut();
}

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;

  FirebaseAuthRepository({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  static AuthUser? _map(User? user) => user == null
      ? null
      : AuthUser(
          uid: user.uid,
          email: user.email ?? "",
          emailVerified: user.emailVerified,
        );

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw AppException.from(error);
    }
  }

  User get _requireUser =>
      _auth.currentUser ??
      (throw const AppException(
        "Your session has ended. Please sign in again.",
        code: "no-current-user",
      ));

  @override
  AuthUser? get currentUser => _map(_auth.currentUser);

  @override
  Future<AuthUser?> waitForSession() async =>
      _map(await _auth.authStateChanges().first);

  @override
  Future<AuthUser> signUp({required String email, required String password}) =>
      _guard(() async {
        final result = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        return _map(result.user)!;
      });

  @override
  Future<AuthUser> signIn({required String email, required String password}) =>
      _guard(() async {
        final result = await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        return _map(result.user)!;
      });

  @override
  Future<void> sendEmailVerification() =>
      _guard(() => _requireUser.sendEmailVerification());

  @override
  Future<AuthUser?> reloadUser() => _guard(() async {
    await _auth.currentUser?.reload();
    return _map(_auth.currentUser);
  });

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> reauthenticate({required String password}) => _guard(() {
    final user = _requireUser;
    final credential = EmailAuthProvider.credential(
      email: user.email ?? "",
      password: password,
    );
    return user.reauthenticateWithCredential(credential);
  });

  @override
  Future<void> deleteAccount() => _guard(() => _requireUser.delete());

  @override
  Future<void> signOut() => _guard(() => _auth.signOut());
}
