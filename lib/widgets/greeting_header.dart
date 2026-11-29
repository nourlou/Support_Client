import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/auth_provider.dart';

/// Avatar (initiales) + "Bonjour, Prénom" + sous-titre.
class GreetingHeader extends StatelessWidget {
  final String subtitle;
  const GreetingHeader({super.key, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().user?.name.trim() ?? '';
    final parts =
        name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();

    final initials = parts.isEmpty
        ? '?'
        : parts.length == 1
            ? parts.first[0].toUpperCase()
            : (parts[0][0] + parts[1][0]).toUpperCase();

    final first = parts.isEmpty
        ? ''
        : parts.first[0].toUpperCase() + parts.first.substring(1);

    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Text(
            initials,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bonjour, $first 👋',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.dark,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: AppColors.dark),
              ),
            ],
          ),
        ),
      ],
    );
  }
}