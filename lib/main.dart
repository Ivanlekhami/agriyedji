import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/timezone.dart' as tz_core;
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'dart:io';
import 'dart:convert';

// Import de tes écrans et modèles
import 'screens/home_screen.dart';
import 'screens/options_screens.dart';
import 'screens/call_center_screen.dart';
import 'screens/diagnostic_screen.dart';
import 'screens/radio_screen.dart';
import 'models/diagnostic_model.dart';
import 'screens/settings_screens.dart';
import 'screens/fiches_pratiques_screen.dart';

// --- CONFIGURATION GLOBALE ---
const String taskName = "checkAlertsTask";
final FlutterLocalNotificationsPlugin flutterPlugin =
    FlutterLocalNotificationsPlugin();

// Gestionnaire de thème global accessible depuis SettingsScreen
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

class AlertService {
  /// Vérifie le niveau d'alerte acridienne pour le Tchad via l'API FAO ArcGIS
  static Future<Map<String, dynamic>?> checkChadLocustAlert() async {
    try {
      // Utilisation de Uri.https pour un encodage parfait des paramètres sans erreur 400
      final Uri url = Uri.https(
        'services3.arcgis.com',
        '/13936/arcgis/rest/services/Locust_Alerts/FeatureServer/0/query',
        {
          'where': "Country = 'CHAD' OR Country = 'TCHAD'",
          'outFields': '*',
          'f': 'json',
        },
      );

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Si l'API renvoie une erreur au format JSON
        if (data.containsKey('error')) {
          debugPrint("Erreur de requête ArcGIS : ${data['error']}");
          return {"hasAlert": false};
        }

        if (data['features'] != null && data['features'].isNotEmpty) {
          for (var feature in data['features']) {
            final attributes = feature['attributes'];
            // AlertLevel : 1 = Normal/Calme, 2 = Vigilance, 3 = Menace, 4 = Danger
            int alertLevel = attributes['AlertLevel'] ?? 1;

            if (alertLevel >= 3) {
              return {
                "hasAlert": true,
                "title": attributes['Title'] ?? "Alerte Acridienne Tchad",
                "body":
                    attributes['Description'] ??
                    "Recrudescence de criquets pèlerins signalée au Tchad par la FAO.",
              };
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Erreur lors de la vérification de l'API FAO : $e");
    }
    // Si la situation est calme ou en cas de retour vide
    return {"hasAlert": false};
  }

  static Future<Map<String, dynamic>> getDetailedAlert() async {
    String climateMsg = "";
    String sanitaryMsg = "";
    int count = 0;

    try {
      final box = Hive.isBoxOpen('settings')
          ? Hive.box('settings')
          : await Hive.openBox('settings');

      // 1. LECTURE DES PARAMÈTRES
      final bool allowClimate = box.get('climate_alerts', defaultValue: true);
      final bool allowSanitary = box.get('sanitary_alerts', defaultValue: true);

      // 2. ALERTES CLIMATIQUES
      if (allowClimate) {
        double latitude = 8.56;
        double longitude = 17.55;

        try {
          Position pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.low,
          ).timeout(const Duration(seconds: 10));
          latitude = pos.latitude;
          longitude = pos.longitude;
        } catch (e) {
          debugPrint("GPS indisponible en arrière-plan, position par défaut.");
        }

        const String apiKey = "93d0bdf0357425b8510d3c01aba1c363";
        final wRes = await http
            .get(
              Uri.parse(
                "https://api.openweathermap.org/data/2.5/weather?lat=$latitude&lon=$longitude&appid=$apiKey&units=metric",
              ),
            )
            .timeout(const Duration(seconds: 10));

        if (wRes.statusCode == 200) {
          final data = json.decode(wRes.body);

          String mainCondition = data['weather'][0]['main'];
          int humidity = data['main']['humidity'];
          double temp = data['main']['temp'].toDouble();
          double windKmH = data['wind']['speed'].toDouble() * 3.6;

          if (temp > 38) {
            climateMsg =
                "Alerte Météo : Il fait $temp°C. Arrosage d'urgence conseillé pour éviter le flétrissement.";
            count++;
          } else if (windKmH > 30) {
            climateMsg =
                "Vent violent (${windKmH.toStringAsFixed(1)} km/h) détecté !";
            count++;
          } else if (mainCondition == "Thunderstorm" ||
              mainCondition == "Rain") {
            climateMsg =
                "Alerte Intempéries ⛈️ : Orages ou pluies fortes détectés. Attention aux inondations de parcelles.";
            count++;
          } else if (humidity > 85) {
            climateMsg =
                "Alerte Humidité Élevée 💧 : Humidité à $humidity%. Surveillez l'apparition de mildiou ou moisissures.";
            count++;
          }
        }
      }

      // 3. ALERTES SANITAIRES (FAO VIA API ARCGIS)
      if (allowSanitary) {
        final locustResult = await AlertService.checkChadLocustAlert();
        if (locustResult != null && locustResult["hasAlert"] == true) {
          sanitaryMsg = "🚨 Alerte Sanitaire : ${locustResult['title']} !";
          count++;
        }
      }
    } catch (e) {
      debugPrint("Erreur Service: $e");
    }

    String combinedMsg = "";
    if (climateMsg.isNotEmpty) combinedMsg = climateMsg;
    if (sanitaryMsg.isNotEmpty) {
      combinedMsg = combinedMsg.isEmpty
          ? sanitaryMsg
          : "$combinedMsg | $sanitaryMsg";
    }

    return {
      "count": count,
      "message": combinedMsg,
      "climate_msg": climateMsg,
      "sanitary_msg": sanitaryMsg,
    };
  }
}

// --- DISPATCHER WORKMANAGER (ARRIÈRE-PLAN) ---
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    await Hive.initFlutter();

    final alertData = await AlertService.getDetailedAlert();

    if (alertData['count'] > 0) {
      // 1. Notification Météo (si active)
      if (alertData['climate_msg'] != null &&
          (alertData['climate_msg'] as String).isNotEmpty) {
        await flutterPlugin.show(
          1, // ID unique Météo
          "🚨 Alerte Climatique - AgriYedji",
          alertData['climate_msg'],
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'climate_channel',
              'Alertes Climatiques',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
            ),
          ),
        );
      }

      // 2. Notification Sanitaire (si active)
      if (alertData['sanitary_msg'] != null &&
          (alertData['sanitary_msg'] as String).isNotEmpty) {
        await flutterPlugin.show(
          2, // ID unique Sanitaire
          "🚨 Alerte Sanitaire - AgriYedji",
          alertData['sanitary_msg'],
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'sanitary_channel',
              'Alertes Sanitaires',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
            ),
          ),
        );
      }
    }
    return true;
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Hive
  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(DiagnosticRecordAdapter());
  }
  await Hive.openBox<DiagnosticRecord>('diagnostic_history');
  final settingsBox = await Hive.openBox('settings');

  // --- CHARGEMENT DU THÉME SAUVEGARDÉ AU DÉMARRAGE ---
  final String savedTheme = settingsBox.get(
    'theme_mode',
    defaultValue: 'light',
  );
  themeNotifier.value = (savedTheme == 'dark')
      ? ThemeMode.dark
      : ThemeMode.light;

  // 2. Notifications
  tz.initializeTimeZones();

  try {
    // Détection native du fuseau horaire en Dart (ex: "Africa/Ndjamena" ou "GMT+1")
    String timeZoneName = DateTime.now().timeZoneName;

    // Si le nom extrait est générique ou abrégé (comme WAT, CET, GMT),
    // on force le fuseau officiel de la zone pour éviter une erreur d'index
    if (timeZoneName.length <= 4 ||
        timeZoneName.contains('+') ||
        timeZoneName.contains('-')) {
      timeZoneName = 'Africa/Ndjamena';
    }

    tz_core.setLocalLocation(tz_core.getLocation(timeZoneName));
  } catch (e) {
    // Repli de secours universel
    tz_core.setLocalLocation(tz_core.getLocation('Africa/Ndjamena'));
    debugPrint("Repli fuseau horaire par défaut : $e");
  }
  const settings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  );

  await flutterPlugin.initialize(
    settings,
    onDidReceiveNotificationResponse: (NotificationResponse response) async {
      // Si la notification contient le chemin d'un fichier PDF
      if (response.payload != null && response.payload!.isNotEmpty) {
        final String filePath = response.payload!;
        if (await File(filePath).exists()) {
          await OpenFilex.open(filePath);
        }
      }
    },
  );

  if (Platform.isAndroid) {
    // CONFIGURATION FORCEE DU CANAL (Assure l'apparition des notifications exactes)
    final androidPlugin = flutterPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    // Canal 1 : Météo
    const AndroidNotificationChannel climateChannel =
        AndroidNotificationChannel(
          'climate_channel',
          'Alertes Climatiques',
          description: 'Canal pour les alertes météo',
          importance: Importance.max,
          playSound: true,
        );

    // Canal 2 : Sanitaire
    const AndroidNotificationChannel sanitaryChannel =
        AndroidNotificationChannel(
          'sanitary_channel',
          'Alertes Sanitaires',
          description: 'Canal pour les alertes criquets et santé',
          importance: Importance.max,
          playSound: true,
        );

    // Enregistrement du canal dans le système Android
    await androidPlugin?.createNotificationChannel(climateChannel);
    await androidPlugin?.createNotificationChannel(sanitaryChannel);

    // Demande la permission de base (la cloche)
    await androidPlugin?.requestNotificationsPermission();

    // Demande l'alarme exacte (le timing pour l'arrosage)
    await androidPlugin?.requestExactAlarmsPermission();
  }

  // 3. WorkManager
  await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  await Workmanager().registerPeriodicTask(
    "1",
    taskName,
    frequency: const Duration(hours: 2),
    //frequency: const Duration(minutes: 30),
    constraints: Constraints(networkType: NetworkType.connected),
  );

  runApp(const AgriYedjiApp());
}

class AgriYedjiApp extends StatelessWidget {
  const AgriYedjiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, ThemeMode currentMode, _) {
        return MaterialApp(
          title: 'AgriYedji',
          debugShowCheckedModeBanner: false,

          // CONFIGURATION DU THÈME CLAIR (Identité Visuelle du Tchad)
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              brightness: Brightness.light,
              seedColor: const Color(0xFF1B5E20), // Vert forêt
              primary: const Color(0xFF1B5E20),
              secondary: const Color(0xFFE6AD12), // Or/Sable
              surface: const Color(
                0xFFFDFCF5,
              ), // Fond crème pour le confort visuel
            ),
            // Style de la barre supérieure
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1B5E20),
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
            ),
          ),

          // CONFIGURATION DU THÈME SOMBRE
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              brightness: Brightness.dark,
              seedColor: const Color(0xFF1B5E20),
              primary: const Color(0xFF4CAF50),
              secondary: const Color(0xFFE6AD12),
              surface: const Color(0xFF1E1E1E), // Couleur des cartes
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0F3612),
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
            ),
            // Force tous les textes à être blancs/gris clair en mode sombre
            textTheme: const TextTheme(
              bodyLarge: TextStyle(color: Colors.white),
              bodyMedium: TextStyle(color: Colors.white70),
              titleMedium: TextStyle(color: Colors.white),
            ),
            cardTheme: CardThemeData(
              color: const Color(0xFF1E1E1E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                side: BorderSide(color: Colors.grey.shade800),
              ),
            ),
          ),

          themeMode: currentMode,
          home: const MainNavigationScreen(),
        );
      },
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  int _unreadCount = 0;

  final List<Widget> _pages = [
    const HomeScreen(),
    const CallCenterScreen(),
    const DiagnosticScreen(),
    const RadioScreen(),
    const FichesPratiquesScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _refreshBadge();
  }

  Future<void> _refreshBadge() async {
    final alertData = await AlertService.getDetailedAlert();
    if (mounted) {
      setState(() {
        _unreadCount = alertData['count'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AJOUT DE L'APPBAR AVEC LES 3 POINTS
      appBar: AppBar(
        title: const Text(
          'AgriYedji',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        actions: [
          // BOUTON NOTIFICATION AVEC LE CHIFFRE ROUGE (BADGE)
          IconButton(
            icon: Badge(
              label: Text("$_unreadCount"),
              isLabelVisible: _unreadCount > 0,
              backgroundColor: Colors.red,
              child: const Icon(Icons.notifications_none),
            ),
            onPressed: () {
              setState(() => _unreadCount = 0);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
          ),

          // MENU 3 POINTS
          PopupMenuButton<String>(
            onSelected: (value) {
              Widget destination;
              if (value == 'about') {
                destination = const AboutScreen();
              } else if (value == 'help') {
                destination = const HelpScreen();
              } else {
                destination = const SettingsScreen();
              }

              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => destination),
              );
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings, size: 18, color: Color(0xFFE6AD12)),
                    SizedBox(width: 8),
                    Text('Paramètres'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'about',
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: Color(0xFFE6AD12),
                    ),
                    SizedBox(width: 8),
                    Text('À propos'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'help',
                child: Row(
                  children: [
                    Icon(
                      Icons.help_outline,
                      size: 18,
                      color: Color(0xFFE6AD12),
                    ),
                    SizedBox(width: 8),
                    Text('Aide & Support'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _pages[_currentIndex],
      /*bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.eco_outlined),
            selectedIcon: Icon(Icons.eco),
            label: 'Conseil',
          ),
          NavigationDestination(
            icon: Icon(Icons.phone_in_talk_outlined),
            selectedIcon: Icon(Icons.phone_in_talk),
            label: 'Centre d\'appels',
          ),
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            selectedIcon: Icon(Icons.camera_alt),
            label: 'Diagnostic',
          ),
          NavigationDestination(
            icon: Icon(Icons.radio_outlined),
            selectedIcon: Icon(Icons.radio),
            label: 'Radio',
          ),
          NavigationDestination(
            icon: Icon(Icons.newspaper_outlined),
            selectedIcon: Icon(Icons.newspaper),
            label: 'Fiches pratiques',
          ),
        ],
      ),*/
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          // On définit ici le style pour TOUS les labels de la barre
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(
              fontSize: 10, // On réduit ici la taille pour que ça tienne
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (int index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.eco_outlined),
              selectedIcon: Icon(Icons.eco),
              label: 'Conseil',
            ),
            NavigationDestination(
              icon: Icon(Icons.phone_in_talk_outlined),
              selectedIcon: Icon(Icons.phone_in_talk),
              label: "Centre d'appels",
            ),
            NavigationDestination(
              icon: Icon(Icons.camera_alt_outlined),
              selectedIcon: Icon(Icons.camera_alt),
              label: 'Diagnostic',
            ),
            NavigationDestination(
              icon: Icon(Icons.radio_outlined),
              selectedIcon: Icon(Icons.radio),
              label: 'Radio',
            ),
            NavigationDestination(
              icon: Icon(Icons.newspaper_outlined),
              selectedIcon: Icon(Icons.newspaper),
              label: 'Fiche pratique',
            ),
          ],
        ),
      ),
    );
  }
}
