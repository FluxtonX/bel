import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';

class DiagnosticPanelCard extends StatefulWidget {
  final String title;
  final String description;
  final int value;
  final IconData icon;

  const DiagnosticPanelCard({
    super.key,
    required this.title,
    required this.description,
    required this.value,
    required this.icon,
  });

  @override
  State<DiagnosticPanelCard> createState() => _DiagnosticPanelCardState();
}

class _DiagnosticPanelCardState extends State<DiagnosticPanelCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.accentTeal.withValues(
            alpha: _isExpanded ? 0.3 : 0.1,
          ),
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          onExpansionChanged: (val) => setState(() => _isExpanded = val),
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.accentTeal.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(widget.icon, color: AppColors.accentTeal, size: 20),
          ),
          title: Text(
            widget.title.toUpperCase(),
            style: AppFonts.bodySmall.copyWith(
              color: Colors.white70,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
          trailing: SizedBox(
            width: 80,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${widget.value}',
                  style: AppFonts.headingMedium.copyWith(
                    fontSize: 22,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: Colors.white24,
                  size: 20,
                ),
              ],
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(color: Colors.white.withValues(alpha: 0.06)),
                  const SizedBox(height: 12),
                  Text(
                    widget.description,
                    style: AppFonts.bodyRegular.copyWith(
                      color: Colors.white60,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

