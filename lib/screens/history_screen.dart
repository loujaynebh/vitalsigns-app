import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../models/vital_signs.dart';
import '../services/vitals_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_tile.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VitalsDataProvider>(
      builder: (context, data, _) {
        final history = data.history;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Historique & Statistiques'),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: SafeArea(
            child: history.isEmpty
                ? const Center(
                    child: Text('En attente de données...',
                        style: TextStyle(color: Colors.white54)),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Résumé de la session',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 10),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.7,
                          children: [
                            StatTile(
                              label: 'FC moyenne',
                              value:
                                  '${data.avgHeartRate.toStringAsFixed(0)} bpm',
                            ),
                            StatTile(
                              label: 'FC min / max',
                              value:
                                  '${data.minHeartRate.toStringAsFixed(0)} / ${data.maxHeartRate.toStringAsFixed(0)} bpm',
                            ),
                            StatTile(
                              label: 'RMSSD moyen',
                              value: '${data.avgRmssd.toStringAsFixed(1)} ms',
                            ),
                            StatTile(
                              label: '% temps rythme normal',
                              value:
                                  '${data.percentNormal.toStringAsFixed(0)} %',
                              color: AppTheme.normal,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text('Tendance FC',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 8),
                        _HeartRateTrendChart(history: history),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Répartition des épisodes',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 14)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            StatTile(
                              label: 'Bradycardie',
                              value:
                                  '${data.countByStatus(RhythmStatus.bradycardia)}',
                              color: AppTheme.warning,
                            ),
                            const SizedBox(width: 10),
                            StatTile(
                              label: 'Tachycardie',
                              value:
                                  '${data.countByStatus(RhythmStatus.tachycardia)}',
                              color: AppTheme.warning,
                            ),
                            const SizedBox(width: 10),
                            StatTile(
                              label: 'Arythmie',
                              value:
                                  '${data.countByStatus(RhythmStatus.arrhythmia)}',
                              color: AppTheme.danger,
                            ),
                          ].map((w) => Expanded(child: w)).toList(),
                        ),
                        const SizedBox(height: 24),
                        const Text('Événements récents',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 8),
                        _EventsList(events: data.recentEvents),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _HeartRateTrendChart extends StatelessWidget {
  final List<VitalSnapshot> history;

  const _HeartRateTrendChart({required this.history});

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[
      for (int i = 0; i < history.length; i++)
        FlSpot(i.toDouble(), history[i].heartRate)
    ];

    return Container(
      height: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: LineChart(
        LineChartData(
          minY: 40,
          maxY: 140,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 20,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: Colors.white.withOpacity(0.05), strokeWidth: 1),
          ),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppTheme.primary,
              barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.primary.withOpacity(0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventsList extends StatelessWidget {
  final List<VitalSnapshot> events;

  const _EventsList({required this.events});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'Aucun épisode détecté pour le moment.',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    return Column(
      children: events.take(20).map((e) {
        final color = AppTheme.colorForStatus(e.statusLabel);
        final t = e.timestamp;
        final timeStr =
            '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border(left: BorderSide(color: color, width: 3)),
          ),
          child: Row(
            children: [
              Icon(Icons.circle, size: 8, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(e.statusLabel,
                    style: const TextStyle(color: Colors.white, fontSize: 14)),
              ),
              Text('${e.heartRate.toStringAsFixed(0)} bpm',
                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(width: 10),
              Text(timeStr,
                  style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
        );
      }).toList(),
    );
  }
}
