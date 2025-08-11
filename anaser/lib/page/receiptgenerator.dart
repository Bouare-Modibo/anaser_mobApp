import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


class ReceiptGenerator {
  const ReceiptGenerator(); // Constructeur constant

  static Future<void> generateReceipt(BuildContext context, String ticketNo, String immatriculation, String tarif, String centre ,dynamic record) async {

    final pdfPageFormat = PdfPageFormat(800, 1400);
    final pdf = pw.Document();


    final ByteData bytes = await rootBundle.load('assets/images/anaserlogo.png');
    final Uint8List imageData = bytes.buffer.asUint8List();
    final ByteData byte = await rootBundle.load('assets/images/anaserlogocopie.png');
    final Uint8List imageDat = byte.buffer.asUint8List();
// Define a default value to concatenate.
    String defaultValue = "A23/";

// Concatenate the default value to the ticketNo.
    String ticketWithDefault = defaultValue + ticketNo;

    pdf.addPage(
      //pageFormat: pdfPageFormat,
      pw.Page(
        pageFormat: pdfPageFormat,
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
                      width: 800,
                      height: 800,
                    ),
                  ),
                ),

                pw.Divider(thickness: 2, color: PdfColors.black),
                pw.SizedBox(height: 5),
                pw.Text(
                  "Redevance de sécurité Routière à l'occasion du contrôle technique des véhicules",
                  style: pw.TextStyle(
                    //fontWeight: pw.FontWeight.bold,
                    fontSize: 40,
                    color: PdfColors.black,
                  ),
                ),
                pw.SizedBox(height: 10),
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
                              'Ticket No : ',
                              style: pw.TextStyle(
                                //fontWeight: pw.FontWeight.bold,
                                fontSize: 60,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              ticketWithDefault,
                              style: pw.TextStyle(
                                //fontWeight: pw.FontWeight.bold,
                                fontSize: 60,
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
                              'Immatriculation : ',
                              style: pw.TextStyle(fontSize: 50),
                            ),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              immatriculation,
                              style: pw.TextStyle(fontSize: 50),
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
                              'Tarif : ',
                              style: pw.TextStyle(fontSize: 60),
                            ),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              tarif,
                              style: pw.TextStyle(fontSize: 60),
                            ),
                          ),
                        ],
                      ),

                      //label of centre//

                      pw.TableRow(
                        decoration: pw.BoxDecoration(
                          color: PdfColors.grey100,
                        ),
                        children: [
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              'Centre : ',
                              style: pw.TextStyle(fontSize: 60),
                            ),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(0),
                            child: pw.Text(
                              centre,
                              style: pw.TextStyle(fontSize: 60),
                            ),
                          ),
                        ],
                      ),

                    ],
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Divider(thickness: 2, color: PdfColors.black),
                pw.SizedBox(height: 5),

                pw.Center(
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.only(right: 0),
                    child: pw.Image(
                      pw.MemoryImage(imageDat),
                      width: 250,
                      height: 250,
                    ),
                  ),
                ),

                pw.Center(
                  child: pw.Text(
                    'Date: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(record["created_at"]))} -- ANASER vous remercie',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 30,
                    ),
                  ),
                ),

                // genere le code qr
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