import 'dart:convert';
import 'package:anaser/page/receiptgenerator.dart';
import 'package:anaser/utils/global.colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:pagination_view/pagination_view.dart';
import 'package:anaser/page/widgets/user_data.dart';
import 'package:anaser/page/edit_dialog.dart';
import 'package:intl/intl.dart';
import 'formulaire.view.dart';
import 'helper/handleUnauthorized.dart';

class VisitListView extends StatefulWidget {
  const VisitListView({Key? key}) : super(key: key);

  @override
  State<VisitListView> createState() => _VisitListViewState();
}


class _VisitListViewState extends State<VisitListView> {
  List billsdata = [];
  int currentPage = 0;

  Future<List<dynamic>> fetchData(int startIndex, int endIndex) async {
    String? currentuserName = await UserData.getEmail();
    String? token = await UserData.getAgentToken();

    String uri = 'http://45.8.148.20/api/billsapi/mytickets?currentuser=$currentuserName';
    try {
      var response = await http.get(
        Uri.parse(uri),
        headers: {
          'Accept': 'application/json',
          'Authorization': '$token',
        },
      );

      if (response.statusCode == 401) {
        final data = json.decode(response.body);
        final code = data['code']?.toString() ?? '';
        final message = data['message']?.toString() ?? 'Session expirée';

        if (code == 'TOKEN_INVALID' || code == 'TOKEN_EXPIRED') {
          await handleUnauthorized(message);
          return []; // Stoppe l’exécution ici après redirection
        }
      }

      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = jsonDecode(response.body);

        if (jsonResponse['bills'] is List) {
          List<dynamic> data = jsonResponse['bills'];

          // Sécuriser les index
          if (startIndex < 0) startIndex = 0;
          if (endIndex >= data.length) endIndex = data.length - 1;
          if (startIndex > endIndex) return [];

          return data.sublist(startIndex, endIndex + 1);
        } else {
          // Pas de liste dans bills, retourne liste vide
          return [];
        }
      } else {
        // Autres status, tu peux gérer différemment si besoin
        return [];
      }
    }  catch (e) {
      print('Error: $e');
      return [];
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => FormulaireView()),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text("Mes Données",
              style: TextStyle(color: Colors.white)
          ),
          backgroundColor: GLobalColors.mainColor,
          automaticallyImplyLeading: false,
        ),
        body: PaginationView<dynamic>(

          itemBuilder: (BuildContext context, dynamic record, int index) {
            return Card(
              margin: EdgeInsets.all(8),
              child: ListTile(
                title: Text(
                  record["car_no"],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                subtitle: Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(record["created_at"])),
                  style: TextStyle(
                    color: Colors.black,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        print('Print button pressed for record: ${record["centre"]}');
                        ReceiptGenerator.generateReceipt(
                          context,
                          record["no"].toString(),
                          record["car_no"],
                          record["tarif"].toString() + " CFA",
                          record["centre"].toString(),
                          record,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: GLobalColors.mainColor,
                      ),
                      // child: Text('Imprimer'),
                      child: Icon(Icons.print,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 4), // Add some spacing between buttons

                    ElevatedButton(
                      onPressed: () {
                        EditDialog.showEditDialog(context, record);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent, // Set your desired button color
                      ),
                      child: Icon(
                        Icons.edit,
                        color: Colors.white, // Set the icon color to white
                      ),
                    ),


                  ],
                ),
              ),
            );
          },

          pageFetch: (int pageIndex) async {
            int pageSize = 20; // Number of records per page
            int startIndex = pageIndex * pageSize; // Calculate the start index
            int endIndex = (pageIndex + 1) * pageSize - 1; // Calculate the end index
            List<dynamic> data = await fetchData(startIndex, endIndex);

            if (data.isEmpty) {
            }
            return data;
          },


          onError: (dynamic error) => Center(
            child: Text('Some error occured'),
          ),
          onEmpty: Center(
            child: Text('Vous avez pas de tickets'),
          ),
          bottomLoader: Center(
            child: CircularProgressIndicator(), // Center the bottom loader
          ),
          initialLoader: Center(
            child: CircularProgressIndicator(), // Center the initial loader
          ),
          padding: EdgeInsets.all(16),
        ),
      ),
    );
  }
}
