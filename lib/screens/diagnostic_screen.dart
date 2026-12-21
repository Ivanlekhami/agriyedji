import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'dart:async';
import '../models/diagnostic_model.dart';

class DiagnosticScreen extends StatefulWidget {
  const DiagnosticScreen({super.key});

  @override
  State<DiagnosticScreen> createState() => _DiagnosticScreenState();
}

class _DiagnosticScreenState extends State<DiagnosticScreen>
    with SingleTickerProviderStateMixin {
  File? _image;
  bool _isAnalyzing = false;
  String _aiResult = "";
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();

  // Accès à la boîte Hive persistante
  final Box<DiagnosticRecord> _historyBox = Hive.box<DiagnosticRecord>(
    'diagnostic_history',
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- PERSISTANCE ---
  void _saveToDatabase() {
    if (_image == null || _aiResult.isEmpty) return;

    final newRecord = DiagnosticRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now()),
      imagePath: _image!.path,
      aiResult: _aiResult,
    );

    _historyBox.add(newRecord);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Diagnostic sauvegardé dans l'historique")),
    );
  }

  // --- LOGIQUE IMAGE ---
  Future<void> _pickImage(ImageSource source) async {
    final XFile? selectedImage = await _picker.pickImage(
      source: source,
      maxWidth: 1024, // Redimensionne la largeur
      maxHeight: 1024, // Redimensionne la hauteur
      imageQuality: 85, // Compresse en JPEG propre et très léger
    );
    if (selectedImage != null) {
      setState(() {
        _image = File(selectedImage.path);
        _aiResult = "";
      });
    }
  }

  // --- LOGIQUE IA ---
  Future<void> _analyzeWithAI() async {
    if (_image == null) return;

    setState(() {
      _isAnalyzing = true;
      _aiResult = "";
    });

    try {
      // 1. Ton URL Render personnalisée (Zéro blocage, traitement à distance)
      final Uri url = Uri.parse(
        'https://agriyedji-backend.onrender.com/predict',
      );

      // 2. Création d'une requête Multipart (Standard universel du Web)
      final request = http.MultipartRequest('POST', url);

      // Attachement de la photo de la culture
      request.files.add(
        await http.MultipartFile.fromPath('file', _image!.path),
      );

      // 3. Envoi au serveur avec un Timeout
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

        String titre = jsonResponse['titre'] ?? "Inconnu";
        String symptomes =
            jsonResponse['symptomes'] ?? "Aucun symptôme détaillé.";
        String solution =
            jsonResponse['solution'] ?? "Aucun traitement proposé.";
        double score = ((jsonResponse['score'] ?? 0.0) as num).toDouble() * 100;

        setState(() {
          _aiResult =
              "🔬 [Diagnostic AgriYedji]\n"
              "🌿 Culture & Pathologie : $titre\n"
              "🎯 Fiabilité : ${score.toStringAsFixed(1)}%\n\n"
              "👁️ Symptômes observés :\n$symptomes\n\n"
              "🛠️ Solution & Traitement recommandé :\n$solution";
          _isAnalyzing = false;
        });

        _saveToDatabase();
      } else {
        throw "Erreur serveur (Code : ${response.statusCode})";
      }
    } on SocketException catch (_) {
      // Gère le cas où l'agriculteur n'a pas de réseau ou si les données mobiles sont coupées
      setState(() {
        _aiResult =
            "📡 [Problème Réseau]\n\n"
            "Impossible de joindre le serveur de calcul AgriYedji.\n\n"
            "👉 Vérifiez votre couverture réseau ou votre forfait Internet.";
        _isAnalyzing = false;
      });
    } on TimeoutException catch (_) {
      // Gère le cas où la connexion internet est trop lente (2G / Zone reculée)
      setState(() {
        _aiResult =
            "⏱️ [Connexion trop lente]\n\n"
            "Le service IA s'initialise. Veuillez relancer l'analyse dans 10 secondes.\n\n"
            "💬 Astuce : Déplacez-vous vers une zone mieux couverte ou utilisez le bouton 'Expert WhatsApp' ci-dessous.";
        _isAnalyzing = false;
      });
    } catch (e) {
      // Filet de sécurité général
      setState(() {
        _aiResult =
            "🤖 [Analyse Automatique Indisponible]\n\n"
            "Le service de calcul à distance rencontre une légère perturbation.\n\n"
            "👉 Pas de panique ! Utilisez le bouton 'Expert WhatsApp' pour envoyer directement votre photo à notre équipe d'agronomes.";
        _isAnalyzing = false;
      });
    }
  }

  // --- LOGIQUE WHATSAPP ---
  Future<void> _sendToWhatsApp() async {
    String phoneNumber = "23599879986";
    String aiInfo = _aiResult.isNotEmpty
        ? "\n\nSuggestion IA : $_aiResult"
        : "";
    String message =
        "Bonjour AgriYedji, j'ai besoin d'une confirmation pour ce diagnostic.$aiInfo";

    var whatsappUrl =
        "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}";

    if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
      await launchUrl(
        Uri.parse(whatsappUrl),
        mode: LaunchMode.externalApplication,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Diagnostic AgriYedji"),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFFE6AD12),
          unselectedLabelColor:
              Colors.white70, // Plus lisible sur le fond vert de l'appbar
          indicatorColor: const Color(0xFFE6AD12),
          tabs: const [
            Tab(text: "Nouveau Scan", icon: Icon(Icons.add_a_photo)),
            Tab(text: "Historique", icon: Icon(Icons.history)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildScanView(), _buildHistoryView()],
      ),
    );
  }

  // --- VUE 1 : SCAN ---
  Widget _buildScanView() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            "Analyse de Santé",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? const Color(0xFF81C784) : const Color(0xFF1B5E20),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "Prenez une photo nette pour l'IA et nos experts.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 25),
          _buildImageDisplay(),
          const SizedBox(height: 25),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: Icons.camera_alt,
                  label: "Caméra",
                  color: isDark
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: _buildActionButton(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: Icons.photo_library,
                  label: "Galerie",
                  color: const Color(0xFFE6AD12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          if (_isAnalyzing)
            Padding(
              padding: EdgeInsets.only(bottom: 20),
              child: CircularProgressIndicator(
                color: isDark
                    ? const Color(0xFF81C784)
                    : const Color(0xFF1B5E20),
              ),
            ),
          if (_aiResult.isNotEmpty) _buildAIResponseBox(),
          if (_image != null && !_isAnalyzing) _buildHybridActionButtons(),
        ],
      ),
    );
  }

  // --- VUE 2 : HISTORIQUE OPTIMISÉE ---
  Widget _buildHistoryView() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder(
      valueListenable: _historyBox.listenable(),
      builder: (context, Box<DiagnosticRecord> box, _) {
        if (box.isEmpty) {
          return Center(
            child: Text(
              "Aucun historique disponible.",
              style: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey,
                fontSize: 16,
              ),
            ),
          );
        }

        final records = box.values.toList().reversed.toList();

        return ListView.builder(
          itemCount: records.length,
          itemBuilder: (context, index) {
            final record = records[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
              elevation: 1,
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(10),
                // Au clic sur la carte, on ouvre le modal avec le diagnostic complet
                onTap: () => _showFullDiagnosticModal(context, record),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(record.imagePath),
                    width: 55,
                    height: 55,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.broken_image,
                      size: 30,
                      color: isDark ? Colors.grey[600] : Colors.grey,
                    ),
                  ),
                ),
                title: Text(
                  "Diagnostic du ${record.date}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 5.0),
                  child: Text(
                    record.aiResult,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  // Appel de la pop-up de confirmation de suppression
                  onPressed: () => _showDeleteConfirmation(context, record),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- 1. POP-UP DE CONFIRMATION AVANT SUPPRESSION ---
  void _showDeleteConfirmation(BuildContext context, DiagnosticRecord record) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            "Supprimer le diagnostic ?",
            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          ),
          content: Text(
            "Cette action est définitive. Êtes-vous sûr de vouloir retirer ce diagnostic de votre historique ?",
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black87),
          ),
          actions: [
            TextButton(
              child: const Text(
                "Annuler",
                style: TextStyle(color: Colors.grey),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                "Supprimer",
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () {
                record.delete(); // Suppression locale Hive
                Navigator.of(
                  context,
                ).pop(); // Fermeture de la boîte de dialogue
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Diagnostic supprimé avec succès."),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  // --- 2. MODAL DÉTAILLÉ DE L'HISTORIQUE (FEUILLE MOBILE DU BAS) ---
  void _showFullDiagnosticModal(BuildContext context, DiagnosticRecord record) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled:
          true, // Permet au modal de prendre plus de place si nécessaire
      backgroundColor: Colors
          .transparent, // On laisse le conteneur Material gérer la couleur et les arrondis
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75, // Ouvre à 75% de l'écran
          maxChildSize: 0.95, // Peut monter jusqu'à 95%
          minChildSize: 0.5,
          builder: (context, scrollController) {
            // LE CORRECTIF EST ICI : On utilise un widget Material blanc pour forcer le fond
            return Material(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              elevation: 5,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Petite barre grise d'indication pour glisser vers le bas
                    Center(
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[700] : Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 5,
                      ),
                      child: Text(
                        "Fiche d'archive - ${record.date}",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    Divider(
                      height: 20,
                      thickness: 1,
                      color: isDark ? Colors.grey[800] : Colors.grey[300],
                    ),

                    // Affichage de la photo archivée
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      height: 220,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.file(
                          File(record.imagePath),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: isDark
                                    ? Colors.grey[900]
                                    : Colors.grey[200],
                                child: const Icon(
                                  Icons.broken_image,
                                  size: 50,
                                  color: Colors.grey,
                                ),
                              ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Bloc du diagnostic textuel complet
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1B381E)
                              : Colors.green[50]?.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? Colors.green.shade700
                                : Colors.green[100]!,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          record.aiResult,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.5,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Bouton de fermeture
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark
                              ? const Color(0xFF2E7D32)
                              : const Color(0xFF1E4620),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          "Fermer la fiche",
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 25,
                    ), // Espace de sécurité pour les écrans à encoche du bas
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Widgets utilitaires (inchangés)
  Widget _buildImageDisplay() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 280,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.grey.shade800 : Colors.green.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _image != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(_image!, fit: BoxFit.cover),
            )
          : Icon(
              Icons.image_search,
              size: 80,
              color: isDark ? const Color(0xFF81C784) : const Color(0xFF1B5E20),
            ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildAIResponseBox() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    bool isError =
        _aiResult.contains("Exception") || _aiResult.contains("Erreur");

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: isError
            ? (isDark ? const Color(0xFF3C1E1E) : Colors.red.shade50)
            : (isDark
                  ? const Color(0xFF1A237E).withOpacity(0.3)
                  : Colors.blue.shade50),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isError
              ? (isDark ? Colors.red.shade700 : Colors.red.shade200)
              : (isDark ? Colors.blue.shade700 : Colors.blue.shade200),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isError ? Icons.error_outline : Icons.psychology,
                color: isError
                    ? (isDark ? Colors.red.shade300 : Colors.red)
                    : (isDark ? Colors.blue.shade300 : Colors.blue),
              ),
              const SizedBox(width: 8),
              Text(
                isError ? "Problème d'Analyse" : "Analyse IA AgriYedji",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          Divider(color: isDark ? Colors.grey[700] : Colors.grey[300]),
          Text(
            _aiResult,
            style: TextStyle(
              height: 1.4,
              fontSize: 14,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHybridActionButtons() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _analyzeWithAI,
            icon: const Icon(Icons.auto_awesome),
            label: const Text(
              "Lancer l'Analyse IA",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark
                  ? const Color(0xFF2E7D32)
                  : const Color(0xFF1B5E20),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _sendToWhatsApp,
            //icon: const Icon(Icons.chat_bubble_outline),
            icon: const Icon(Icons.wechat),
            label: const Text(
              "Expert WhatsApp",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: isDark
                  ? const Color(0xFF81C784)
                  : const Color(0xFF1B5E20),
              side: BorderSide(
                color: isDark
                    ? const Color(0xFF81C784)
                    : const Color(0xFF1B5E20),
                width: 2,
              ),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
      ],
    );
  }
}
