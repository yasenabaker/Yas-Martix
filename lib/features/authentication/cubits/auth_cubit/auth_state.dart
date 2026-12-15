part of 'auth_cubit.dart';

/// What the last action ended with. Screens listen to it to navigate
/// or show a message; the cubit itself never touches the UI.
enum AuthStatus {
  initial,
  loading,
  signedUp,
  needsVerification,
  verificationEmailSent,
  verified,
  signedIn,
  resetEmailSent,
  profileUpdated,
  signedOut,
  accountDeleted,
  failure,
}

class AuthState {
  final UserModel? user;
  final bool isLoggedIn;
  final AuthStatus status;

  /// The error (or info) text for [AuthStatus.failure], ready to show.
  final String message;

  const AuthState({
    this.user,
    this.isLoggedIn = false,
    this.status = AuthStatus.initial,
    this.message = "",
  });

  bool get isLoading => status == AuthStatus.loading;

  AuthState copyWith({
    UserModel? user,
    bool? isLoggedIn,
    AuthStatus? status,
    String? message,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      status: status ?? this.status,
      message: message ?? "",
    );
  }
}
