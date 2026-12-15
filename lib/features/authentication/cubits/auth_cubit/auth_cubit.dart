import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/data/repositories/authentication/auth_repository.dart';
import 'package:yas_martix/core/data/repositories/user/user_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';
import 'package:yas_martix/core/utils/network/network_info.dart';

part 'auth_state.dart';

/// Sign up, sign in, email verification, password reset, profile and
/// account deletion.
///
/// Every action follows the course's controller flow:
/// loading -> internet check -> repository call -> success or a readable
/// error. Form validation happens in the form before the call, and the
/// screens show the result by listening to [AuthState.status].
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _auth;
  final UserRepository _users;
  final NetworkInfo _network;
  final AppLocalStorage _storage;

  AuthCubit({
    required AuthRepository authRepository,
    required UserRepository userRepository,
    required NetworkInfo networkInfo,
    required AppLocalStorage localStorage,
  }) : _auth = authRepository,
       _users = userRepository,
       _network = networkInfo,
       _storage = localStorage,
       super(const AuthState());

  /// Runs [action] with the shared loading / internet / error steps.
  Future<void> _run(Future<void> Function() action) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      if (!await _network.isConnected()) throw AppException.noInternet;
      await action();
    } catch (error) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: AppException.from(error).message,
        ),
      );
    }
  }

  /// Called once at start-up: a verified user that is already signed in
  /// goes straight to the shop with their profile loaded.
  Future<void> restoreSession() async {
    final account = _auth.currentUser;
    if (account == null || !account.emailVerified) return;
    try {
      final profile = await _loadProfile(account);
      emit(AuthState(user: profile, isLoggedIn: true));
    } catch (_) {
      // Offline at start-up: stay signed in with what Firebase knows.
      emit(
        AuthState(
          user: UserModel.empty.copyWith(id: account.uid, email: account.email),
          isLoggedIn: true,
        ),
      );
    }
  }

  Future<String?> rememberedEmail() => _storage.rememberedEmail();

  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String userName,
    required String email,
    required String phoneNumber,
    required String password,
  }) => _run(() async {
    final account = await _auth.signUp(email: email, password: password);
    final user = UserModel(
      id: account.uid,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      userName: userName.trim(),
      email: account.email,
      phoneNumber: phoneNumber.trim(),
    );
    try {
      await _users.saveUser(user);
    } catch (_) {
      // Never leave a login without a profile: undo and let them retry.
      await _auth.deleteAccount().catchError((_) {});
      rethrow;
    }
    await _auth.sendEmailVerification();
    emit(AuthState(user: user, status: AuthStatus.signedUp));
  });

  Future<void> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) => _run(() async {
    final account = await _auth.signIn(email: email, password: password);
    await _storage.setRememberedEmail(rememberMe ? account.email : null);
    final profile = await _loadProfile(account);
    if (!account.emailVerified) {
      await _auth.sendEmailVerification();
      emit(AuthState(user: profile, status: AuthStatus.needsVerification));
      return;
    }
    emit(
      AuthState(user: profile, isLoggedIn: true, status: AuthStatus.signedIn),
    );
  });

  Future<void> resendVerificationEmail() => _run(() async {
    await _auth.sendEmailVerification();
    emit(state.copyWith(status: AuthStatus.verificationEmailSent));
  });

  /// Quiet check used by the verify-email screen's timer and its
  /// Continue button. Emits [AuthStatus.verified] once the link is clicked.
  Future<bool> checkEmailVerified({bool showErrors = false}) async {
    try {
      final account = await _auth.reloadUser();
      if (account?.emailVerified ?? false) {
        emit(state.copyWith(status: AuthStatus.verified));
        return true;
      }
      if (showErrors) {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            message: "Your email is not verified yet. Open the link we sent.",
          ),
        );
      }
    } catch (error) {
      if (showErrors) {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            message: AppException.from(error).message,
          ),
        );
      }
    }
    return false;
  }

  /// After the success screen: the verified user enters the shop.
  void completeSignUp() =>
      emit(state.copyWith(isLoggedIn: true, status: AuthStatus.signedIn));

  Future<void> sendPasswordResetEmail(String email) => _run(() async {
    await _auth.sendPasswordResetEmail(email);
    emit(state.copyWith(status: AuthStatus.resetEmailSent));
  });

  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
  }) => _run(() async {
    final user = state.user;
    if (user == null) return;
    final fields = <String, String>{
      "firstName": ?firstName?.trim(),
      "lastName": ?lastName?.trim(),
      "phoneNumber": ?phoneNumber?.trim(),
    };
    await _users.updateFields(user.id, fields);
    emit(
      state.copyWith(
        user: user.copyWith(
          firstName: fields["firstName"],
          lastName: fields["lastName"],
          phoneNumber: fields["phoneNumber"],
        ),
        status: AuthStatus.profileUpdated,
      ),
    );
  });

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } finally {
      emit(const AuthState(status: AuthStatus.signedOut));
    }
  }

  /// Firebase only deletes an account after a recent sign-in, so the
  /// password is asked again first (re-authentication, as in the course).
  /// The profile is removed before the login, while the user may still
  /// delete their own document.
  Future<void> deleteAccount({required String password}) => _run(() async {
    final user = state.user;
    await _auth.reauthenticate(password: password);
    if (user != null && user.id.isNotEmpty) await _users.deleteUser(user.id);
    await _auth.deleteAccount();
    await _storage.setRememberedEmail(null);
    emit(const AuthState(status: AuthStatus.accountDeleted));
  });

  /// Loads the Firestore profile; creates it if an older account has none.
  Future<UserModel> _loadProfile(AuthUser account) async {
    final profile = await _users.fetchUser(account.uid);
    if (profile != null) return profile;
    final created = UserModel.empty.copyWith(
      id: account.uid,
      email: account.email,
      userName: account.email.split("@").first,
    );
    await _users.saveUser(created);
    return created;
  }
}
