import 'dart:convert';
import 'package:anaser/page/receiptgenerator.dart';
import 'package:anaser/page/widgets/text.form.global.dart';
import 'package:anaser/utils/global.colors.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:anaser/page/widgets/user_data.dart';


class AddVisitView extends StatefulWidget {
  const AddVisitView({super.key});

  @override
  State<AddVisitView> createState() => _AddVisitViewState();
}

class _AddVisitViewState extends State<AddVisitView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController immatriculController = TextEditingController();
  final TextEditingController prixController = TextEditingController();
  String current_ticketNo = '';
  String current_immatriculation = '';
  String current_tarif = '';
  String current_type = '';
  bool useDefaultPrice = true;
  String useDefaultType = 'VL';

  Future<Map<String, dynamic>> fetchRecordDetails(String currentuser) async {
    final url = 'http://anaser-cloud.net/api/billsapi/getAgentLastRecord';
    final response = await http.get(Uri.parse('$url?currentuser=$currentuser'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = json.decode(response.body);
      return responseData['lastBill'];
    } else {
      throw Exception('Failed to fetch record details');
    }
  }

  void _showLoadingIndicator(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Future<void> _onSubmit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      current_immatriculation = immatriculController.text.trim();
      immatriculController.clear();
      try {
        String? userName = await UserData.getUsername();
        var url = 'http://anaser-cloud.net/api/billsapi/storeticket';
        var response = await http.post(
          Uri.parse(url),
          body: {
            'car': current_immatriculation,
            'tarif': '2500',
            'vtype': useDefaultType,
            'agentmail': userName,
          },
        );

        if (response.statusCode == 200) {
          Fluttertoast.showToast(
            msg: 'Données enregistrées avec succès!',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.green,
            textColor: Colors.white,
          );

          final responseData = json.decode(response.body); // Parse the JSON
          final carDetails = responseData['car'];
          _showSuccessDialog(context, carDetails);

        } else if (response.statusCode == 409) {
          Fluttertoast.showToast(
            msg: 'Voiture déjà ajoutée',
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.TOP,
            backgroundColor: Colors.red,
            textColor: Colors.white,
          );
        } else {
          Fluttertoast.showToast(
            msg: 'Failed to save form data. Status: ${response.statusCode}',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.red,
            textColor: Colors.white,
          );
        }
      } catch (e) {
        print('Error: $e');
        Fluttertoast.showToast(
          msg: 'Une erreur est survenue. $e',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    }
  }

  void _showSuccessDialog(BuildContext context, Map<String, dynamic> fetchedRecord) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Véhicule enregistré avec succès",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Colors.blue,
            ),
          ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Divider(thickness: 2, color: Colors.grey[700]),
              SizedBox(height: 10),
              Text("Ticket Number: A23/${fetchedRecord["id"]}",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(height: 10),
              Text("Immatriculation: ${fetchedRecord["car_no"]}"),
              SizedBox(height: 5),
              Text("Tarif: ${fetchedRecord["tarif"]} CFA"),
              // SizedBox(height: 5),
              // Text("Centre: ${fetchedRecord["centre"]}"),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all<Color>(const Color(0xFF1E3190)),
              ),
              onPressed: () async {
                try {
                  _showLoadingIndicator(context); // Show loading indicator
                  String? userName = await UserData.getUsername();
                  if (userName == null) throw Exception("Username not found");
                  var fetchedRecord = await fetchRecordDetails(userName);
                  Navigator.pop(context); // Close loading indicator

                  ReceiptGenerator.generateReceipt(
                    context,
                    fetchedRecord["id"].toString(),
                    fetchedRecord["car_no"],
                    "${fetchedRecord["tarif"]} CFA",
                    fetchedRecord["centre"].toString(),
                    fetchedRecord,
                  );
                } catch (e) {
                  Navigator.pop(context); // Ensure loading indicator is dismissed
                  Fluttertoast.showToast(
                    msg: "Error: ${e.toString()}",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                    backgroundColor: Colors.red,
                    textColor: Colors.white,
                  );
                }
              },

              child: Text(
                'Imprimer',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],

          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Form(
              key: _formKey,
              child: Column(

                children: [
                  Container(
                    alignment: Alignment.center,

                    child: Image.asset("assets/images/anaserlogo.png"),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Ajoutez un nouveau vehicule',

                    style: TextStyle(
                      color: GLobalColors.textColor,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,

                    ),
                  ),
                  const SizedBox(height: 30),

                  TextFormGlobal(
                      controller: immatriculController,
                      text: 'Immatriculation',
                      obscure: false,
                      textInputType: TextInputType.text
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Text(
                        'Type de Véhicule',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                    ],
                  ),

                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Transform.scale(
                        scale: 2.0,
                        child: Radio(
                          value: 'VL',
                          groupValue: useDefaultType,
                          onChanged: (value) {
                            setState(() {
                              useDefaultType = value as String;
                              print('Selected: $useDefaultType');
                            });
                          },
                        ),
                      ),
                      Text(
                        'VL    ',
                        style: TextStyle(
                          color: GLobalColors.textColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      Transform.scale(
                        scale: 2.0,
                        child: Radio(
                          value: 'TP',
                          groupValue: useDefaultType,
                          onChanged: (value) {
                            setState(() {
                              useDefaultType = value as String;
                              print('Selected: $useDefaultType');
                            });
                          },
                        ),
                      ),
                      Text(
                        'TP',
                        style: TextStyle(
                          color: GLobalColors.textColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      Transform.scale(
                        scale: 2.0,
                        child: Radio(
                          value: 'PL',
                          groupValue: useDefaultType,
                          onChanged: (value) {
                            setState(() {
                              useDefaultType = value as String;
                              print('Selected: $useDefaultType');
                            });
                          },
                        ),
                      ),
                      Text(
                        'PL    ',
                        style: TextStyle(
                          color: GLobalColors.textColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text(
                        'Tarif',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Transform.scale(
                        scale: 2.0,
                        child: Radio(
                          value: true,
                          groupValue: useDefaultPrice,
                          onChanged: (value) {
                            setState(() {
                              useDefaultPrice = value!;
                            });
                          },
                        ),
                      ),
                      Text('Tarif Standard: 2500',
                        style: TextStyle(
                          color: GLobalColors.textColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w500,

                        ),
                      ),
                    ],
                  ),
                  // const SizedBox(height: 20),

                  // Row(
                  //   children: [
                  //     Transform.scale(
                  //       scale: 2.0, // Ajustez cette valeur pour changer la taille du bouton radio
                  //       child: Radio(
                  //         value: false,
                  //         groupValue: useDefaultPrice,
                  //         onChanged: (value) {
                  //           setState(() {
                  //             useDefaultPrice = value!;
                  //           });
                  //         },
                  //       ),
                  //     ),
                  //     Text('Tarif sur mesure: ',
                  //       style: TextStyle(
                  //         color: GLobalColors.textColor,
                  //         fontSize: 20,
                  //         fontWeight: FontWeight.w500,
                  //
                  //       ),
                  //
                  //     ),
                  //     Expanded(
                  //       child: TextFormField(
                  //         controller: prixController,
                  //         keyboardType: TextInputType.number,
                  //         enabled: !useDefaultPrice,
                  //         decoration: InputDecoration(
                  //           hintText: 'Entrer montant',
                  //         ),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  const SizedBox(height: 50),

                  InkWell(
                    onTap: _onSubmit,
                    child: Container(
                      alignment: Alignment.center,
                      width: double.infinity,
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
                      child: const Text('Valider',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}