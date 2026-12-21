class RadioEpisode {
  final String title;
  final String host; // Le présentateur
  final String language;
  final String duration;
  final String audioUrl; // Chemin dans les assets
  final String date;

  RadioEpisode({
    required this.title,
    required this.host,
    required this.language,
    required this.duration,
    required this.audioUrl,
    required this.date,
  });
}
