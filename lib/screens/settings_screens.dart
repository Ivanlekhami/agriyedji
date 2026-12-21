import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../main.dart';
import 'user_guide_screen.dart';

// --- PAGE PARAMÈTRES ---
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Variables d'état pour mémoriser les choix de l'agriculteur
  String _selectedLanguage = "Français";
  bool _climateAlerts = true;
  bool _sanitaryAlerts = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // Charge les préférences enregistrées dans Hive au démarrage
  Future<void> _loadSettings() async {
    final box = Hive.isBoxOpen('settings')
        ? Hive.box('settings')
        : await Hive.openBox('settings');

    final String savedTheme = box.get('theme_mode', defaultValue: 'light');

    setState(() {
      _climateAlerts = box.get('climate_alerts', defaultValue: true);
      _sanitaryAlerts = box.get('sanitary_alerts', defaultValue: true);
      _selectedLanguage = box.get('language', defaultValue: "Français");

      // Met à jour le notifier global d'après Hive[cite: 1, 8]
      themeNotifier.value = (savedTheme == 'dark')
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  // Sauvegarde un réglage dans Hive
  // Sauvegarde un réglage dans Hive[cite: 1]
  Future<void> _saveSetting(String key, dynamic value) async {
    final box = Hive.isBoxOpen('settings')
        ? Hive.box('settings')
        : await Hive.openBox('settings');
    await box.put(key, value);
  }

  // Fonction pour afficher la sélection du thème
  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ValueListenableBuilder<ThemeMode>(
          valueListenable: themeNotifier,
          builder: (context, currentTheme, _) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: const Text("Choisir le thème"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<ThemeMode>(
                    title: const Text("Mode Clair"),
                    value: ThemeMode.light,
                    groupValue: currentTheme,
                    activeColor: const Color(0xFFE6AD12),
                    onChanged: (ThemeMode? value) {
                      if (value != null) {
                        themeNotifier.value = value;
                        _saveSetting(
                          'theme_mode',
                          'light',
                        ); // Persistance[cite: 1]
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                  RadioListTile<ThemeMode>(
                    title: const Text("Mode Sombre"),
                    value: ThemeMode.dark,
                    groupValue: currentTheme,
                    activeColor: const Color(0xFFE6AD12),
                    onChanged: (ThemeMode? value) {
                      if (value != null) {
                        themeNotifier.value = value;
                        _saveSetting(
                          'theme_mode',
                          'dark',
                        ); // Persistance[cite: 1]
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Fonction pour afficher le choix de la langue
  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text("Sélectionnez la langue"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: const Text("Français"),
                value: "Français",
                groupValue: _selectedLanguage,
                activeColor: const Color(0xFFE6AD12),
                onChanged: (String? value) {
                  setState(() {
                    _selectedLanguage = value!;
                  });
                  _saveSetting('language', value);
                  Navigator.of(context).pop();
                },
              ),
              RadioListTile<String>(
                title: const Text("Arabe"),
                value: "Arabe",
                groupValue: _selectedLanguage,
                activeColor: const Color(0xFFE6AD12),
                onChanged: (String? value) {
                  setState(() {
                    _selectedLanguage = value!;
                  });
                  _saveSetting('language', value);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Paramètres"),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          _buildSectionTitle("Préférences"),

          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeNotifier,
            builder: (context, currentTheme, _) {
              final isLight = currentTheme == ThemeMode.light;
              return ListTile(
                leading: Icon(
                  isLight ? Icons.light_mode : Icons.dark_mode,
                  color: const Color(0xFF1B5E20),
                ),
                title: const Text("Thème de l'application"),
                subtitle: Text(
                  isLight ? "Mode Clair" : "Mode Sombre",
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
                onTap: _showThemeDialog,
              );
            },
          ),
          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.language, color: Color(0xFF1B5E20)),
            title: const Text("Langue de l'application"),
            subtitle: Text(
              _selectedLanguage == "Français"
                  ? "Français"
                  : "Arabe (Arabe bientôt disponible)",
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey,
            ),
            onTap: _showLanguageDialog,
          ),
          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.menu_book, color: Color(0xFF1B5E20)),
            title: const Text("Guide d'utilisation"),
            subtitle: Text(
              "Comment utiliser les fonctionnalités d'AgriYedji",
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UserGuideScreen(),
                ),
              );
            },
          ),
          const Divider(height: 1),

          _buildSectionTitle("Notifications"),
          SwitchListTile(
            secondary: const Icon(
              Icons.notifications_active,
              color: Color(0xFF1B5E20),
            ),
            title: const Text("Alertes Climatiques"),
            subtitle: const Text("Recevoir des alertes sur la météo"),
            value: _climateAlerts,
            activeColor: const Color(0xFFE6AD12),
            onChanged: (bool value) {
              setState(() {
                _climateAlerts = value;
              });
              _saveSetting('climate_alerts', value);
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.bug_report, color: Color(0xFF1B5E20)),
            title: const Text("Alertes Sanitaires"),
            subtitle: const Text("Invasion de criquets ou maladies animales"),
            value: _sanitaryAlerts,
            activeColor: const Color(0xFFE6AD12),
            onChanged: (bool value) {
              setState(() {
                _sanitaryAlerts = value;
              });
              _saveSetting('sanitary_alerts', value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
          fontSize: 14,
        ),
      ),
    );
  }
}

// --- PAGE AIDE & SUPPORT ---
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  Future<void> _launchContact(String url, BuildContext context) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Impossible d'ouvrir l'application de contact."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Aide & Support"),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.support_agent, size: 80, color: Color(0xFFE6AD12)),
            const SizedBox(height: 20),
            Text(
              "Besoin d'assistance ?",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Nos conseillers agricoles sont là pour vous aider du Lundi au Vendredi.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 30),

            // --- CARTE D'ACCÈS AU GUIDE D'UTILISATION ---
            Card(
              elevation: 0,
              color: isDark
                  ? const Color(0xFF1B381E)
                  : const Color(0xFF1B5E20).withOpacity(0.08),
              margin: const EdgeInsets.only(bottom: 25),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                side: BorderSide(
                  color: isDark
                      ? const Color(0xFF81C784)
                      : const Color(0xFF1B5E20).withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF81C784).withOpacity(0.2)
                        : const Color(0xFF1B5E20).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.menu_book,
                    color: isDark
                        ? const Color(0xFF81C784)
                        : const Color(0xFF1B5E20),
                  ),
                ),
                title: Text(
                  "Guide d'utilisation",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  "Découvrez comment utiliser toutes les fonctionnalités d'AgriYedji",
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Color(0xFFE6AD12),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UserGuideScreen(),
                    ),
                  );
                },
              ),
            ),

            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(bottom: 15),
                child: Text(
                  "Contacts direct",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),

            _buildContactCard(
              context,
              Icons.phone,
              "Appeler un conseiller",
              "+235 86 49 92 34",
              "tel:+23586499234",
            ),
            _buildContactCard(
              context,
              Icons.chat,
              "WhatsApp AgriYedji",
              "+235 99 87 99 86",
              "https://wa.me/23599879986",
            ),
            _buildContactCard(
              context,
              Icons.email,
              "Email",
              "agriyedji@gmail.com",
              "mailto:agriyedji@gmail.com?subject=Demande d'assistance AgriYedji",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(
    BuildContext context,
    IconData icon,
    String title,
    String info,
    String url,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 15),
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF81C784).withOpacity(0.15)
                : const Color(0xFF1B5E20).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: isDark ? const Color(0xFF81C784) : const Color(0xFF1B5E20),
          ),
        ),
        title: Text(
          title,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        ),
        subtitle: Text(
          info,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.grey[300] : Colors.black87,
          ),
        ),
        trailing: const Icon(Icons.open_in_new, size: 18, color: Colors.grey),
        onTap: () => _launchContact(url, context),
      ),
    );
  }
}
