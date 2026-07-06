import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class IconLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? urduLabel;
  final Color? color;
  final VoidCallback? onTap;
  final bool isVertical;

  const IconLabel({
    super.key,
    required this.icon,
    required this.label,
    this.urduLabel,
    this.color,
    this.onTap,
    this.isVertical = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = color ?? theme.colorScheme.primary;

    Widget content = isVertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: 28),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              if (urduLabel != null)
                Text(
                  urduLabel!,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.notoSans(
                    fontSize: 11,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.notoSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (urduLabel != null)
                    Text(
                      urduLabel!,
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.notoSans(
                        fontSize: 12,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                ],
              ),
            ],
          );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: content,
        ),
      );
    }
    return content;
  }
}
