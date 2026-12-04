import 'package:flutter/material.dart';
import '../core/design_system.dart';
import '../core/theme.dart';

class MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtext;
  final IconData icon;
  final Color accentColor;

  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    this.subtext,
    required this.icon,
    this.accentColor = MakasnaTheme.cyan,
  });

  @override
  Widget build(BuildContext context) {
    return MakasnaCard(
      color: MakasnaTheme.panelElevated,
      padding: const EdgeInsets.symmetric(
        horizontal: MakasnaSpacing.md,
        vertical: MakasnaSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: MakasnaText.overline,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 16, color: accentColor),
            ],
          ),
          const SizedBox(height: MakasnaSpacing.sm),
          Text(
            value,
            style: MakasnaText.mono.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: MakasnaTheme.textPrimary,
            ),
          ),
          if (subtext != null) ...[
            const SizedBox(height: 2),
            Text(
              subtext!,
              style: MakasnaText.monoSmall.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
