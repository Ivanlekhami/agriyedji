import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:timezone/timezone.dart' as tz_core;
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';
import '../main.dart';
import 'dart:async';
import 'dart:io';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _globalStatus = "Analyse climatique en cours...";
  bool _alertActive = false;
  List<Map<String, String>> _healthAlerts = [];
  bool _isLoadingAlerts = false;
  String? _sanitaryError;

  @override
  void initState() {
    super.initState();
    _analyzeAllWeatherRisks();
    _fetchHealthAlerts();
  }

  Future<void> _fetchHealthAlerts() async {
    final box = Hive.isBoxOpen('settings')
        ? Hive.box('settings')
        : await Hive.openBox('settings');

    final bool allowSanitary = box.get('sanitary_alerts', defaultValue: true);

    if (!allowSanitary) {
      if (mounted) {
        setState(() {
          _healthAlerts = [];
          _isLoadingAlerts = false;
        });
      }
      return;
    }

    setState(() {
      _isLoadingAlerts = true;
      _sanitaryError = null;
    });

    try {
      final locustResult = await AlertService.checkChadLocustAlert();

      if (mounted) {
        if (locustResult != null && locustResult["hasAlert"] == true) {
          setState(() {
            _healthAlerts = [
              {
                "title": locustResult["title"] ?? "Alerte Acridienne Tchad",
                "body":
                    locustResult["body"] ??
                    "Risque d'invasion acridienne signalé par le service de surveillance de la FAO.",
                "type": "Criquets",
              },
            ];
            _sanitaryError = null;
            _isLoadingAlerts = false;
          });
        } else {
          // Situation calme : aucune alerte active
          setState(() {
            _healthAlerts = [];
            _sanitaryError = null;
            _isLoadingAlerts = false;
          });
        }
      }
    } on SocketException {
      if (mounted) {
        setState(() {
          _sanitaryError = "Pas de connexion Internet (Vérifiez vos données)";
          _isLoadingAlerts = false;
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _sanitaryError = "Connexion trop lente (Délai dépassé)";
          _isLoadingAlerts = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          //_healthAlerts = [];
          _sanitaryError = "Erreur de chargement des données sanitaires";
          _isLoadingAlerts = false;
        });
      }
    }
  }

  Future<void> _analyzeAllWeatherRisks() async {
    final box = Hive.isBoxOpen('settings')
        ? Hive.box('settings')
        : await Hive.openBox('settings');

    final bool allowClimate = box.get('climate_alerts', defaultValue: true);

    // Si l'option est désactivée, on n'analyse pas la météo
    if (!allowClimate) {
      setState(() {
        _globalStatus = "Alertes climatiques désactivées dans les paramètres.";
        _alertActive = false;
      });
      return;
    }

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(
          () => _globalStatus = "Erreur : GPS désactivé sur le téléphone",
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _globalStatus = "Erreur : Permission GPS refusée");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => _globalStatus = "Activez le GPS dans les réglages");
        return;
      }

      Position pos = await Geolocator.getCurrentPosition();

      const String apiKey = "93d0bdf0357425b8510d3c01aba1c363";
      final url =
          "https://api.openweathermap.org/data/2.5/weather?lat=${pos.latitude}&lon=${pos.longitude}&appid=$apiKey&units=metric&lang=fr";

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        String mainCondition = data['weather'][0]['main'];
        double temp = data['main']['temp'].toDouble();
        double windSpeed = data['wind']['speed'].toDouble() * 3.6;
        int humidity = data['main']['humidity'];

        String alertTitle = "";
        String alertBody = "";

        if (windSpeed > 30) {
          alertTitle = "Alerte Vent Fort 🚩";
          alertBody = "Rafales de ${windSpeed.toInt()} km/h.";
        } else if (temp > 38) {
          alertTitle = "Alerte Forte Chaleur 🔥";
          alertBody =
              "Il fait $temp°C. Arrosage d'urgence conseillé pour éviter le flétrissement.";
        } else if (mainCondition == "Thunderstorm" || mainCondition == "Rain") {
          alertTitle = "Alerte Intempéries ⛈️";
          alertBody =
              "Orages ou pluies fortes détectés. Attention aux inondations de parcelles.";
        } else if (humidity > 85) {
          alertTitle = "Alerte Humidité Élevée 💧";
          alertBody =
              "Humidité à $humidity%. Surveillez l'apparition de mildiou ou moisissures.";
        }

        setState(() {
          if (alertTitle.isNotEmpty) {
            _globalStatus = alertBody;
            _alertActive = true;
          } else {
            String description = data['weather'][0]['description'];
            _globalStatus =
                "Météo : ${description[0].toUpperCase()}${description.substring(1)}\n"
                "Température : $temp°C\n"
                "Vent : ${windSpeed.toInt()} km/h | Humidité : $humidity%";
            _alertActive = false;
          }
        });
      } else if (response.statusCode == 401) {
        setState(() => _globalStatus = "Erreur : Clé API météo invalide");
      } else {
        setState(
          () => _globalStatus =
              "Serveur météo indisponible (${response.statusCode})",
        );
      }
    } on SocketException {
      setState(
        () =>
            _globalStatus = "Pas de connexion Internet (Vérifiez vos données)",
      );
    } on TimeoutException {
      setState(() => _globalStatus = "Connexion trop lente (Délai dépassé)");
    } catch (e) {
      setState(() => _globalStatus = "Erreur : $e");
    }
  }

  Future<void> _setArrosageReminder() async {
    // VÉRIFICATION ET DEMANDE DE PERMISSION SYSTÈME
    if (Platform.isAndroid) {
      final androidPlugin = flutterPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      bool? canSchedule = await androidPlugin?.canScheduleExactNotifications();

      if (canSchedule == false) {
        // Redirige directement l'utilisateur vers le menu "Alarmes et rappels" d'Android
        await androidPlugin?.requestExactAlarmsPermission();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Veuillez activer 'Alarmes et rappels' pour AgriYedji dans les réglages.",
              ),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 4),
            ),
          );
        }
        return; // On stoppe l'exécution tant que l'utilisateur n'a pas validé dans les réglages
      }
    }

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      helpText: "HEURE DE L'ARROSAGE",
    );

    if (pickedTime != null) {
      final String hours = pickedTime.hour.toString().padLeft(2, '0');
      final String minutes = pickedTime.minute.toString().padLeft(2, '0');
      final String formattedTime = "$hours:$minutes";

      // 1. CALCUL DE LA DATE EXACTE
      final now = tz_core.TZDateTime.now(tz_core.local);
      var scheduledDate = tz_core.TZDateTime(
        tz_core.local,
        now.year,
        now.month,
        now.day,
        pickedTime.hour,
        pickedTime.minute,
      );

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      // 2. VOLET VISUEL : Notification interne AgriYedji avec message complet
      try {
        await flutterPlugin.cancel(101);
        await flutterPlugin.zonedSchedule(
          101,
          "🚨 C'est l'heure de l'arrosage !",
          "Il est $formattedTime, vos plantes ont besoin d'eau. Vérifiez vos parcelles !",
          scheduledDate,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'climate_channel',
              'Alertes Climatiques Expert',
              channelDescription: 'Canal pour les rappels AgriYedji',
              importance: Importance.max,
              priority: Priority.high,
              visibility: NotificationVisibility.public,
              playSound: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents:
              DateTimeComponents.time, // Répétition quotidienne
        );
      } catch (e) {
        debugPrint("Erreur notification visuelle : $e");
      }

      // 3. VOLET SONORE : Alarme native dans l'Horloge du téléphone (Répétée 7j/7)
      if (Platform.isAndroid) {
        try {
          final AndroidIntent intent = AndroidIntent(
            action: 'android.intent.action.SET_ALARM',
            arguments: <String, dynamic>{
              'android.intent.extra.alarm.HOUR': pickedTime.hour,
              'android.intent.extra.alarm.MINUTES': pickedTime.minute,
              'android.intent.extra.alarm.MESSAGE':
                  "🚨 Heure d'arrosage - AgriYedji",
              'android.intent.extra.alarm.DAYS': <int>[
                1,
                2,
                3,
                4,
                5,
                6,
                7,
              ], // Lundi au Dimanche
              'android.intent.extra.alarm.SKIP_UI':
                  true, // Mettre à false pour voir l'horloge s'ouvrir et valider l'ajout ou à true pour programmer l'alarme directement en arrière-plan
            },
          );
          await intent.launch();
        } catch (e) {
          debugPrint("Erreur intent alarme native : $e");
        }
      }

      // 4. SAUVEGARDE HIVE POUR L'AFFICHAGE DU CARRÉ BLEU DANS L'APPLICATION
      final box = Hive.isBoxOpen('settings')
          ? Hive.box('settings')
          : await Hive.openBox('settings');

      await box.put('arrosage_time', formattedTime);

      // 5. RAFRAÎCHISSEMENT ET MESSAGE DE CONFIRMATION
      if (mounted) {
        setState(() {});

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Arrosage programmé à $formattedTime (Alarme + Notification)",
            ),
            backgroundColor: const Color(0xFF1B5E20),
          ),
        );
      }
    }
  }

  Widget _buildScheduledTimeCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder(
      valueListenable: Hive.box('settings').listenable(),
      builder: (context, Box box, _) {
        final scheduledTime = box.get('arrosage_time');

        if (scheduledTime == null || scheduledTime.toString().trim().isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0D47A1).withOpacity(0.3)
                : const Color(0xFFE3F2FD),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isDark ? const Color(0xFF42A5F5) : const Color(0xFF90CAF9),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.alarm_on,
                color: isDark
                    ? const Color(0xFF64B5F6)
                    : const Color(0xFF1565C0),
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                "Arrosage programmé à : $scheduledTime",
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFF64B5F6)
                      : const Color(0xFF1565C0),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHealthAlerts() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Vérification si l'utilisateur a désactivé les alertes sanitaires dans les paramètres
    final box = Hive.isBoxOpen('settings')
        ? Hive.box('settings')
        : Hive.box('settings');
    final bool allowSanitary = box.get('sanitary_alerts', defaultValue: true);

    // 1. Désactivé dans les paramètres
    if (!allowSanitary) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1B381E) : Colors.green.shade50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.green.shade700 : Colors.green.shade300,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(Icons.check_circle_outline, size: 60, color: Colors.green),
            SizedBox(height: 15),
            Text(
              "Alertes sanitaires désactivées dans les paramètres.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? const Color(0xFF81C784) : Colors.green,
              ),
            ),
          ],
        ),
      );
    }

    // 2. En cours de chargement
    if (_isLoadingAlerts) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 20.0),
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFF1B5E20)),
        ),
      );
    }

    // 3. En cas d'erreur de connexion ou réseau
    if (_sanitaryError != null) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF3E2723) : Colors.orange.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.orange.shade800 : Colors.orange,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.wifi_off,
              size: 50,
              color: isDark ? Colors.orange.shade300 : Colors.orange,
            ),
            const SizedBox(height: 10),
            Text(
              _sanitaryError!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ],
        ),
      );
    }

    // 4. Si une alerte sanitaire est DETECTÉE (Grand cadre ROUGE)
    if (_healthAlerts.isNotEmpty) {
      final alert = _healthAlerts.first;
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF3C1E1E) : Colors.red.shade50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.red.shade700 : Colors.red,
            width: 1.5,
          ),
        ),
        child: Column(
          // COLUMN permet au texte de passer sous le titre
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bug_report,
              size: 40,
              color: isDark ? Colors.red.shade300 : Colors.red,
            ),
            const SizedBox(height: 8),
            Text(
              "🚨 ALERTE SANITAIRE (${alert['type']})",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.red.shade300 : Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              alert['title'] ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              alert['body'] ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.grey.shade800,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
    }

    // 5. Si AUCUNE alerte sanitaire (Grand cadre VERT propre)
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B381E) : Colors.green.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.green.shade700 : Colors.green.shade300,
          width: 1.5,
        ),
      ),
      child: Column(
        // Utilisation stricte de Column pour éviter le débordement
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shield_outlined,
                color: isDark ? const Color(0xFF81C784) : Colors.green,
                size: 24,
              ),
              SizedBox(width: 10),
              Text(
                "Situation Sanitaire Calme",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? const Color(0xFF81C784) : Colors.green,
                ),
              ),
            ],
          ),
          SizedBox(height: 5),
          Text(
            "Aucune menace acridienne (criquets) ou maladie animale détectée dans votre zone.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Alertes & Station Météo"),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _analyzeAllWeatherRisks();
          await _fetchHealthAlerts();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              _buildHealthAlerts(),
              // Bloc central d'information Météo
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _alertActive
                      ? (isDark
                            ? const Color(0xFF3E2723)
                            : Colors.orange.shade100)
                      : (isDark
                            ? const Color(0xFF1B381E)
                            : Colors.green.shade100),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _alertActive
                        ? (isDark ? Colors.orange.shade800 : Colors.orange)
                        : (isDark ? Colors.green.shade700 : Colors.green),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _alertActive
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle_outline,
                      size: 60,
                      color: _alertActive
                          ? (isDark ? Colors.orange.shade300 : Colors.orange)
                          : (isDark ? const Color(0xFF81C784) : Colors.green),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _globalStatus,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _alertActive
                            ? (isDark ? Colors.orange.shade200 : Colors.black87)
                            : (isDark
                                  ? const Color(0xFF81C784)
                                  : Colors.black87),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              _buildScheduledTimeCard(),
              ElevatedButton.icon(
                onPressed: _setArrosageReminder,
                icon: const Icon(Icons.alarm_add),
                label: const Text("Programmer mon Arrosage Quotidien"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: isDark
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFF1B5E20),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- CLASSE ABOUT ---
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text("À propos d'AgriYedji")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: Checkbox.width == 0
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              //Image.asset('assets/images/logo.jpg', height: 120),
              // LOGO DÉCOUPÉ EN CERCLE AVEC BORDURE PROPRE
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? Colors.black54 : Colors.black12,
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF81C784)
                        : const Color(0xFF1B5E20),
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/logo.jpg',
                    height: 120,
                    width: 120,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Text(
                "AgriYedji",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  // Vert vif la nuit, vert forêt le jour
                  color: isDark
                      ? const Color(0xFF81C784)
                      : const Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 4),
              // SOUS-TITRE
              Text(
                "Antenne RENFORT de Koumra",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? const Color(0xFFFFD54F) // Jaune ambré lumineux la nuit
                      : const Color(
                          0xFFC99208,
                        ), // Or/Sable plus contrasté le jour
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Version 1.0.0",
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 30),
              Text(
                "AgriYedji est une plateforme numérique dédiée au développement agricole au Tchad. "
                "Inspirée par le modèle ReCA, notre mission est de mettre l'information technique "
                "et le conseil agricole à la portée de tous les producteurs, même dans les zones les plus reculées.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  // Couleur de texte adaptée au mode actif
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
              const SizedBox(height: 50),
              Text(
                "© 2026 AgriYedji - Tous droits réservés",
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey[500] : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
