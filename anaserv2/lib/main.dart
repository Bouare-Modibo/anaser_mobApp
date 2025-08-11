import 'package:anaser/page/formulaire.view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:anaser/page/splash.view.dart';
import 'package:anaser/page/login.view.dart';

void main() {
  runApp(App());
}

class App extends StatelessWidget {
  const App({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashView(),
      getPages: [
        GetPage(name: '/login', page: () => LoginView()),
        GetPage(name: '/home', page: () => FormulaireView()),
        // add other pages here
      ],
    );
  }
}

