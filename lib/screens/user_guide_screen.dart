import 'package:flutter/material.dart';

class UserGuideScreen extends StatelessWidget {
  const UserGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Guide d'Utilisation"),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // INTRO
            Text(
              "📱 Guide d'Utilisation - AgriYedji",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? const Color(0xFF81C784)
                    : const Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Bienvenue sur AgriYedji, votre assistant numérique dédié à l'accompagnement et au conseil agricole au Tchad. Ce guide vous présente rapidement les fonctionnalités clés pour tirer le meilleur parti de votre application.",
              textAlign: TextAlign.justify,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
            const Divider(height: 30),

            // SECTIONS DU GUIDE
            _buildGuideSection(context, "1. Conseils Techniques", [
              "• Recherche rapide : Retrouvez facilement des conseils adaptés à votre zone géographique (Zone Sahélienne, Soudanienne, etc.) grâce à la barre de recherche.",
              "• Fiches détaillées : Consultez les techniques de semis, d'entretien et de récolte pour le Sorgho, le Mil, le Maïs, le Riz et bien d'autres.",
              "• Conseil audio local : Écoutez les explications vocales en Arabe tchadien et en Sara (Enregistrements bientôt disponibles).",
            ]),
            _buildGuideSection(context, "2. Centre d'Appels & Assistance SMS", [
              "• Foire Aux Questions (FAQ) : Parcourez les questions posées par d'autres producteurs/éleveurs et vérifiez les réponses données par nos experts.",
              "• Posez votre question par SMS : Cliquez sur le bouton orange de message en bas à droite pour décrire votre problème. Un SMS prérempli sera envoyé à notre centre technique.",
              "• Appel d'urgence : Utilisez le bouton « Appeler » pour joindre directement un conseiller agricole par téléphone.",
            ]),
            _buildGuideSection(context, "3. Diagnostic de Santé par Image (IA)", [
              "• Nouveau Scan : Prenez une photo nette de la feuille ou de la plante malade avec votre Caméra ou sélectionnez une photo depuis votre Galerie.",
              "• Analyse IA : L'intelligence artificielle analyse la photo, identifie la pathologie et vous propose un traitement recommandé. (Nécessite une connexion Internet).",
              "• Expert WhatsApp : Pour plus de certitude, transmettez directement votre diagnostic à nos agronomes sur WhatsApp pour confirmation.",
              "• Historique : Retrouvez toutes vos fiches d'archives de santé à tout moment dans l'onglet Historique.",
            ]),
            _buildGuideSection(context, "4. Radio & Replays Agricoles", [
              "• Direct Radio : Écoutez les émissions en ligne en temps réel sur BBC Afrique. (Nécessite une connexion Internet).",
              "• Replay : Réécoutez les émissions agricoles archivées, classées par thème, animateur et langue. (Enregistrements bientôt disponibles).",
            ]),
            _buildGuideSection(context, "5. Fiches Pratiques ITRAD (PDF)", [
              "• Consultation : Découvrez les fiches des variétés sélectionnées par l'ITRAD avec leurs caractéristiques (cycle de culture, rendement, points forts et points faibles).",
              "• Téléchargement Hors-Ligne : Téléchargez les fiches PDF sur votre téléphone pour les consulter sur le terrain.",
              "• Ouverture rapide : Cliquez sur la notification de téléchargement pour ouvrir directement le fichier PDF.",
            ]),
            _buildGuideSection(context, "6. Station Météo & Rappels d'Arrosage", [
              "Ouvrez la station météo en appuyant sur l'icône Notification (la cloche en haut à droite).",
              "• Alerte Climatique : Recevez des avertissements automatiques en cas de fortes chaleurs, vents violents ou pluies d'inondation.",
              "• Alerte Sanitaire : Restez informé des alertes d'invasions acridiennes (criquets) de la FAO.",
              "• Rappel d'Arrosage : Programmez une alarme et une notification quotidienne pour ne pas oublier d'arroser vos cultures.",
            ]),
            _buildGuideSection(context, "7. Personnalisation & Réglages", [
              "Accédez au menu Paramètres via les 3 points situés en haut à droite de l'écran pour :",
              "• Changer de Thème : Basculez entre le Mode Clair et le Mode Sombre pour un meilleur confort visuel la nuit.",
              "• Langue de l'application : Choisissez entre le Français et l'Arabe (Traduction arabe bientôt disponible).",
              "• Gérer les Notifications : Activez ou désactivez les alertes météo et sanitaires selon vos préférences.",
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideSection(
    BuildContext context,
    String title,
    List<String> items,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? const Color(0xFF81C784) : const Color(0xFF1B5E20),
            ),
          ),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: Text(
                item,
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
