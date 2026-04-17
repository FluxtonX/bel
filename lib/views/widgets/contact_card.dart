import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import 'package:intl/intl.dart';

class ContactCard extends StatelessWidget {
  final String name;
  final int zoneId;
  final Timestamp? lastUpdated;
  final bool hasPermission;

  const ContactCard({
    super.key,
    required this.name,
    required this.zoneId,
    this.lastUpdated,
    required this.hasPermission,
  });

  @override
  Widget build(BuildContext context) {
    Color zoneColor;
    switch (zoneId) {
      case 1: zoneColor = AppColors.accentTeal; break;
      case 2: zoneColor = AppColors.accentTeal.withValues(alpha: 0.7); break;
      case 3: zoneColor = Colors.orangeAccent; break;
      case 4: zoneColor = Colors.redAccent; break;
      default: zoneColor = Colors.red;
    }

    String timeAgo = '';
    if (lastUpdated != null) {
      final diff = DateTime.now().difference(lastUpdated!.toDate());
      if (diff.inMinutes < 60) {
        timeAgo = '${diff.inMinutes}m ago';
      } else if (diff.inHours < 24) {
        timeAgo = '${diff.inHours}h ago';
      } else {
        timeAgo = DateFormat('MMM d').format(lastUpdated!.toDate());
      }
    }

    return Container(
      width: 140, // Slightly wider for better text fit
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: hasPermission 
            ? zoneColor.withValues(alpha: 0.15) // Brighter background
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: hasPermission 
              ? zoneColor.withValues(alpha: 0.8) // Full Visibility Border
              : Colors.white.withValues(alpha: 0.2),
          width: 2.0, // Thicker Border
        ),
        boxShadow: hasPermission ? [
          BoxShadow(
            color: zoneColor.withValues(alpha: 0.1),
            blurRadius: 10,
            spreadRadius: 1,
          )
        ] : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Zone Chip / Lock Icon
              if (hasPermission)
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: zoneColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: zoneColor.withValues(alpha: 0.4),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                )
              else
                Icon(
                  Icons.lock_outline,
                  color: Colors.white.withValues(alpha: 0.3),
                  size: 14,
                ),
              
              // Last Updated (Tiny)
              if (hasPermission)
                Text(
                  timeAgo,
                  style: AppFonts.bodySmall.copyWith(
                    fontSize: 10, // Increased slightly
                    color: Colors.white.withValues(alpha: 0.5), // Increased from 0.3
                  ),
                ),
            ],
          ),
          const Spacer(),
          Text(
            name,
            style: AppFonts.headingSemiBold.copyWith(
              fontSize: 18,
              color: hasPermission ? Colors.white : Colors.white.withValues(alpha: 0.5),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            hasPermission ? 'ZONE $zoneId' : 'LOCKED',
            style: AppFonts.bodySmall.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              color: hasPermission ? zoneColor.withValues(alpha: 1.0) : Colors.white.withValues(alpha: 0.3),
            ),
          ),
        ],
      ),
    );
  }
}
