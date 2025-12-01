class PersonalityEngine {
  static Map<String, Map<String,String>> personas = {
    'friendly': {'tone': 'upbeat, warm', 'style': 'casual'},
    'professional': {'tone': 'formal', 'style': 'concise'},
    'sarcastic': {'tone': 'dry humor', 'style': 'playful'}
  };

  static String wrapPrompt(String personaKey, String userMessage) {
    final p = personas[personaKey] ?? personas['friendly']!;
    return 'Tone: \${p['tone']}\nStyle: \${p['style']}\nUser: \$userMessage\nAssistant:';
  }
}
