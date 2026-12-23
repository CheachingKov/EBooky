import 'package:flutter/material.dart';

class AppHeader extends StatelessWidget {
  final double fontSize;

  const AppHeader({super.key, this.fontSize = 18});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'eBooky',
            style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800),
          ),
        ),
        const Icon(Icons.notifications_none, size: 21),
        const SizedBox(width: 12),
        const CircleAvatar(
          radius: 15,
          backgroundColor: Color(0xFFE9ECF4),
          child: Icon(Icons.person, size: 18, color: Color(0xFF7B8090)),
        ),
      ],
    );
  }
}
