import 'package:anaser/utils/global.colors.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:anaser/page/widgets/user_data.dart';
import 'package:anaser/page/closingreport.dart';
import 'package:shimmer/shimmer.dart';
import 'helper/handleUnauthorized.dart';


Future<Map<String, dynamic>> fetchCloseData(BuildContext context) async {
  String? currentuserName = await UserData.getEmail();
  String? token = await UserData.getAgentToken();
  print('currentuserName: $currentuserName');

  final url = 'http://45.8.148.20/api/billsapi/getCloseData'; // Replace with your API endpoint

  final response = await http.get(Uri.parse('$url?currentuser=$currentuserName'),
    headers: {
      'Accept': 'application/json',
      'Authorization': '$token',
    },
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> responseData = json.decode(response.body);
    return responseData; // Assuming responseData contains the record details
  }else if (response.statusCode == 401) {
    final data = json.decode(response.body);
    final code = data['code']?.toString() ?? '';
    final message = data['message']?.toString() ?? 'Session expirée';

    if (code == 'TOKEN_INVALID' || code == 'TOKEN_EXPIRED') {
      await handleUnauthorized(message);
      throw Exception('Session expirée');
    }
    throw Exception('Session expirée');
  } else {
    throw Exception('Failed to fetch record details');
  }
}



class DayCheckout extends StatelessWidget {
  DayCheckout({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: fetchCloseData(context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Use shimmer effect here
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Scaffold(
              appBar: AppBar(
                title: Text("Clôture de caisse",
                    style: TextStyle(color: Colors.white)
                ),
                backgroundColor: GLobalColors.mainColor,
              ),
              body: SingleChildScrollView(
                child: SafeArea(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        Container(
                          width: 150, // Set a fixed width for the shimmer effect
                          height: 20, // Set a fixed height for the shimmer effect
                          color: Colors.white,
                        ),
                        const SizedBox(height: 50),
                        // You can adjust the shimmer dimensions and style here
                        Container(
                          width: double.infinity,
                          height: 300, // Set the desired height for the shimmer
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              bottomNavigationBar: Container(
                height: 50,
                color: Colors.white,
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Developed by NEWTEC MALI',
                      style: TextStyle(color: GLobalColors.mainColor),
                    ),
                  ],
                ),
              ),
            ),
          );
        } else if (snapshot.hasError) {
          return Scaffold(body: Center(child: Text('Error: ${snapshot.error}')));
        } else {
          return Scaffold(
            appBar: AppBar(
              title: Text("Clôture de caisse"),
              backgroundColor: GLobalColors.mainColor,
            ),
            body: SingleChildScrollView(
              child: SafeArea(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      Text(
                        'Vous allez clôturer les transactions et de consolider les informations financières de cette journée.',
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 50),
                      // You can pass the fetched data to a widget here
                      TableInfo(data: snapshot.data!),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: Container(
              height: 50,
              color: Colors.white,
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Developed by NEWTEC MALI',
                    style: TextStyle(color: GLobalColors.mainColor),
                  ),
                ],
              ),
            ),
          );
        }
      },
    );
  }
}


class TableInfo extends StatelessWidget {
  final Map<String, dynamic> data;

  TableInfo({required this.data});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Table(
              columnWidths: const {
                0: FixedColumnWidth(150),
                1: FixedColumnWidth(200),
              },
              children: [
                TableRow(
                  children: [
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          'Nombre Voiture:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ),
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          data["userBillCount"].toString(),
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          'Montant:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ),
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          data["userTotalTariff"].toString(),
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),

                TableRow(
                  children: [
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          'Utilisateur:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ),
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          data["userself"],
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),

                TableRow(
                  children: [
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          'Date:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ),
                    TableCell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          data["date"],
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 20), // Add spacing between table and button
            ElevatedButton(
              onPressed: () {
                ReceiptGenerator.generateReceipt(
                  data["userBillCount"].toString(),
                  data["userTotalTariff"].toString() + " CFA",
                  data["userself"].toString(),
                  data["date"].toString(),
                );
              },
              child: Text(
                'Imprimer',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                primary: Colors.blue, // Change button color
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}