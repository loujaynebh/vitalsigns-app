import 'dart:async';
import 'dart:math';
import '../models/vital_signs.dart';

/// Simule le flux STM32 -> ESP8266 -> Cloud en attendant le matériel.
/// Génère une onde ECG synthétique (complexe QRS approximatif) + HR/RMSSD.
///
/// A REMPLACER par ThingSpeakService une fois le pipeline matériel actif :
/// il suffit de respecter la même interface (Stream<EcgSample>, Stream<VitalSnapshot>).
class MockDataService {
  final _rand = Random();
  final _ecgController = StreamController<EcgSample>.broadcast();
  final _vitalController = StreamController<VitalSnapshot>.broadcast();

  Timer? _ecgTimer;
  Timer? _vitalTimer;
  int _sampleIndex = 0;
  double _baseHr = 72;

  Stream<EcgSample> get ecgStream => _ecgController.stream;
  Stream<VitalSnapshot> get vitalStream => _vitalController.stream;

  void start() {
    // Echantillonnage ECG ~250 Hz simulé à 40ms pour l'affichage (allégé)
    _ecgTimer = Timer.periodic(const Duration(milliseconds: 40), (_) {
      _ecgController.add(_generateEcgSample());
    });

    // Snapshot HR/RMSSD toutes les 2s, comme la fenêtre glissante du QRS detector
    _vitalTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _vitalController.add(_generateVitalSnapshot());
    });
  }

  EcgSample _generateEcgSample() {
    _sampleIndex++;
    // Battement synthétique toutes les ~60/hr secondes -> position dans le cycle
    final cyclePosition = (_sampleIndex % 50) / 50.0;
    double amplitude;

    if (cyclePosition > 0.45 && cyclePosition < 0.55) {
      // Pic R du complexe QRS
      amplitude = 1.2 * exp(-pow((cyclePosition - 0.5) * 60, 2));
    } else if (cyclePosition > 0.6 && cyclePosition < 0.75) {
      // Onde T
      amplitude = 0.25 * sin((cyclePosition - 0.6) / 0.15 * pi);
    } else {
      amplitude = 0.0;
    }

    // Bruit de fond (simule le bruit EMG/mouvement du record 108 MIT-BIH)
    amplitude += (_rand.nextDouble() - 0.5) * 0.05;

    return EcgSample(timestamp: DateTime.now(), amplitude: amplitude);
  }

  VitalSnapshot _generateVitalSnapshot() {
    // Dérive lente + bruit pour simuler variabilité physiologique
    _baseHr += (_rand.nextDouble() - 0.5) * 3;
    _baseHr = _baseHr.clamp(45, 130);

    RhythmStatus status;
    if (_baseHr < 60) {
      status = RhythmStatus.bradycardia;
    } else if (_baseHr > 100) {
      status = RhythmStatus.tachycardia;
    } else if (_rand.nextDouble() < 0.05) {
      // Simule occasionnellement une détection d'arythmie pour tester l'UI d'alerte
      status = RhythmStatus.arrhythmia;
    } else {
      status = RhythmStatus.normal;
    }

    final rmssd = 20 + _rand.nextDouble() * 30;

    return VitalSnapshot(
      timestamp: DateTime.now(),
      heartRate: _baseHr,
      rmssd: rmssd,
      status: status,
      qrsDetected: true,
    );
  }

  void dispose() {
    _ecgTimer?.cancel();
    _vitalTimer?.cancel();
    _ecgController.close();
    _vitalController.close();
  }
}
