import 'dart:convert';

import 'package:anaser/page/daycheckout.dart';
import 'package:anaser/page/login.view.dart';
import 'package:anaser/page/visit.list.view.dart';
import 'package:flutter/material.dart';
import 'add.visit.view.dart';
import 'package:anaser/page/widgets/user_data.dart';
import 'package:http/http.dart' as http;

import 'helper/handleUnauthorized.dart';



class FormulaireView extends StatefulWidget {
  const FormulaireView({Key? key}) : super(key: key);

  @override
  _FormulaireViewState createState() => _FormulaireViewState();
}

class _FormulaireViewState extends State<FormulaireView> {
  int _currentIndex = 0;
  String? currentuserName;


  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  setCurrentIndex(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _loadUserName() async {
    final username = await UserData.getEmail();
    setState(() {
      currentuserName = username;
    });
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: [
        const AddVisitView(),
        const VisitListView(),
      ][_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 2) {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text('Options'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person), // User icon
                          SizedBox(width: 10),
                          Text(
                            '${currentuserName}', // Replace with the actual username
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10), // Add spacing between user info and options
                      ListTile(
                        title: Text(
                          'Fermer Caisse',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.blue, // Change the text color as needed
                          ),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            PageRouteBuilder(
                              pageBuilder: (_, __, ___) => DayCheckout(),
                            ),
                          );
                        },
                        tileColor: Colors.grey[300], // Change the background color of the button
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4), // Add rounded corners to the button
                          side: BorderSide(color: Colors.blue), // Add a border to the button
                        ),
                      ),
                      SizedBox(height: 6),
                      ListTile(
                        leading: Icon(Icons.logout), // Add an icon on the left side of the ListTile
                        title: Text(
                          'Déconnexion',
                          style: TextStyle(
                            color: Colors.red, // Set the text color to red
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        tileColor: Colors.grey[200], // Set the background color of the ListTile
                        trailing: Icon(Icons.arrow_forward),
                        onTap: () async {
                          final token = await UserData.getAgentToken();

                          if (token != null && token.isNotEmpty) {
                            try {
                              final response = await http.post(
                                Uri.parse('http://45.8.148.20/api/billsapi/logout'), // Replace with your URL
                                headers: {
                                  'Authorization': token, // Or 'Bearer $token' if using Bearer format
                                  'Accept': 'application/json',
                                },
                              );

                              if (response.statusCode == 200) {
                                print('Backend logout success: ${response.body}');
                                await UserData.clearUserData();
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (context) => LoginView()),
                                );
                              }else if (response.statusCode == 401) {
                                final data = json.decode(response.body);
                                final code = data['code']?.toString() ?? '';
                                final message = data['message']?.toString() ?? 'Session expirée';

                                if (code == 'TOKEN_INVALID' || code == 'TOKEN_EXPIRED') {
                                  await handleUnauthorized(message);
                                }
                              } else {
                                print('Backend logout failed: ${response.statusCode} - ${response.body}');
                              }
                            } catch (e) {
                              print('Logout error: $e');
                            }
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            );

          } else {
            setCurrentIndex(index);
          }
        },
        selectedItemColor: Colors.green,
        unselectedItemColor: Color(0xFF595959),
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home, size: 40), // Adjust the size as needed
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list, size: 40), // Bigger size for the middle icon
            label: 'Liste',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.perm_identity_rounded, size: 40), // Adjust the size as needed
            label: 'Compte',
          ),
        ],
      ),
    );
  }
}