class GastosModel {
  final int? id;
  final String title;
  final String type;
  final double monto;
  final String description;
  final DateTime updatedAt;
  final bool pendingSync;

  const GastosModel({
    this.id,
    required this.title,
    required this.type,
    required this.monto,
    required this.description,
    required this.updatedAt,
    required this.pendingSync,
  });

  GastosModel copyWith({
    int? id,
    String? title,
    String? type,
    double? monto,
    String? description,
    DateTime? updatedAt,
    bool? pendingSync,
  }) {
    return GastosModel(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      monto: monto ?? this.monto,
      description: description ?? this.description,
      updatedAt: updatedAt ?? this.updatedAt,
      pendingSync: pendingSync ?? this.pendingSync,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'type': type,
      'monto': monto,
      'description': description,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory GastosModel.fromFirestore(
    Map<String, dynamic> map, {
    required int id,
  }) {
    return GastosModel(
      id: id,
      title: map['title'] as String? ?? '',
      type: map['type'] as String? ?? '',
      monto: (map['monto'] as num?)?.toDouble() ?? 0.0,
      description: map['description'] as String? ?? '',
      updatedAt:
          DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      pendingSync: map['pendingSync'] as bool? ?? false,
    );
  }
}
