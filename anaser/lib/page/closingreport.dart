import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


class ReceiptGenerator {
  const ReceiptGenerator(); // Constructeur constant

  static Future<void> generateReceipt(String ticketNo, String immatriculation, String tarif, String centre ) async {
    final pdf = pw.Document();

    final ByteData bytes = await rootBundle.load('assets/images/anaserlogo.png');
    final Uint8List imageData = bytes.buffer.asUint8List();
    final ByteData byte = await rootBundle.load('assets/images/anaserlogocopie.png');
    final Uint8List imageDat = byte.buffer.asUint8List();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Container(
            padding: pw.EdgeInsets.zero,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Padding(
                    padding: pw.EdgeInsets.only(right: 0),
                    //padding: pw.EdgeInsets.fromLTRB(10, 0, 10, 10),
                    child: pw.Image(
                      pw.MemoryImage(imageData),
                      width: 400,
                      height: 400,
                    ),
                  ),
                ),
                pw.Divider(thickness: 2, color: PdfColors.black),
                pw.SizedBox(height: 5),
                pw.Expanded(
                  child: pw.Table(
                    border: pw.TableBorder(
                      left: pw.BorderSide.none,
                      right: pw.BorderSide.none,
                    ),
                    columnWidths: {
                      0: pw.FlexColumnWidth(0.55),
                      1: pw.FlexColumnWidth(0.45),
                    },
                    children: [
                      pw.TableRow(
                        decoration: pw.BoxDecoration(
                          color: PdfColors.grey300,
                        ),
                        children: [
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              'Nombre Voiture : ',
                              style: pw.TextStyle(
                                //fontWeight: pw.FontWeight.bold,
                                fontSize: 35,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              ticketNo,
                              style: pw.TextStyle(
                                //fontWeight: pw.FontWeight.bold,
                                fontSize: 35,
                              ),
                            ),
                          ),
                        ],
                      ),
                      pw.TableRow(
                        decoration: pw.BoxDecoration(
                          color: PdfColors.grey100,
                        ),
                        children: [
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              'Montant : ',
                              style: pw.TextStyle(fontSize: 35),
                            ),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              immatriculation,
                              style: pw.TextStyle(fontSize: 35),
                            ),
                          ),
                        ],
                      ),
                      pw.TableRow(
                        decoration: pw.BoxDecoration(
                          color: PdfColors.grey100,
                        ),
                        children: [
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              'Utilisateur : ',
                              style: pw.TextStyle(fontSize: 35),
                            ),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              tarif,
                              style: pw.TextStyle(fontSize: 35),
                            ),
                          ),
                        ],
                      ),

                      pw.TableRow(
                        decoration: pw.BoxDecoration(
                          color: PdfColors.grey100,
                        ),
                        children: [
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              'Date : ',
                              style: pw.TextStyle(fontSize: 35),
                            ),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              centre,
                              style: pw.TextStyle(fontSize: 35),
                            ),
                          ),
                        ],
                      ),


                    ],
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Divider(thickness: 2, color: PdfColors.black),
              ],
            ),
          );
        },
      ),
    );

    Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}