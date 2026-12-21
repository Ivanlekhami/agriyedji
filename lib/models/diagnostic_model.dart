import 'package:hive/hive.dart';

part 'diagnostic_model.g.dart';

@HiveType(typeId: 0)
class DiagnosticRecord extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String date;

  @HiveField(2)
  final String imagePath;

  @HiveField(3)
  final String aiResult;

  @HiveField(4)
  final String cultureName;

  DiagnosticRecord({
    required this.id,
    required this.date,
    required this.imagePath,
    required this.aiResult,
    this.cultureName = "Inconnue",
  });
}
