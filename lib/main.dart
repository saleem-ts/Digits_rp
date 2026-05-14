import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:digits_rp/drprenderer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_file/open_file.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PDF Generation Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const PDFGenerationPage(),
    );
  }
}

class PDFGenerationPage extends StatefulWidget {
  const PDFGenerationPage({super.key});

  @override
  State<PDFGenerationPage> createState() => _PDFGenerationPageState();
}

class _PDFGenerationPageState extends State<PDFGenerationPage> {
  static const _reportAssetPath = 'assets/reports/invoice.drp';
  bool _isGenerating = false;

  Future<void> _generatePDF() async {
    if (!Platform.isAndroid) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'The DigiTS DRP Android runtime supports PDF generation on Android only.',
            ),
          ),
        );
      }
      return;
    }

    setState(() => _isGenerating = true);

    try {
      final drpJson = await rootBundle.loadString(_reportAssetPath);
      _validateTemplateContract(drpJson);

      const invoiceId = 'INV_TFDB01_000001';
      final parameters = {'InvoiceID': invoiceId};
      final datasets = {
        'Inv': _buildInvoiceRows(invoiceId),
      };

      final pdfPath = await DigitsDrpRenderer.renderPdfFilePath(
        drpJson: drpJson,
        parameters: parameters,
        datasets: datasets,
      );

      final openResult = await OpenFile.open(pdfPath);
      log('PDF generated at: $pdfPath');

      if (mounted) {
        final message = openResult.type == ResultType.done
            ? 'PDF generated successfully.'
            : 'PDF generated at $pdfPath, but it could not be opened automatically.';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor:
                openResult.type == ResultType.done ? null : Colors.orange,
          ),
        );
      }
    } catch (e, stackTrace) {
      log('PDF generation error', error: e, stackTrace: stackTrace);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  void _validateTemplateContract(String drpJson) {
    final root = jsonDecode(drpJson) as Map<String, dynamic>;
    final template = root['template'];
    final definition = template is Map<String, dynamic>
        ? template['definition']
        : root['definition'];

    if (definition is! Map) {
      throw const FormatException(
          'The DRP file does not contain a definition.');
    }

    final parameterNames = <String>{};
    final parameters = definition['parameters'];
    if (parameters is List) {
      for (final parameter in parameters.whereType<Map>()) {
        final name = parameter['name']?.toString();
        if (name != null && name.isNotEmpty) {
          parameterNames.add(name);
        }
      }
    }

    final datasetAliases = <String>{};
    final dataSources = definition['data_sources'];
    if (dataSources is List) {
      for (final dataSource in dataSources.whereType<Map>()) {
        final alias =
            dataSource['alias'] ?? dataSource['name'] ?? dataSource['id'];
        final aliasText = alias?.toString();
        if (aliasText != null && aliasText.isNotEmpty) {
          datasetAliases.add(aliasText);
        }
      }
    }

    if (!parameterNames.contains('InvoiceID')) {
      throw const FormatException(
        'The DRP template is missing the InvoiceID parameter.',
      );
    }

    if (!datasetAliases.contains('Inv')) {
      throw const FormatException(
        'The DRP template is missing the Inv dataset alias.',
      );
    }
  }

  List<Map<String, dynamic>> _buildInvoiceRows(String invoiceId) {
    const sharedInvoiceValues = {
      'inv_InvoiceID': '123456789',
      'CustomerName': 'John Doe',
      'CusCode': 'CUS001',
      'CreatedDate': '2026-05-14',
      'HigherUomCode': 'CTN',
      'LowerUomCode': 'PCS',
      'PayTerms': 'CASH',
      'PayType': 'CASH',
      'ind_VATPerc': '5.0',
      'csh_TRN': '100000000000003',
      'cus_Address': 'Dubai, UAE',
      'InvoiceType': 'TAX INVOICE',
      'ind_TransType': 'SALE',
      'rot_Code': 'R001',
      'rot_Name': 'Route 1',
      'usr_Code': 'U001',
      'usr_Name': 'Admin',
      'ItemMode': 'SALES',
      'sal_LPO_Number': 'LPO-001',
      'ind_GrandTotal': '110.25',
    };

    return [
      {
        ...sharedInvoiceValues,
        'inv_InvoiceID': invoiceId,
        'HigherQty': '1',
        'LowerQty': '6',
        'ind_HigherQty': '1',
        'UPC': '6',
        'prd_Code': 'PRD001',
        'prd_Name': 'Product A',
        'ind_HigherPrice': '60.0',
        'ind_LowerPrice': '10.0',
        'ind_SubTotal_WDiscount': '60.0',
        'ind_Discount': '0.0',
        'ind_LineTotal': '60.0',
        'ind_LineVAT': '3.0',
      },
      {
        ...sharedInvoiceValues,
        'inv_InvoiceID': invoiceId,
        'HigherQty': '1',
        'LowerQty': '3',
        'ind_HigherQty': '1',
        'UPC': '3',
        'prd_Code': 'PRD002',
        'prd_Name': 'Product B',
        'ind_HigherPrice': '45.0',
        'ind_LowerPrice': '15.0',
        'ind_SubTotal_WDiscount': '45.0',
        'ind_Discount': '0.0',
        'ind_LineTotal': '45.0',
        'ind_LineVAT': '2.25',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Generation Demo'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.picture_as_pdf,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Generate Sample PDF',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _isGenerating ? null : _generatePDF,
              icon: _isGenerating
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.file_download),
              label: Text(_isGenerating ? 'Generating...' : 'Generate PDF'),
            ),
          ],
        ),
      ),
    );
  }
}
