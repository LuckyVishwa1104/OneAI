import 'package:flutter/material.dart';
import 'package:one_ai/screen/user_profile/user_profile_view_model.dart';
import 'package:stacked/stacked.dart';
import 'package:one_ai/utility/constants/constant.dart';
import 'package:one_ai/utility/components/component.dart';

class UserProfileView extends StatelessWidget {
  const UserProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder.reactive(
      viewModelBuilder: () => UserProfileViewModel(),
      builder: (context, model, child) {
        return Scaffold(
          appBar: AppBarComponent(isAction: false, title: "Settings"),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: AppSpacing.basePadding,
              child: Column(
                children: [
                  ProfileCard(
                    userName: "Lucky Vishwakarma",
                    email: "lucky@gmail.com",
                    planName: "OneAI Pro",
                    usedQueries: 68,
                    totalQueries: 100,
                  ),
                  AppSpacing.h16,
                  ProfileSection(
                    title: "Account",
                    options: model.accountOption,
                  ),

                  AppSpacing.h16,
                  ProfileSection(
                    title: "Preferences",
                    options: model.preferenceOptions,
                  ),

                  AppSpacing.h16,
                  ProfileSection(
                    title: "Chat Settings",
                    options: model.chatSettingOptions,
                  ),

                  AppSpacing.h16,
                  ProfileSection(title: "About", options: model.aboutOptions),

                  AppSpacing.h16,
                  AppButton(
                    onTap: model.isBusy ? null : model.onLogoutTap,
                    backgroundColor: Theme.of(context).colorScheme.error,
                    title: 'Logout',
                    expanded: true,
                    isPrimary: true,
                    isLoading: model.isBusy,
                    icon: Icons.logout_outlined,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
