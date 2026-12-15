import 'package:material_ui/material_ui.dart';

// Minimal bar chart, so no extra charting package is needed.
class SimpleBarChart extends StatelessWidget {
  final List<String> labels;
  final List<double> values;

  const SimpleBarChart({super.key, required this.labels, required this.values});

  @override
  Widget build(BuildContext context) {
    final max = values.fold<double>(0, (m, v) => v > m ? v : m);

    return SizedBox(
      height: 170,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FittedBox(child: Text(values[i].toStringAsFixed(0))),
                  Container(
                    height: max > 0 ? 120 * values[i] / max : 0,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    color: const Color(0xFF527A62),
                  ),
                  FittedBox(child: Text(labels[i])),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
