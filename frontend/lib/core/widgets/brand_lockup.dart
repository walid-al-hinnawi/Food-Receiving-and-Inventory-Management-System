import 'package:flutter/material.dart';

import '../../l10n/app_localizations_context.dart';

class BrandLockup extends StatelessWidget {
  const BrandLockup({this.logoHeight = 48, super.key});

  static const logoAsset = 'assets/branding/sol_smoker_logo.png';

  final double logoHeight;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Image.asset(
            logoAsset,
            height: logoHeight,
            width: logoHeight * 2.59,
            fit: BoxFit.contain,
            semanticLabel: context.l10n.logoDescription,
          ),
        ),
      ),
    );
  }
}
