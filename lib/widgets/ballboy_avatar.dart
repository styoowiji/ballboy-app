import 'package:flutter/material.dart';

import '../utils/formatters.dart';

class BallboyAvatar extends StatelessWidget {
  final String name;
  final double radius;
  final bool aktif;

  const BallboyAvatar({
    super.key,
    required this.name,
    this.radius = 26,
    this.aktif = true,
  });

  static const List<Color> _palette = [
    Color(0xFF15803D),
    Color(0xFF0F766E),
    Color(0xFF0369A1),
    Color(0xFF4338CA),
    Color(0xFFB45309),
    Color(0xFFBE123C),
  ];

  @override
  Widget build(BuildContext context) {
    final color = aktif
        ? _palette[name.trim().hashCode.abs() % _palette.length]
        : Colors.grey.shade500;

    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withValues(alpha: 0.14),
      child: Text(
        AppFormatters.initials(name),
        style: TextStyle(
          color: color,
          fontSize: radius * 0.68,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
