import 'package:firebase_auth/firebase_auth.dart';
import 'package:yas_martix/core/app/app_dependencies.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/data/repositories/authentication/auth_repository.dart';
import 'package:yas_martix/core/data/repositories/user/user_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';
import 'package:yas_martix/core/utils/network/network_info.dart';

import '../widgets/widget_test_helpers.dart';

/// The account every test can sign in with.
const demoEmail = "yassin@yasmartix.com";
const demoPassword = "Secret#123";
const demoUser = UserModel(
  id: "demo-uid",
  firstName: "Yassin",
  lastName: "Abaker",
  userName: "yassin_abaker",
  email: demoEmail,
  phoneNumber: "01012345678",
);

class _Account {
  final String uid;
  final String email;
  String password;
  bool verified;
  _Account(this.uid, this.email, this.password, this.verified);
}

/// In-memory Firebase Auth that fails the same way the real one does
/// (errors go through [AppException.from], like the real repository).
class FakeAuthRepository implements AuthRepository {
  final Map<String, _Account> _accounts = {};
  _Account? _current;
  int _nextId = 1;

  /// Records calls so tests can check their order.
  final List<String> calls = [];
  int verificationEmailsSent = 0;
  final List<String> resetEmailsSent = [];

  FakeAuthRepository({bool withDemoAccount = true, bool signedIn = false}) {
    if (withDemoAccount) {
      _accounts[demoEmail] = _Account(
        demoUser.id,
        demoEmail,
        demoPassword,
        true,
      );
      if (signedIn) _current = _accounts[demoEmail];
    }
  }

  Never _fail(String code) =>
      throw AppException.from(FirebaseAuthException(code: code));

  AuthUser _map(_Account a) =>
      AuthUser(uid: a.uid, email: a.email, emailVerified: a.verified);

  /// Simulates the user clicking the link in the verification email.
  void verifyEmail(String email) => _accounts[email]!.verified = true;

  @override
  AuthUser? get currentUser => _current == null ? null : _map(_current!);

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
  }) async {
    calls.add("signUp");
    if (_accounts.containsKey(email)) _fail("email-already-in-use");
    final account = _Account("uid-${_nextId++}", email, password, false);
    _accounts[email] = account;
    _current = account;
    return _map(account);
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    calls.add("signIn");
    final account = _accounts[email.trim()];
    if (account == null || account.password != password) {
      _fail("invalid-credential");
    }
    _current = account;
    return _map(account);
  }

  @override
  Future<void> sendEmailVerification() async {
    calls.add("sendEmailVerification");
    verificationEmailsSent++;
  }

  @override
  Future<AuthUser?> reloadUser() async => currentUser;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    calls.add("sendPasswordResetEmail");
    resetEmailsSent.add(email.trim());
  }

  @override
  Future<void> reauthenticate({required String password}) async {
    calls.add("reauthenticate");
    if (_current == null) _fail("user-mismatch");
    if (_current!.password != password) _fail("invalid-credential");
  }

  @override
  Future<void> deleteAccount() async {
    calls.add("deleteAccount");
    if (_current == null) return;
    _accounts.remove(_current!.email);
    _current = null;
  }

  @override
  Future<void> signOut() async {
    calls.add("signOut");
    _current = null;
  }
}

/// In-memory `users` collection.
class FakeUserRepository implements UserRepository {
  final Map<String, UserModel> users = {};
  bool failOnSave = false;
  final List<String> calls = [];

  FakeUserRepository({bool withDemoUser = true}) {
    if (withDemoUser) users[demoUser.id] = demoUser;
  }

  @override
  Future<void> saveUser(UserModel user) async {
    calls.add("saveUser");
    if (failOnSave) {
      throw const AppException("You don't have permission to do this.");
    }
    users[user.id] = user;
  }

  @override
  Future<UserModel?> fetchUser(String uid) async => users[uid];

  @override
  Future<void> updateFields(String uid, Map<String, String> fields) async {
    final user = users[uid]!;
    users[uid] = user.copyWith(
      firstName: fields["firstName"],
      lastName: fields["lastName"],
      userName: fields["userName"],
      phoneNumber: fields["phoneNumber"],
    );
  }

  @override
  Future<void> deleteUser(String uid) async {
    calls.add("deleteUser");
    users.remove(uid);
  }
}

class FakeNetworkInfo implements NetworkInfo {
  bool connected;
  FakeNetworkInfo({this.connected = true});

  @override
  Future<bool> isConnected() async => connected;
}

/// Everything the app needs, in memory. By default the demo user is
/// signed in and the onboarding was already seen, like a returning user.
AppDependencies testDependencies({
  bool signedIn = true,
  FakeAuthRepository? auth,
  FakeUserRepository? users,
  FakeNetworkInfo? network,
}) {
  return AppDependencies(
    authRepository: auth ?? FakeAuthRepository(signedIn: signedIn),
    userRepository: users ?? FakeUserRepository(),
    shopRepository: FakeShopRepository(),
    networkInfo: network ?? FakeNetworkInfo(),
    localStorage: AppLocalStorage(),
  );
}
