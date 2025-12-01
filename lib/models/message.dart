class Message {
  final String sender; // 'user' or 'assistant'
  final String text;
  final DateTime timestamp;

  Message({required this.sender, required this.text, DateTime? timestamp})
      : this.timestamp = timestamp ?? DateTime.now();
}
