import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import '../widgets/user_data.dart'; // ta classe UserData

Future<void> handleUnauthorized(String message) async {
  // Afficher un toast avec le message du serveur
  Fluttertoast.showToast(
    msg: message,
    toastLength: Toast.LENGTH_LONG,
    gravity: ToastGravity.TOP,
    backgroundColor: Colors.red,
    textColor: Colors.white,
  );

  // Supprimer les données utilisateur
  await UserData.clearUserData();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Get.offAllNamed('/login');
  });
}
