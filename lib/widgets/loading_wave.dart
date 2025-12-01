import 'package:flutter/material.dart';

class LoadingWave extends StatelessWidget {
  const LoadingWave({Key? key}): super(key: key);

  @override
  Widget build(BuildContext context) {
    return const SizedBox(height: 40, child: Center(child: CircularProgressIndicator()));
  }
}
