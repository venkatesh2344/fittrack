class WeightEntry {
  final DateTime date;
  final double weight;
  String? note; // 📝 optional note for each entry

  WeightEntry({
    required this.date,
    required this.weight,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'weight': weight,
        'note': note,
      };

  factory WeightEntry.fromJson(Map<String, dynamic> json) => WeightEntry(
        date: DateTime.parse(json['date']),
        weight: (json['weight'] as num).toDouble(),
        note: json['note'] as String?,
      );
}
