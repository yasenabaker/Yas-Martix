part of 'auth_cubit.dart';

class AuthState {
  final UserModel? user;
  final bool isLoggedIn;
  final bool isLoading;
  final String errorMessage;

  const AuthState({
    this.user,
    this.isLoggedIn = false,
    this.isLoading = false,
    this.errorMessage = "",
  });

  AuthState copyWith({
    UserModel? user,
    bool? isLoggedIn,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
