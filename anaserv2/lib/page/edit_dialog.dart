import 'dart:convert';

import 'package:anaser/page/widgets/user_data.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:anaser/page/visit.list.view.dart';
import 'package:anaser/page/widgets/user_data.dart';

import 'helper/handleUnauthorized.dart';

class EditDialog {
  static showEditDialog(BuildContext context, dynamic record) {
    TextEditingController carNumberController = TextEditingController(text: record["car_no"]);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Modifier l\'Immatriculation'),
          content: Container(
            width: MediaQuery.of(context).size.width * 0.8,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Immatriculation actuelle: ${record["car_no"]}'),
                SizedBox(height: 16),
                TextField(
                  controller: carNumberController,
                  decoration: InputDecoration(
                    labelText: 'Nouvelle Immatriculation',
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () async {
                String newCarNo = carNumberController.text;
                print('Immatriculation actuelle: ${record["car_no"]}, Nouvelle Immatriculation: $newCarNo');

                try {
                  String? token = await UserData.getAgentToken();
                  final response = await http.post(
                    Uri.parse('http://45.8.148.20/api/billsapi/updatemyinsertedticket/${record["id"]}'),
                    headers: {
                      'Accept': 'application/json',
                      'Authorization': '$token',
                    },
                    body: {'car': newCarNo},
                  );

                  if (response.statusCode == 200) {
                    Fluttertoast.showToast(
                      msg: 'Ticket mis à jour avec succès!',
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.CENTER,
                      timeInSecForIosWeb: 30,
                      backgroundColor: Colors.green,
                      textColor: Colors.white,
                    );
                  }else if (response.statusCode == 401) {
                    final data = json.decode(response.body);
                    final code = data['code']?.toString() ?? '';
                    final message = data['message']?.toString() ?? 'Session expirée';

                    if (code == 'TOKEN_INVALID' || code == 'TOKEN_EXPIRED') {
                      await handleUnauthorized(message);
                    }
                  } else {
                    Fluttertoast.showToast(
                      msg: 'Une erreur s\'est produite lors de la mise à jour',
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.CENTER,
                      timeInSecForIosWeb: 50,
                      backgroundColor: Colors.red,
                      textColor: Colors.white,
                    );
                    print('API call failed with status code: ${response.statusCode}');
                  }
                } catch (e) {
                  Fluttertoast.showToast(
                    msg: 'Une erreur s\'est produite lors de la mise à jour',
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.CENTER,
                    timeInSecForIosWeb: 50,
                    backgroundColor: Colors.red,
                    textColor: Colors.white,
                  );
                  print('Error during API call: $e');
                }
                Navigator.pop(context); // Close the dialog
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => VisitListView()),
                );
              },
              child: Text('Enregistrer'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close the dialog
              },
              child: Text('Annuler'),
            ),
          ],
        );
      },
    );
  }
}
