import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../main.dart'; // Pour utiliser la variable globale flutterPlugin
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../data/fiche_pratique_data.dart';
import '../models/fiche_technique.dart';

class FichesPratiquesScreen extends StatefulWidget {
  const FichesPratiquesScreen({super.key});

  @override
  State<FichesPratiquesScreen> createState() => _FichesPratiquesScreenState();
}

class _FichesPratiquesScreenState extends State<FichesPratiquesScreen> {
  List<FicheTechnique> _filteredFiches = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredFiches = fichesTechniquesData;
  }

  Future<void> _downloadFiche(String assetPath) async {
    try {
      final byteData = await rootBundle.load(assetPath);
      final String fileName = assetPath.split('/').last;

      Directory? directory;
      String locationName = "Téléchargements";

      if (Platform.isAndroid) {
        final mainDownloadDir = Directory('/storage/emulated/0/Download');
        if (await mainDownloadDir.exists()) {
          directory = mainDownloadDir;
          locationName = "Téléchargements";
        } else {
          directory = await getExternalStorageDirectory();
          locationName = "Stockage externe";
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
        locationName = "Documents";
      }

      if (directory == null) throw "Stockage inaccessible";

      final String filePath = '${directory.path}/$fileName';
      final File file = File(filePath);
      await file.writeAsBytes(byteData.buffer.asUint8List());

      // --- ENVOI DE LA NOTIFICATION AVEC LE PATH EN PAYLOAD ---
      await _showDownloadNotification(fileName, filePath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Fiche enregistrée dans $locationName"),
            backgroundColor: const Color(0xFF1B5E20),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- NOTIFICATION AVEC PAYLOAD POUR OUVRIR LE PDF ---
  Future<void> _showDownloadNotification(
    String fileName,
    String filePath,
  ) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'download_channel',
          'Téléchargements',
          channelDescription: 'Canal pour l\'ouverture des fiches PDF',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
          icon: '@mipmap/ic_launcher',
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await flutterPlugin.show(
      3,
      "📥 Téléchargement terminé",
      "Appuyez pour ouvrir $fileName", // Message clair et universel
      notificationDetails,
      payload: filePath, // Passe le chemin du fichier au clic
    );
  }

  void _runFilter(String query) {
    setState(() {
      _filteredFiches = fichesTechniquesData
          .where(
            (f) =>
                f.variete.toLowerCase().contains(query.toLowerCase()) ||
                f.titre.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // --- EN-TÊTE STYLISÉ ---
          Stack(
            children: [
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF0F3612)
                      : const Color(0xFF1B5E20),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Fiches Pratiques",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        "Consultez les conseils de l'ITRAD",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 20),
                      // --- BARRE DE RECHERCHE CORRIGÉE POUR LE MODE SOMBRE ---
                      Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E1E1E)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: _runFilter,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          decoration: InputDecoration(
                            hintText: "Rechercher une variété...",
                            hintStyle: TextStyle(
                              color: isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Color(0xFFE6AD12),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // --- LISTE DES FICHES ---
          Expanded(
            child: _filteredFiches.isNotEmpty
                ? ListView.builder(
                    itemCount: _filteredFiches.length,
                    padding: const EdgeInsets.only(top: 10, bottom: 20),
                    itemBuilder: (context, index) {
                      final fiche = _filteredFiches[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E1E1E)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: isDark
                                ? Colors.grey.shade800
                                : Colors.green.withOpacity(0.1),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [
                                BoxShadow(color: Colors.black12, blurRadius: 4),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                fiche.imagePath,
                                width: 55,
                                height: 55,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.eco,
                                      color: Colors.green,
                                      size: 40,
                                    ),
                              ),
                            ),
                          ),
                          title: Text(
                            fiche.variete,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            fiche.titre,
                            style: TextStyle(
                              color: isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            color: Color(0xFFE6AD12),
                            size: 18,
                          ),
                          onTap: () => _showFicheDetails(fiche),
                        ),
                      );
                    },
                  )
                : const Center(child: Text("Aucune fiche trouvée.")),
          ),
        ],
      ),
    );
  }

  void _showFicheDetails(FicheTechnique fiche) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: Column(
          children: [
            const Icon(
              Icons.description_outlined,
              color: Color(0xFFE6AD12),
              size: 40,
            ),
            const SizedBox(height: 10),
            Text(
              fiche.variete,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark
                    ? const Color(0xFF81C784)
                    : const Color(0xFF1B5E20),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRow(Icons.timer, "Cycle :", fiche.cycle, isDark),
              _buildRow(
                Icons.bar_chart,
                "Rendement :",
                fiche.rendement,
                isDark,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(),
              ),
              _buildSection(
                "Points forts :",
                fiche.pointsForts,
                isDark ? const Color(0xFF81C784) : Colors.green,
                isDark,
              ),
              const SizedBox(height: 10),
              _buildSection(
                "Points faibles :",
                fiche.pointsFaibles,
                isDark ? Colors.red.shade300 : Colors.redAccent,
                isDark,
              ),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 15,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Fermer",
              style: TextStyle(
                color: isDark ? const Color(0xFF81C784) : Colors.green,
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _downloadFiche(fiche.assetPath);
            },
            icon: const Icon(Icons.download_for_offline, size: 20),
            label: const Text("Enregistrer"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE6AD12),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(IconData icon, String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isDark ? const Color(0xFF81C784) : const Color(0xFF1B5E20),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: isDark ? Colors.white70 : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content, Color color, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.2 : 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? color.withOpacity(0.4) : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 3),
          Text(
            content,
            style: TextStyle(
              fontSize: 13,
              height: 1.3,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
