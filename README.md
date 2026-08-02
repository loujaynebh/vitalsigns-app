# Vital Signs Monitor — App Mobile (PFE SI002)

Application Flutter du dashboard de monitoring — développée en parallèle de l'arrivée du matériel STM32, avec des données simulées (`MockDataService`).

## Démarrage

```bash
flutter pub get
flutter run
```

Nécessite Flutter SDK >= 3.3. Testé pour Android/iOS/Web (le mode Web est pratique pour itérer vite sans émulateur).

## Structure du projet

```
lib/
  models/
    vital_signs.dart        # EcgSample, VitalSnapshot, RhythmStatus
  services/
    mock_data_service.dart      # Simule le flux ECG + HR/RMSSD (actif par défaut)
    thingspeak_service.dart     # Squelette prêt pour le vrai channel ThingSpeak
    vitals_provider.dart        # État partagé (Provider) entre les 2 pages + stats dérivées
  screens/
    root_screen.dart        # Navigation en bas (Dashboard <-> Historique)
    dashboard_screen.dart   # Page 1 : temps réel (ECG live + cartes vitals + alertes)
    history_screen.dart     # Page 2 : tendance HR, stats de session, liste d'événements
  widgets/
    ecg_chart.dart          # Tracé ECG temps réel (fl_chart)
    vital_card.dart         # Carte réutilisable pour une métrique
    stat_tile.dart          # Carte compacte pour une statistique
  theme/
    app_theme.dart          # Couleurs, statuts, thème sombre
  main.dart
```

### Architecture des données (2 pages)

`VitalsDataProvider` (via le package `provider`) est la source unique de vérité : il possède l'instance de `MockDataService`, accumule l'historique en mémoire, et calcule les statistiques dérivées (moyenne, min/max, % temps normal, compteurs d'épisodes). Le Dashboard et l'Historique s'abonnent tous les deux au même provider avec `Consumer<VitalsDataProvider>` — pas de duplication de flux, les deux pages sont toujours cohérentes entre elles.

Note : l'historique est actuellement gardé **en mémoire pour la session en cours** (jusqu'à 300 points, ~10 min à raison d'un snapshot toutes les 2s). Pour un vrai historique sur 24h, il faudra interroger `feeds.json` de ThingSpeak avec une plage de dates via `ThingSpeakService` — la page Historique est déjà structurée pour accueillir cette source à la place du mock.

## Basculer du mock vers les vraies données

Dans `dashboard_screen.dart`, remplacer :

```dart
final _dataService = MockDataService();
```

par :

```dart
final _dataService = ThingSpeakService(
  channelId: 'TON_CHANNEL_ID',
  readApiKey: 'TA_READ_API_KEY',
);
```

Le service ThingSpeak lit déjà `field1` (HR), `field2` (RMSSD), `field3` (code de statut du rythme) — à ajuster selon la structure exacte du channel une fois créé côté BI/cloud. `EcgChart` peut rester alimenté par le flux ECG local (buffer STM32 -> BLE/WiFi direct) si l'ECG brut n'est pas poussé sur ThingSpeak (fréquence d'échantillonnage trop élevée pour l'API REST classique — à discuter avec le binôme BI, MQTT serait plus adapté pour ce flux).

## Prochaines étapes suggérées

1. Créer le channel ThingSpeak (côté BI) et valider le mapping des champs
2. Remplacer le mock par `ThingSpeakService` et vérifier le polling
3. Ajouter un écran "Historique" (courbes HR/RMSSD sur 24h, via les endpoints `feeds.json` avec plage de dates)
4. Ajouter les notifications locales (`flutter_local_notifications`) pour les alertes bradycardie/tachycardie/arythmie
5. Si le temps le permet : écran de configuration (adresse IP ESP8266 en local, ou clés API cloud)

## Dépendances clés (voir `pubspec.yaml`)

- `fl_chart` — visualisation ECG + tendances
- `http` — appels REST ThingSpeak
- `provider` — gestion d'état (à étendre si l'app grandit au-delà d'un écran)
- `flutter_local_notifications` — alertes locales
