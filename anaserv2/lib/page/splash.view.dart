import 'dart:async';

import 'package:anaser/page/login.view.dart';
import 'package:anaser/utils/global.colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashView extends StatelessWidget {
  const SplashView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    _navigateToLogin();
    return Scaffold(
      backgroundColor: GLobalColors.splashColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("assets/images/anaserlogo.png"),
            const Text(
              'Logo',
              style: TextStyle(
                color: Colors.white,
                fontSize: 35,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToLogin() {
    Timer(const Duration(seconds: 1), () {
      //Get.to(LoginView());
        Get.to(() => LoginView());
    });
  }
}
