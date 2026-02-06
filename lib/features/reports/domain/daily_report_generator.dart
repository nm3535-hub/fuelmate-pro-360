import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class DailyReportGenerator {
  Future<void> generateAndPrint(Map<String, dynamic> data) async {
    final pdf = pw.Document();
    
    final shift = data['shift'];
    final dateStr = (shift['date'] as String).substring(0, 10);
    final sales = data['sales_by_type'] as List<Map<String, Object?>>;
    final expenses = data['expenses'] as List<Map<String, Object?>>;
    
    // Font setup (optional, using standard for now)
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Header(
                level: 0,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                         pw.Text(
                           data['ro_settings'] != null ? data['ro_settings']['name'] : "Fuelmate Pro 360", 
                           style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)
                         ),
                         pw.Text("Daily Sales Report (DSR)", style: pw.TextStyle(fontSize: 18)),
                      ],
                    ),
                    if (data['ro_settings'] != null) ...[
                       pw.SizedBox(height: 4),
                       pw.Text("${data['ro_settings']['company']} • ${data['ro_settings']['address']}"),
                       pw.Text("GSTIN: ${data['ro_settings']['gst'] ?? '-'} • Oil Co: ${data['ro_settings']['oil_company'] ?? '-'}"),
                    ],
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text("Date: $dateStr"),
              pw.Text("Shift ID: #${shift['id']}"),
              pw.Divider(),
              
              // Sales Section
              pw.Text("Sales Summary", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.Table.fromTextArray(
                context: context,
                headers: ['Type', 'Quantity', 'Amount (INR)'],
                data: sales.map((row) => [
                  row['type'].toString(),
                  (row['total_qty'] as num).toStringAsFixed(2),
                  (row['total_amount'] as num).toStringAsFixed(2),
                ]).toList(),
              ),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 8),
                  child: pw.Text("Total Sales: INR ${data['total_sales'].toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
              ),
              
              pw.SizedBox(height: 20),
              
              // Credit & Expenses
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Expenses
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("Expenses", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                        if (expenses.isEmpty) pw.Text("No Expenses"),
                        ...expenses.map((e) => pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(e['category'].toString()),
                            pw.Text(e['total_expense'].toString()),
                          ],
                        )),
                        pw.Divider(),
                        pw.Text("Total Exp: ${data['total_expense']}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 20),
                  // Summary
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(10),
                      decoration: pw.BoxDecoration(border: pw.Border.all()),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                           pw.Text("Cash Summary", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                           pw.Divider(),
                           pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                             pw.Text("Total Sales:"), pw.Text(data['total_sales'].toStringAsFixed(2)),
                           ]),
                           pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                             pw.Text("Less Credit:"), pw.Text("- ${data['total_credit'].toStringAsFixed(2)}"),
                           ]),
                           pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                             pw.Text("Less Expenses:"), pw.Text("- ${data['total_expense'].toStringAsFixed(2)}"),
                           ]),
                           pw.Divider(),
                           pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                             pw.Text("NET CASH:", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)), 
                             pw.Text(data['net_cash'].toStringAsFixed(2), style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                           ]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              
              pw.Spacer(),
              pw.Footer(
                leading: pw.Text("Generated by Fuelmate Pro 360"),
                trailing: pw.Text(DateFormat.yMd().add_jm().format(DateTime.now())),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}
