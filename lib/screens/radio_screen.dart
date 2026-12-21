import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../data/radio_data.dart';
import '../models/radio_model.dart';
import 'dart:async';
import 'dart:io';

class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  final AudioPlayer _player = AudioPlayer();
  String? _currentlyPlayingTitle;
  bool _isLive = false;
  bool _isLoading = false;

  // Flux BBC Afrique : Ultra compatible avec les lecteurs mobiles Android/Audioplayers
  final String _liveStreamUrl =
      "https://stream.live.vc.bbcmedia.co.uk/bbc_afrique_radio";

  // Flux RFI Monde : 100% en Français, ultra-stable et optimisé pour le mobile
  //final String _liveStreamUrl = "https://icecast.radiofrance.fr/rfimonde-96k.mp3"; erreur

  @override
  void initState() {
    super.initState();
    // Recommandé pour éviter les latences de streaming en direct
    _player.setReleaseMode(ReleaseMode.stop);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // Fonction pour jouer le Direct
  Future<void> _toggleLive() async {
    try {
      if (_isLive) {
        await _player.stop();
        setState(() {
          _isLive = false;
          _currentlyPlayingTitle = null;
        });
      } else {
        setState(() {
          _isLoading = true;
          _currentlyPlayingTitle = null;
        });

        // Si une émission en Replay tournait, on l'arrête
        await _player.stop();

        // Lecture du flux d'audiostreaming en direct
        //await _player.play(UrlSource(_liveStreamUrl));
        await Future.wait([
          _player.play(UrlSource(_liveStreamUrl)),
          Future.delayed(const Duration(seconds: 8)),
        ]);

        setState(() {
          _isLive = true;
          _isLoading = false;
          _currentlyPlayingTitle = "DIRECT - Radio AgriYedji";
        });
      }
    } on SocketException catch (_) {
      _showErrorSnackBar(
        context,
        "Aucune connexion Internet. Vérifiez votre réseau.",
      );
    } on TimeoutException catch (_) {
      _showErrorSnackBar(
        context,
        "La connexion est trop lente. Veuillez réessayer.",
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isLive = false;
      });
      if (mounted) {
        _showErrorSnackBar(context, "Erreur de connexion au flux direct ($e)");
      }
    }
  }

  // Fonction pour jouer les fichiers Replay
  Future<void> _playEpisode(RadioEpisode episode) async {
    try {
      if (_currentlyPlayingTitle == episode.title) {
        await _player.stop();
        setState(() => _currentlyPlayingTitle = null);
      } else {
        setState(() => _isLoading = true);

        if (_isLive) {
          await _player.stop();
          setState(() => _isLive = false);
        }

        // Lecture du fichier audio local depuis les assets
        await _player.play(AssetSource(episode.audioUrl));
        setState(() {
          _currentlyPlayingTitle = episode.title;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Erreur lors de la lecture du fichier audio."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Radio AgriYedji"),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // 1. SECTION LIVE (DIRECT)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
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
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.radio, color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          "RADIO EN DIRECT",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? Colors.grey[300]
                                : Colors.grey.shade800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                    if (_isLive)
                      const Text(
                        "• EN LIGNE",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: _isLoading ? null : _toggleLive,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(
                        color: isDark
                            ? Colors.grey.shade700
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: _isLive
                              ? Colors.red
                              : (isDark
                                    ? const Color(0xFF2E7D32)
                                    : const Color(0xFF1B5E20)),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 30,
                                  height: 30,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  _isLive ? Icons.stop : Icons.play_arrow,
                                  color: Colors.white,
                                  size: 35,
                                ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "ÉMISSION EN DIRECT",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              Text(
                                _isLoading
                                    ? "Ouverture du flux..."
                                    : "BBC Afrique en temps réel",
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. SECTION REPLAY (LISTE DES FICHIERS)
          Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "REPLAY (Émissions agricoles archivées)",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? const Color(0xFF81C784)
                      : const Color(0xFF1B5E20),
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              itemCount: tchadRadioData.length,
              itemBuilder: (context, index) {
                final episode = tchadRadioData[index];
                final bool isPlaying = _currentlyPlayingTitle == episode.title;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 0,
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(
                      color: isDark
                          ? Colors.grey.shade800
                          : Colors.grey.shade200,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      backgroundColor: isPlaying
                          ? const Color(0xFFE6AD12)
                          : (isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade100),
                      child: Icon(
                        isPlaying ? Icons.stop : Icons.play_arrow,
                        color: isPlaying
                            ? Colors.white
                            : (isDark
                                  ? const Color(0xFF81C784)
                                  : const Color(0xFF1B5E20)),
                      ),
                    ),
                    title: Text(
                      episode.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    subtitle: Text(
                      "Par ${episode.host} • ${episode.language}\n${episode.date}",
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                    trailing: Text(
                      episode.duration,
                      style: TextStyle(
                        color: isDark ? Colors.grey[500] : Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    onTap: () => _playEpisode(episode),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
