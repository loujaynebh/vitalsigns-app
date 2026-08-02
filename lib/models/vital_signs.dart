/// Modèles de données correspondant au pipeline STM32 -> Cloud
/// (à aligner avec les champs ThingSpeak une fois le channel créé)
library;

enum RhythmStatus { normal, bradycardia, tachycardia, arrhythmia }

class EcgSample {
  final DateTime timestamp;
  final double amplitude; // mV, filtré côté STM32

  EcgSample({required this.timestamp, required this.amplitude});
}

class VitalSnapshot {
  final DateTime timestamp;
  final double heartRate; // bpm
  final double rmssd; // ms, variabilité (HRV)
  final RhythmStatus status;
  final bool qrsDetected;

  VitalSnapshot({
    required this.timestamp,
    required this.heartRate,
    required this.rmssd,
    required this.status,
    this.qrsDetected = false,
  });

  factory VitalSnapshot.fromThingSpeakFields(Map<String, dynamic> json) {
    // Mapping indicatif -> à ajuster selon les field1, field2... du channel
    final hr = double.tryParse(json['field1']?.toString() ?? '') ?? 0;
    final rmssd = double.tryParse(json['field2']?.toString() ?? '') ?? 0;
    final statusCode = int.tryParse(json['field3']?.toString() ?? '') ?? 0;
    return VitalSnapshot(
      timestamp: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      heartRate: hr,
      rmssd: rmssd,
      status: RhythmStatus
          .values[statusCode.clamp(0, RhythmStatus.values.length - 1)],
    );
  }

  String get statusLabel {
    switch (status) {
      case RhythmStatus.normal:
        return 'Normal';
      case RhythmStatus.bradycardia:
        return 'Bradycardie';
      case RhythmStatus.tachycardia:
        return 'Tachycardie';
      case RhythmStatus.arrhythmia:
        return 'Arythmie détectée';
    }
  }
}
