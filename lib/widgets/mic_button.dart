import 'package:flutter/material.dart';

class MicButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isRecording;

  const MicButton({
    required this.onPressed,
    required this.isRecording,
    Key? key
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'mic_btn',
      backgroundColor: isRecording ? Colors.red : Colors.blue,
      onPressed: onPressed,
      child: Icon(isRecording ? Icons.stop : Icons.mic),
    );
  }
}
