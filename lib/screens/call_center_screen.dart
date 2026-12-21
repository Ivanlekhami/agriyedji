import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/faq_data.dart';
import '../models/faq_model.dart';

class CallCenterScreen extends StatefulWidget {
  const CallCenterScreen({super.key});

  @override
  State<CallCenterScreen> createState() => _CallCenterScreenState();
}

class _CallCenterScreenState extends State<CallCenterScreen> {
  List<FAQ> _filteredFAQ = [];
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _smsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredFAQ = tchadFAQData; // Au départ, on affiche tout
  }

  @override
  void dispose() {
    _searchController.dispose(); // Libère la mémoire
    _smsController.dispose();
    super.dispose();
  }

  // --- LOGIQUE SMS ---
  Future<void> _sendSMS(String message) async {
    const String phoneNumber = "+23586499234";

    // 1. On prépare le texte avec une signature pour l'expert
    String fullMessage = "$message\n\n(Envoyé via l'application AgriYedji)";

    // 2. On utilise Uri.encodeComponent pour transformer les espaces en vrais caractères lisibles (%20)
    // Sur la plupart des téléphones Android, cela s'affichera parfaitement sans les '+'
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: phoneNumber,
      query: 'body=${Uri.encodeComponent(fullMessage)}',
    );

    try {
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
      } else {
        // Si le lien direct échoue, on tente une méthode alternative plus simple
        final String url =
            "sms:$phoneNumber?body=${Uri.encodeFull(fullMessage)}";
        if (await canLaunchUrl(Uri.parse(url))) {
          await launchUrl(Uri.parse(url));
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Impossible d'ouvrir votre application SMS."),
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint("Erreur SMS: $e");
    }
  }

  // --- BOITE DE DIALOGUE SMS ---
  void _showSMSDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              Icons.message,
              color: isDark ? const Color(0xFF81C784) : const Color(0xFF1B5E20),
            ),
            SizedBox(width: 10),
            Text(
              "Poser une question",
              style: TextStyle(
                fontSize: 18,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        content: TextField(
          controller: _smsController,
          maxLines: 4,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: "Décrivez votre problème agricole ici...",
            hintStyle: TextStyle(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: isDark ? Colors.grey[700]! : Colors.grey[400]!,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              if (_smsController.text.trim().isNotEmpty) {
                String msg = _smsController.text;
                Navigator.pop(context);
                _sendSMS(msg);
                _smsController.clear();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark
                  ? const Color(0xFF2E7D32)
                  : const Color(0xFF1B5E20),
            ),
            child: const Text("Envoyer", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- LOGIQUE D'APPEL ---
  Future<void> _makePhoneCall() async {
    const String phoneNumber = "+23586499234"; // Numéro technique AgriYedji
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Action impossible sur cet appareil."),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Erreur appel: $e");
    }
  }

  // --- LOGIQUE DE RECHERCHE ---
  void _runFilter(String enteredKeyword) {
    List<FAQ> results = [];
    if (enteredKeyword.isEmpty) {
      results = tchadFAQData;
    } else {
      results = tchadFAQData
          .where(
            (faq) =>
                faq.question.toLowerCase().contains(
                  enteredKeyword.toLowerCase(),
                ) ||
                faq.answer.toLowerCase().contains(
                  enteredKeyword.toLowerCase(),
                ) ||
                faq.location.toLowerCase().contains(
                  enteredKeyword.toLowerCase(),
                ),
          )
          .toList();
    }

    setState(() {
      _filteredFAQ = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Centre d'Appels FAQ"),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      // AJOUT DU BOUTON FLOTTANT
      floatingActionButton: FloatingActionButton(
        onPressed: _showSMSDialog,
        backgroundColor: const Color(0xFFE6AD12), // Couleur Or AgriYedji
        child: const Icon(Icons.sms, color: Colors.white),
      ),
      body: Column(
        children: [
          // 1. BANNIÈRE D'APPEL
          _buildHeaderCall(context),

          // 2. BARRE DE RECHERCHE
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => _runFilter(value),
              decoration: InputDecoration(
                labelText: 'Rechercher une question...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFFE6AD12)),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _runFilter('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: Color(0xFF1B5E20),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Résultats",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),
          ),

          // 3. LISTE DES QUESTIONS FILTRÉES
          Expanded(
            child: _filteredFAQ.isNotEmpty
                ? ListView.builder(
                    itemCount: _filteredFAQ.length,
                    itemBuilder: (context, index) {
                      final faq = _filteredFAQ[index];
                      return _buildFAQCard(faq);
                    },
                  )
                : _buildNoResult(),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResult() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 60, color: Colors.grey),
          SizedBox(height: 10),
          Text("Aucune question trouvée pour ce mot-clé."),
        ],
      ),
    );
  }

  // --- WIDGETS DE COMPOSANTS ---
  Widget _buildHeaderCall(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E1E1E)
            : const Color(0xFF1B5E20).withOpacity(0.05),
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              "Besoin d'une réponse urgente ?",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: _makePhoneCall,
            icon: const Icon(Icons.call, size: 18),
            label: const Text("Appeler", style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE6AD12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQCard(FAQ faq) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
      elevation: 0,
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
        ),
      ),
      child: ExpansionTile(
        iconColor: const Color(0xFFE6AD12),
        collapsedIconColor: isDark ? Colors.grey[400] : Colors.grey,
        title: Text(
          faq.question,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          "${faq.location} • ${faq.date}",
          style: TextStyle(
            fontSize: 11,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Text(
              faq.answer,
              style: TextStyle(
                height: 1.5,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
