import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/data/models/user_model.dart';

part 'auth_state.dart';

/// Local (offline) authentication for the demo build.
///
/// The screens only talk to this cubit, so swapping the body of these
/// methods for Firebase Auth later does not change any UI code.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthState(user: _demoUser));

  static const UserModel _demoUser = UserModel(
    firstName: "Yassin",
    lastName: "Abaker",
    userName: "yassin_abaker",
    email: "yassin@yasmartix.com",
    phoneNumber: "01012345678",
    image: YImageStrings.user,
  );

  static const Duration _fakeNetworkDelay = Duration(milliseconds: 700);

  Future<void> login({required String email, required String password}) async {
    emit(state.copyWith(isLoading: true, errorMessage: ""));
    await Future.delayed(_fakeNetworkDelay);
    final user = state.user ?? _demoUser;
    emit(AuthState(user: user.copyWith(email: email.trim()), isLoggedIn: true));
  }

  /// Saves the new account. The user is signed in after the
  /// verify-email step calls [completeSignUp].
  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String userName,
    required String email,
    required String phoneNumber,
  }) async {
    emit(state.copyWith(isLoading: true, errorMessage: ""));
    await Future.delayed(_fakeNetworkDelay);
    emit(
      AuthState(
        user: UserModel(
          firstName: firstName.trim(),
          lastName: lastName.trim(),
          userName: userName.trim(),
          email: email.trim(),
          phoneNumber: phoneNumber.trim(),
          image: YImageStrings.user,
        ),
      ),
    );
  }

  void completeSignUp() => emit(state.copyWith(isLoggedIn: true));

  void updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
  }) {
    final user = state.user;
    if (user == null) return;
    emit(
      state.copyWith(
        user: user.copyWith(
          firstName: firstName,
          lastName: lastName,
          phoneNumber: phoneNumber,
        ),
      ),
    );
  }

  void logout() => emit(AuthState(user: state.user, isLoggedIn: false));
}
