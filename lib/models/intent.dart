class IntentResult {
  final String intent;
  final Map<String, dynamic>? entities;

  IntentResult({
    required this.intent,
    this.entities,
  });

  factory IntentResult.fromJson(Map<String, dynamic> json) {
    return IntentResult(
      intent: json['intent'],
      entities: json['entities'] ?? {},
    );
  }
}
