import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/data/repositories/authentication/auth_repository.dart';
import 'package:yas_martix/core/data/repositories/user/user_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';

enum AdminAuthStatus { checking, signedOut, loading, admin }

class AdminAuthState {
  final AdminAuthStatus status;
  final UserModel? admin;
  final String errorMessage;
  final String infoMessage;

  const AdminAuthState({
    this.status = AdminAuthStatus.checking,
    this.admin,
    this.errorMessage = "",
    this.infoMessage = "",
  });

  bool get isAdmin => status == AdminAuthStatus.admin;
}

/// Admin sign-in (course videos 67-68). Only an account whose profile has
/// `role: "admin"` gets in; anyone else is signed out again. The role is
/// set in the Firebase console, never by the app, and the security rules
/// check it again on every request.
class AdminAuthCubit extends Cubit<AdminAuthState> {
  final AuthRepository _auth;
  final UserRepository _users;
  final AdminRepository _admin;
  final AppLocalStorage _storage;

  AdminAuthCubit({
    required AuthRepository authRepository,
    required UserRepository userRepository,
    required AdminRepository adminRepository,
    required AppLocalStorage localStorage,
  }) : _auth = authRepository,
       _users = userRepository,
       _admin = adminRepository,
       _storage = localStorage,
       super(const AdminAuthState());

  static const String notAdmin = "This account does not have admin access.";

  /// After the Profile page saves: the header shows the new name.
  void adminUpdated(UserModel admin) {
    if (state.isAdmin) emit(AdminAuthState(status: state.status, admin: admin));
  }

  /// Restores a saved admin session at start-up.
  Future<void> restoreSession() async {
    try {
      final account = await _auth.waitForSession();
      if (account != null && await _admin.isAdmin(account.uid)) {
        emit(
          AdminAuthState(
            status: AdminAuthStatus.admin,
            admin: await _users.fetchUser(account.uid),
          ),
        );
        return;
      }
      if (account != null) await _auth.signOut();
    } catch (_) {
      // Fall through to the login screen.
    }
    emit(const AdminAuthState(status: AdminAuthStatus.signedOut));
  }

  Future<String?> rememberedEmail() => _storage.rememberedEmail();

  Future<void> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    emit(const AdminAuthState(status: AdminAuthStatus.loading));
    try {
      final account = await _auth.signIn(email: email, password: password);
      if (!await _admin.isAdmin(account.uid)) {
        await _auth.signOut();
        throw const AppException(notAdmin, code: "not-admin");
      }
      await _storage.setRememberedEmail(rememberMe ? account.email : null);
      emit(
        AdminAuthState(
          status: AdminAuthStatus.admin,
          admin: await _users.fetchUser(account.uid),
        ),
      );
    } catch (error) {
      emit(
        AdminAuthState(
          status: AdminAuthStatus.signedOut,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email);
      emit(
        AdminAuthState(
          status: state.status,
          admin: state.admin,
          infoMessage: "We sent a password reset link to ${email.trim()}.",
        ),
      );
    } catch (error) {
      emit(
        AdminAuthState(
          status: state.status,
          admin: state.admin,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } finally {
      emit(const AdminAuthState(status: AdminAuthStatus.signedOut));
    }
  }
}
