import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/data/repositories/authentication/auth_repository.dart';
import 'package:yas_martix/core/data/repositories/user/user_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';

class ProfileState {
  final UserModel user;
  final bool isSaving;
  final bool isSendingReset;
  final String errorMessage;
  final String doneMessage;

  const ProfileState({
    required this.user,
    this.isSaving = false,
    this.isSendingReset = false,
    this.errorMessage = "",
    this.doneMessage = "",
  });
}

/// The signed-in admin's own profile (course video 112): name, username,
/// phone, and a password-reset email (the course has no password change).
/// The email and the admin role can't be changed here (security rules).
class ProfileCubit extends Cubit<ProfileState> {
  final UserRepository _users;
  final AuthRepository _auth;

  ProfileCubit({
    required UserModel user,
    required UserRepository userRepository,
    required AuthRepository authRepository,
  }) : _users = userRepository,
       _auth = authRepository,
       super(ProfileState(user: user));

  Future<void> save({
    required String firstName,
    required String lastName,
    required String userName,
    required String phoneNumber,
  }) async {
    final problem =
        YValidator.validateEmptyText("First name", firstName) ??
        YValidator.validateEmptyText("Last name", lastName) ??
        YValidator.validateEmptyText("Username", userName) ??
        (phoneNumber.trim().isEmpty
            ? null
            : YValidator.validatePhoneNumber(phoneNumber));
    if (problem != null) {
      emit(ProfileState(user: state.user, errorMessage: problem));
      return;
    }
    emit(ProfileState(user: state.user, isSaving: true));
    final fields = {
      "firstName": firstName.trim(),
      "lastName": lastName.trim(),
      "userName": userName.trim(),
      "phoneNumber": phoneNumber.trim(),
    };
    try {
      await _users.updateFields(state.user.id, fields);
      emit(
        ProfileState(
          user: state.user.copyWith(
            firstName: fields["firstName"],
            lastName: fields["lastName"],
            userName: fields["userName"],
            phoneNumber: fields["phoneNumber"],
          ),
          doneMessage: "Profile updated",
        ),
      );
    } catch (error) {
      emit(
        ProfileState(
          user: state.user,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }

  Future<void> sendPasswordReset() async {
    emit(ProfileState(user: state.user, isSendingReset: true));
    try {
      await _auth.sendPasswordResetEmail(state.user.email);
      emit(
        ProfileState(
          user: state.user,
          doneMessage: "Password reset email sent to ${state.user.email}",
        ),
      );
    } catch (error) {
      emit(
        ProfileState(
          user: state.user,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }
}
