class Trip {
  Trip({
    required this.id,
    required this.countryCode,
    required this.start,
    required this.end,
    this.notes = '',
  });

  final String id;
  final String countryCode;
  final DateTime start;
  final DateTime end;
  final String notes;

  /// Objet → Map (pour sauvegarder en JSON)
  Map<String, dynamic> toJson() => {
        'id': id,
        'countryCode': countryCode,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'notes': notes,
      };

  /// Map → Objet (pour relire la sauvegarde)
  factory Trip.fromJson(Map<String, dynamic> j) => Trip(
        id: j['id'] as String,
        countryCode: j['countryCode'] as String,
        start: DateTime.parse(j['start'] as String),
        end: DateTime.parse(j['end'] as String),
        notes: j['notes'] as String? ?? '',
      );

  /// "12/03/2027 → 20/03/2027"
  String get period => '${formatDate(start)} → ${formatDate(end)}';

  static String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';
}