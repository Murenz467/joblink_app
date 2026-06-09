import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Profile photo when available, otherwise initials.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.radius = 28,
    this.fontSize,
  });

  final String name;
  final String? photoUrl;
  final double radius;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final size = radius * 2;

    if (photoUrl != null && photoUrl!.trim().isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.primaryLight,
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: photoUrl!,
            width: size,
            height: size,
            fit: BoxFit.cover,
            placeholder: (_, __) => _Initials(
              initial: initial,
              fontSize: fontSize ?? radius * 0.85,
            ),
            errorWidget: (_, __, ___) => _Initials(
              initial: initial,
              fontSize: fontSize ?? radius * 0.85,
            ),
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primaryLight,
      child: _Initials(
        initial: initial,
        fontSize: fontSize ?? radius * 0.85,
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.initial, required this.fontSize});

  final String initial;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      initial,
      style: TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.w800,
        fontSize: fontSize,
      ),
    );
  }
}
