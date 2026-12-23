import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../domain/user_profile.dart';

/// Foto del usuario, o sus iniciales sobre lima.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar(this.profile, {super.key, required this.size});

  final UserProfile profile;
  final double size;

  @override
  Widget build(BuildContext context) {
    final photo = profile.photo;

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          color: AppColors.lime,
          shape: BoxShape.circle,
        ),
        child: photo == null
            ? Text(
                profile.initials,
                textScaler: TextScaler.noScaling,
                style: AppText.title(size / 3),
              )
            : Image.memory(
                photo,
                width: size,
                height: size,
                fit: BoxFit.cover,
                cacheWidth: (size * 3).round(),
              ),
      ),
    );
  }
}
