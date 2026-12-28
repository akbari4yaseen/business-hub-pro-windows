class Note {
  final int? id;
  final String title;
  final String details;
  final String color;
  final String? createdBy;
  final DateTime? createdAt;

  const Note({
    this.id,
    required this.title,
    required this.details,
    required this.color,
    this.createdBy,
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'details': details,
        'color': color,
        'created_by': createdBy,
      };

  factory Note.fromMap(Map<String, dynamic> map) => Note(
        id: map['id'] as int?,
        title: map['title'] as String,
        details: map['details'] as String,
        color: map['color'] as String,
        createdBy: map['created_by'] as String?,
        createdAt: _parseDate(map['created_at']),
      );

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return DateTime.tryParse(value.toString());
  }
}
