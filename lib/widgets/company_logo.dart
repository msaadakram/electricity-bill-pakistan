import 'package:flutter/material.dart';

import '../models/company.dart';
import '../ui/app_theme.dart';

class CompanyLogo extends StatelessWidget {
  const CompanyLogo({required this.company, this.size = 92, super.key});

  final Company company;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (company.logoAsset.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.account_balance_rounded,
          size: size * 0.46,
          color: AppColors.forest,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(7),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: Image.asset(
          company.logoAsset,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.bolt_rounded,
            size: size * 0.44,
            color: AppColors.forest,
          ),
        ),
      ),
    );
  }
}
