class FAQ {
  final String date;
  final String location;
  final String question;
  final String answer;
  final String category;

  FAQ({
    required this.date,
    required this.location,
    required this.question,
    required this.answer,
    this.category = "Général",
  });
}
