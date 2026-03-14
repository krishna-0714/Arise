class SymbolModel {
  final String id;
  final String label;
  final String category;
  final String? roomId;
  final String? imageUrl;
  final int usageCount;

  const SymbolModel({
    required this.id,
    required this.label,
    required this.category,
    this.roomId,
    this.imageUrl,
    this.usageCount = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'category': category,
      'roomId': roomId,
      'imageUrl': imageUrl,
      'usageCount': usageCount,
    };
  }

  factory SymbolModel.fromJson(Map<String, dynamic> json) {
    return SymbolModel(
      id: json['id'] as String,
      label: json['label'] as String,
      category: (json['category'] as String?) ?? 'general',
      roomId: (json['roomId'] ?? json['room_id']) as String?,
      imageUrl: json['imageUrl'] as String?,
      usageCount: json['usageCount'] as int? ?? 0,
    );
  }
}
