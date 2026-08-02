import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/vital_signs.dart';
import '../theme/app_theme.dart';

class EcgChart extends StatelessWidget {
  final List<EcgSample> samples;
  static const int maxPoints = 150; // fenêtre glissante affichée

  const EcgChart({super.key, required this.samples});

  @override
  Widget build(BuildContext context) {
    final visible = samples.length > maxPoints
        ? samples.sublist(samples.length - maxPoints)
        : samples;

    final spots = <FlSpot>[
      for (int i = 0; i < visible.length; i++)
        FlSpot(i.toDouble(), visible[i].amplitude),
    ];

    return Container(
      height: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: spots.isEmpty
          ? const Center(child: Text('En attente du signal ECG...'))
          : LineChart(
              LineChartData(
                minY: -0.5,
                maxY: 1.5,
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineTouchData: const LineTouchData(enabled: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: false,
                    color: AppTheme.ecgLine,
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
    );
  }
}
