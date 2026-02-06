import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../../../../data/models/invoice_model.dart';
import '../../../../data/models/ro_settings_model.dart';
import '../../../../core/database/database_helper.dart';

class PdfInvoiceService {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  Future<void> generateAndPrint(InvoiceModel invoice) async {
    // 1. Fetch RO Settings for Header
    final db = await _dbHelper.database;
    final res = await db.query('ro_settings');
    final ro = ROSettingsModel.fromMap(res.first);

    // 2. Load Fonts & Logos
    final fontRegular = await PdfGoogleFonts.interRegular();
    final fontBold = await PdfGoogleFonts.interBold();
    
    // Load Logo (Assume assets/image/logo_fuelmate_pro_360_dark.png is available or use text)
    // For now, using RO Name as text logo if image fails
    
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(
          base: fontRegular,
          bold: fontBold,
        ),
        build: (context) => [
          _buildHeader(ro, invoice),
          pw.Divider(),
          _buildBuyerInfo(invoice),
          pw.SizedBox(height: 20),
          _buildTable(invoice),
          pw.Divider(),
          _buildFooter(invoice, ro),
        ],
      ),
    );

    // 3. Print / Share
    await Printing.layoutPdf(
      onLayout: (format) async => doc.save(),
      name: "Invoice_${invoice.invoiceNumber}.pdf",
    );
  }

  pw.Widget _buildHeader(ROSettingsModel ro, InvoiceModel invoice) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(ro.roName, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.Text(ro.address ?? ""),
            pw.Text("${ro.city}, ${ro.state} - ${ro.pincode}"),
            if (ro.gstNumber != null) pw.Text("GSTIN: ${ro.gstNumber}"),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text("TAX INVOICE", style: pw.TextStyle(fontSize: 18, color: PdfColors.blue800, fontWeight: pw.FontWeight.bold)),
            pw.Text("Inv No: ${invoice.invoiceNumber}"),
            pw.Text("Date: ${DateFormat('dd-MMM-yyyy').format(invoice.date)}"),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildBuyerInfo(InvoiceModel invoice) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey)),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Billed To:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(invoice.customerName ?? "Cash Customer"),
              if (invoice.vehicleNo != null) pw.Text("Vehicle No: ${invoice.vehicleNo}"),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
               if (invoice.partyId != null) pw.Text("Party ID: ${invoice.partyId}"),
               // Future: Add Party GSTIN if available
            ],
          )
        ],
      ),
    );
  }

  pw.Widget _buildTable(InvoiceModel invoice) {
    return pw.TableHelper.fromTextArray(
      headers: ['#', 'Description', 'HSN', 'Qty', 'Rate', 'Tax %', 'Tax Amt', 'Total'],
      columnWidths: {
        0: const pw.FixedColumnWidth(30),
        1: const pw.FlexColumnWidth(),
        2: const pw.FixedColumnWidth(50),
        3: const pw.FixedColumnWidth(50),
        4: const pw.FixedColumnWidth(60),
        5: const pw.FixedColumnWidth(50),
        6: const pw.FixedColumnWidth(60),
        7: const pw.FixedColumnWidth(70),
      },
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
      data: List.generate(invoice.items.length, (index) {
        final item = invoice.items[index];
        return [
          '${index + 1}',
          item.description,
          item.hsnCode ?? '-',
          item.qty.toStringAsFixed(2),
          item.rate.toStringAsFixed(2),
          '${item.taxPercent}%',
          item.taxAmount.toStringAsFixed(2),
          item.totalAmount.toStringAsFixed(2),
        ];
      }),
    );
  }

  pw.Widget _buildFooter(InvoiceModel invoice, ROSettingsModel ro) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text("Sub Total: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text("INR ${invoice.subTotal.toStringAsFixed(2)}"),
          ],
        ),
         pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text("Total Tax: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text("INR ${invoice.totalTax.toStringAsFixed(2)}"),
          ],
        ),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text("Grand Total: ", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.Text("INR ${invoice.totalAmount.toStringAsFixed(2)}", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          ],
        ),
        pw.SizedBox(height: 40),
        pw.Text(ro.roName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.Text("Authorized Signatory"),
      ],
    );
  }
}
