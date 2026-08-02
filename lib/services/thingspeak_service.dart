import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/vital_signs.dart';

/// Service de récupération des données depuis ThingSpeak.
/// A activer une fois le channel créé et le pipeline STM32->ESP8266->Cloud validé.
///
/// Utilisation prévue (remplacer MockDataService dans dashboard_screen.dart) :
///   final service = ThingSpeakService(channelId: 'XXXX', readApiKey: 'YYYY');
///   service.startPolling();
class ThingSpeakService {
  final String channelId;
  final String readApiKey;
  final Duration pollInterval;

  final _vitalController = StreamController<VitalSnapshot>.broadcast();
  Timer? _pollTimer;

  ThingSpeakService({
    required this.channelId,
    required this.readApiKey,
    this.pollInterval = const Duration(seconds: 5),
  });

  Stream<VitalSnapshot> get vitalStream => _vitalController.stream;

  Uri get _feedUrl => Uri.parse(
    'https://api.thingspeak.com/channels/$channelId/feeds.json'
    '?api_key=$readApiKey&results=1',
  );

  void startPolling() {
    _fetchLatest();
    _pollTimer = Timer.periodic(pollInterval, (_) => _fetchLatest());
  }

  Future<void> _fetchLatest() async {
    try {
      final response = await http.get(_feedUrl);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final feeds = data['feeds'] as List<dynamic>;
        if (feeds.isNotEmpty) {
          final snapshot = VitalSnapshot.fromThingSpeakFields(feeds.last);
          _vitalController.add(snapshot);
        }
      }
    } catch (e) {
      // TODO: gérer la reconnexion / logs d'erreur réseau
    }
  }

  void dispose() {
    _pollTimer?.cancel();
    _vitalController.close();
  }
}
