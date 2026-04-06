import 'package:flutter/material.dart';

enum EligibilityStatus { eligible, ineligible, notApplicable }

class EligibilityBadge extends StatelessWidget {
  final EligibilityStatus status;

  const EligibilityBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;

    switch (status) {
      case EligibilityStatus.eligible:
        color = Colors.green;
        text = 'Eligible';
        break;
      case EligibilityStatus.ineligible:
        color = Colors.red;
        text = 'Ineligible';
        break;
      case EligibilityStatus.notApplicable:
        color = Colors.grey;
        text = 'N/A';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(text,
          style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }
}
