import 'package:material_ui/material_ui.dart';

class NutrientProgress extends StatelessWidget {
  final String label;
  final double value;
  final double target;
  final String unit;

  const NutrientProgress({
    super.key,
    required this.label,
    required this.value,
    required this.target,
    this.unit = 'g',
  });

  @override
  Widget build(BuildContext context) {
    final ratio = target > 0 ? value / target : 0.0;
    final detail = target > 0
        ? '${value.toStringAsFixed(0)} / ${target.toStringAsFixed(0)} $unit '
              '(${(ratio * 100).toStringAsFixed(0)}%)'
        : '${value.toStringAsFixed(0)} $unit';

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              Text(detail, style: const TextStyle(fontSize: 12)),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0).toDouble(),
            minHeight: 7,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: Colors.white,
            color: ratio > 1 ? Colors.orange : const Color(0xFF527A62),
          ),
        ],
      ),
    );
  }
}
