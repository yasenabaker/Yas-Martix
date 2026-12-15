import 'package:flutter/material.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/onboarding_screens/cubits/onboarding_cubit/onboarding_cubit.dart';
import 'package:yas_martix/features/onboarding_screens/widgets/circular_elevated_button.dart';
import 'package:yas_martix/features/onboarding_screens/widgets/custom_page_indicator.dart';
import 'package:yas_martix/features/onboarding_screens/widgets/onboarding_screen.dart';
import 'package:yas_martix/features/onboarding_screens/widgets/skip_button.dart';

class OnboardingScreens extends StatelessWidget {
  const OnboardingScreens({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OnboardingCubit(),
      child: Scaffold(
        body: Builder(
          builder: (context) {
            final cubit = BlocProvider.of<OnboardingCubit>(context);

            return Stack(
              children: [
                /// Horizantal scrollable pages
                BlocConsumer<OnboardingCubit, OnboardingState>(
                  listenWhen: (previous, current) =>
                      current is OnboardingLoaded,
                  listener: (context, state) {
                    if (state is OnboardingLoaded) {
                      // Shown once: the next launch starts at login.
                      context.read<AppLocalStorage>().setOnboardingSeen();
                      Navigator.of(
                        context,
                        rootNavigator: true,
                      ).pushNamedAndRemoveUntil(
                        AppRoutes.loginScreen,
                        (_) => false,
                      );
                    }
                  },
                  buildWhen: (previous, current) => current != previous,
                  builder: (context, state) {
                    return PageView(
                      controller: cubit.pageController,
                      onPageChanged: cubit.updatePageIndicator,

                      children: const [
                        OnboardingScreen(
                          imageUrl: YImageStrings.onboardingImage1,
                          title: YTexts.onboardingTitle1,
                          subTitle: YTexts.onboardingSubTitle1,
                        ),
                        OnboardingScreen(
                          imageUrl: YImageStrings.onboardingImage2,
                          title: YTexts.onboardingTitle2,
                          subTitle: YTexts.onboardingSubTitle2,
                        ),
                        OnboardingScreen(
                          imageUrl: YImageStrings.onboardingImage3,
                          title: YTexts.onboardingTitle3,
                          subTitle: YTexts.onboardingSubTitle3,
                        ),
                      ],
                    );
                  },
                ),

                /// Skip button
                SkipButton(cubit: cubit),

                /// Dot navigation smoothPageIndicator
                CustomPageIndicator(cubit: cubit),

                /// Circular button
                CircularElevatedButton(cubit: cubit),
              ],
            );
          },
        ),
      ),
    );
  }
}
