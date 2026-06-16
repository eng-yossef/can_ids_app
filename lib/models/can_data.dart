class CanData {
  final double timestamp;
  final String canId;
  final String prediction;
  final double confidence;
  final List<dynamic> rawData;

  CanData({
    required this.timestamp,
    required this.canId,
    required this.prediction,
    required this.confidence,
    required this.rawData,
  });

  factory CanData.fromJson(Map<String, dynamic> json) {
  return CanData(
    timestamp: (json['timestamp'] ?? 0).toDouble(),
    canId: json['can_id']?.toString() ?? '',
    prediction: json['prediction'] ?? '',
    confidence: (json['confidence'] ?? 0).toDouble(),
    rawData: json['raw_data'] ?? [],
  );
}
}