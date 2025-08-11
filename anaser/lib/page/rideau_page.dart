import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RideauPage extends StatelessWidget {
  final Function onLogout;

  RideauPage({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Container(
        color: Colors.black.withOpacity(0.6),
      ),
    );
  }
}
