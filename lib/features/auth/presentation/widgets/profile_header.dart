import 'package:flutter/material.dart';
import 'package:todo_app_2026/features/auth/domain/entities/user_entity.dart';

class ProfileHeader extends StatelessWidget {
  final UserEntity user;

  const ProfileHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final photo = user.profilURL;
    final hasPhoto = photo != null && photo.isNotEmpty;

    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundImage: hasPhoto ? NetworkImage(photo) : null,
          child: hasPhoto ? null : const Icon(Icons.person, size: 50),
        ),
        const SizedBox(height: 16),
        Text(
          user.name.isEmpty ? 'Sans nom' : user.name,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(user.email),
      ],
    );
  }
}