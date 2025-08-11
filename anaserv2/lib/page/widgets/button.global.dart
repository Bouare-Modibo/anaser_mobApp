import 'dart:convert';

import 'package:anaser/page/formulaire.view.dart';
import 'package:anaser/utils/global.colors.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:anaser/page/widgets/user_data.dart';

class ButtonGlobal extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;

  const ButtonGlobal({
    required this.emailController,
    required this.passwordController,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        print('Login');

        String username = emailController.text; // Get the username from the email text field
        String password = passwordController.text; // Get the password from the password text field

        if (username.isEmpty || password.isEmpty) {
          // If either the email or password is empty, show an error toast and return
          Fluttertoast.showToast(
            msg: 'Veuillez remplir tous les champs.',
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.TOP,
            timeInSecForIosWeb: 5,
            backgroundColor: Colors.red,
            textColor: Colors.white,
          );
          return;
        }

        try {
          var url = 'http://45.8.148.20/api/billsapi/verifylogin'; // Replace with your server URL

          var response = await http.post(
              Uri.parse(url), body: {
                'email': emailController.text,
                'pass': passwordController.text,
          });

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            if (data['status'] == 'success') {
              print('Login successful');
              String token = data['token'];
              await UserData.storeUserData(token, emailController.text);

              // Debug check
              String? storedEmail = await UserData.getEmail();
              String? storedToken = await UserData.getAgentToken();
              print('Stored Email: $storedEmail');
              print('Stored Token: $storedToken');

              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => FormulaireView(),
                ),
              );

              passwordController.clear();
            }
          } else if(response.statusCode == 401) {
            final data = jsonDecode(response.body);
            if (data['status'] == 'error') {
              Fluttertoast.showToast(
                msg: 'Email ou mot de passe incorrect',
                toastLength: Toast.LENGTH_LONG,
                gravity: ToastGravity.TOP,
                timeInSecForIosWeb: 50,
                backgroundColor: Colors.red,
                textColor: Colors.white,
              );
            }
            passwordController.clear();
          } else {
            print('Server error: ${response.statusCode}');
          }

        }catch (e) {
          print('Error: $e');
        }
      },
      child: Container(
        alignment: Alignment.center,
        height: 50,
        decoration: BoxDecoration(
          color: GLobalColors.mainColor,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
            ),
          ],
        ),
        child: const Text(
          'Connexion',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
