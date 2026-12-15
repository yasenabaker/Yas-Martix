import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';

/// Shows the result of auth actions on the screen it wraps: a red
/// snackbar for errors and a green one for "email sent" messages.
/// [onStatus] handles the navigation each screen needs.
class AuthFeedbackListener extends StatelessWidget {
  final Widget child;
  final void Function(BuildContext context, AuthState state)? onStatus;

  const AuthFeedbackListener({super.key, required this.child, this.onStatus});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          current.status != AuthStatus.loading &&
          (previous.status != current.status ||
              current.status == AuthStatus.failure),
      listener: (context, state) {
        switch (state.status) {
          case AuthStatus.failure:
            YLoaders.error(context, "Oh snap!", message: state.message);
          case AuthStatus.verificationEmailSent:
            YLoaders.success(
              context,
              "Email sent",
              message: "Check your inbox and verify your email.",
            );
          default:
            break;
        }
        onStatus?.call(context, state);
      },
      child: child,
    );
  }
}
