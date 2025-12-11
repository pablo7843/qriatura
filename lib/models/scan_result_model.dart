class ScanResultModel {
  final int id;
  final String content;
  final String contentType;
  final DateTime createdAt;
  final String riskLevel;

  ScanResultModel({
    required this.id,
    required this.content,
    required this.contentType,
    required this.createdAt,
    required this.riskLevel,
  });

  // Constructor para crear el modelo desde la respuesta de Supabase
  factory ScanResultModel.fromJson(Map<String, dynamic> json) {
    return ScanResultModel(
      id: json['id'] as int,
      content: json['scanned_content'] as String,
      contentType: json['content_type'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      riskLevel: json['risk_level'] as String,
    );
  }
}