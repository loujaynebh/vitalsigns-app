import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/vital_signs.dart';
import '../services/vitals_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ecg_chart.dart';
import '../widgets/vital_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VitalsDataProvider>(
      builder: (context, data, _) {
        final vital = data.latestVital;
        final statusColor = vital != null
            ? AppTheme.colorForStatus(vital.statusLabel)
            : AppTheme.normal;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Vital Signs Monitor'),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (vital != null && vital.status != RhythmStatus.normal)
                    _AlertBanner(label: vital.statusLabel, color: statusColor),
                  if (vital != null && vital.status != RhythmStatus.normal)
                    const SizedBox(height: 16),
                  const Text('Signal ECG (temps réel)',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 8),
                  EcgChart(samples: data.ecgBuffer),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      VitalCard(
                        label: 'Fréquence cardiaque',
                        value: vital != null
                            ? vital.heartRate.toStringAsFixed(0)
                            : '--',
                        unit: 'bpm',
                        icon: Icons.favorite,
                        accentColor: statusColor,
                      ),
                      const SizedBox(width: 12),
                      VitalCard(
                        label: 'RMSSD (HRV)',
                        value: vital != null
                            ? vital.rmssd.toStringAsFixed(1)
                            : '--',
                        unit: 'ms',
                        icon: Icons.show_chart,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      VitalCard(
                        label: 'Statut rythme',
                        value: vital?.statusLabel ?? '--',
                        unit: '',
                        icon: Icons.monitor_heart,
                        accentColor: statusColor,
                      ),
                      const SizedBox(width: 12),
                      VitalCard(
                        label: 'Dernière MAJ',
                        value: vital != null
                            ? '${vital.timestamp.hour.toString().padLeft(2, '0')}:${vital.timestamp.minute.toString().padLeft(2, '0')}:${vital.timestamp.second.toString().padLeft(2, '0')}'
                            : '--',
                        unit: '',
                        icon: Icons.access_time,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AlertBanner extends StatelessWidget {
  final String label;
  final Color color;

  const _AlertBanner({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Alerte : $label',
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
