import 'package:flutter/material.dart';

final filledIconButtonStyle = ButtonStyle(
    elevation: WidgetStateProperty.all(6),
    minimumSize: WidgetStateProperty.resolveWith((child) => const Size(40, 40)),
    backgroundColor: WidgetStateProperty.all(Colors.white));
