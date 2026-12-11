import 'package:material_ui/material_ui.dart';
import '../models/crop_models.dart';

class SeverityBadge extends StatelessWidget {
  final DiseaseSeverity severity;
  final bool isUrdu;
  final bool large;

  const SeverityBadge({
    super.key,
    required this.severity,
    required this.isUrdu,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 14 : 10,
        vertical: large ? 8 : 5,
      ),
      decoration: BoxDecoration(
        color: severity.softBackground,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: severity.color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            severity.icon,
            size: large ? 18 : 14,
            color: severity.color,
          ),
          const SizedBox(width: 6),
          Text(
            severity.label(isUrdu: isUrdu),
            style: TextStyle(
              color: severity.textOnSoft,
              fontWeight: FontWeight.w800,
              fontSize: large ? 13 : 11,
            ),
          ),
        ],
      ),
    );
  }
}
