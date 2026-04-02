import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StatPill {
  final String label;
  final Color color;
  final IconData? icon;

  StatPill({required this.label, required this.color, this.icon});
}

class StatPillRow extends StatelessWidget {
  final List<StatPill> pills;

  const StatPillRow({super.key, required this.pills});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: pills
            .map(
              (pill) => Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: pill.color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (pill.icon != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Icon(pill.icon, color: Colors.white, size: 14),
                      ),
                    Text(
                      pill.label,
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
