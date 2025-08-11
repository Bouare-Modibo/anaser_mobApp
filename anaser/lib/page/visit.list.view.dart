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

class VisitListView extends StatefulWidget {
  const VisitListView({Key? key}) : super(key: key);

  @override
  State<VisitListView> createState() => _VisitListViewState();
}


class _VisitListViewState extends State<VisitListView> {
  List billsdata = [];
  int currentPage = 0;

  Future<List<dynamic>> fetchData(int startIndex, int endIndex) async {
    String? currentuserName = await UserData.getUsername();

    String uri = 'http://anaser-cloud.net/api/billsapi/mytickets?currentuser=$currentuserName';
    try {
      var response = await http.get(Uri.parse(uri));

      Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      List<dynamic> data = jsonResponse['bills'] ?? [];

      int length = data.length;
      if (endIndex >= length) {
        endIndex = length - 1;
      }
      return data.sublist(startIndex, endIndex + 1);
    } catch (e) {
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
                          record["id"].toString(),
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
