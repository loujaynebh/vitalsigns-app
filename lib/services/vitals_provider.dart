import 'package:flutter/foundation.dart';
import '../models/vital_signs.dart';
import 'mock_data_service.dart';

/// Source de vérité unique pour les données vitales, partagée entre
/// DashboardScreen (temps réel) et HistoryScreen (tendances + stats).
///
/// TODO: quand le matériel + cloud seront prêts, remplacer en interne
/// MockDataService par ThingSpeakService (même principe d'écoute de stream).
class VitalsDataProvider extends ChangeNotifier {
  final MockDataService _service = MockDataService();

  final List<EcgSample> ecgBuffer = [];
  final List<VitalSnapshot> history = [];

  static const int _maxEcgPoints = 300;
  static const int _maxHistoryPoints = 300; // ~10 min de session à 2s/snapshot

  VitalSnapshot? latestVital;

  void start() {
    _service.start();

    _service.ecgStream.listen((sample) {
      ecgBuffer.add(sample);
      if (ecgBuffer.length > _maxEcgPoints) ecgBuffer.removeAt(0);
      notifyListeners();
    });

    _service.vitalStream.listen((snapshot) {
      latestVital = snapshot;
      history.add(snapshot);
      if (history.length > _maxHistoryPoints) history.removeAt(0);
      notifyListeners();
    });
  }

  // --- Statistiques dérivées pour la page Historique ---

  double get avgHeartRate => history.isEmpty
      ? 0
      : history.map((v) => v.heartRate).reduce((a, b) => a + b) /
          history.length;

  double get minHeartRate => history.isEmpty
      ? 0
      : history.map((v) => v.heartRate).reduce((a, b) => a < b ? a : b);

  double get maxHeartRate => history.isEmpty
      ? 0
      : history.map((v) => v.heartRate).reduce((a, b) => a > b ? a : b);

  double get avgRmssd => history.isEmpty
      ? 0
      : history.map((v) => v.rmssd).reduce((a, b) => a + b) / history.length;

  int countByStatus(RhythmStatus status) =>
      history.where((v) => v.status == status).length;

  double get percentNormal => history.isEmpty
      ? 0
      : countByStatus(RhythmStatus.normal) / history.length * 100;

  List<VitalSnapshot> get recentEvents => history
      .where((v) => v.status != RhythmStatus.normal)
      .toList()
      .reversed
      .toList();

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
