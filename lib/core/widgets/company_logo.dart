import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A company logo in a rounded, bordered tile. Logos are shown whole (never cropped) and fall
/// back to the company's initial when there is no usable image.
class CompanyLogo extends StatelessWidget {
  final String? url;
  final String? name;
  final double size;

  const CompanyLogo({super.key, this.url, this.name, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.25);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: (url == null || url!.isEmpty)
            ? _fallback()
            : Padding(
                padding: EdgeInsets.all(size * 0.1),
                child: Image.network(
                  url!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => _fallback(),
                ),
              ),
      ),
    );
  }

  Widget _fallback() {
    final trimmed = name?.trim() ?? '';
    final initial = trimmed.isEmpty ? null : trimmed[0].toUpperCase();

    return Container(
      color: AppTheme.primaryColor.withValues(alpha: 0.08),
      alignment: Alignment.center,
      child: initial == null
          ? Icon(Icons.business, size: size * 0.5, color: AppTheme.primaryColor)
          : Text(
              initial,
              style: TextStyle(
                fontSize: size * 0.42,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryDarkColor,
              ),
            ),
    );
  }
}
