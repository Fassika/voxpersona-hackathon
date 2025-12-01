import 'package:flutter/material.dart';

class PersonaAvatar extends StatelessWidget {
  final String persona;
  const PersonaAvatar({required this.persona, Key? key}): super(key: key);

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(child: Text(persona[0].toUpperCase()));
  }
}
