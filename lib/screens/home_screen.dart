import 'package:flutter/material.dart';
import '../services/csv_service.dart';
import '../widgets/loading_widget.dart';

class HomeScreen extends StatefulWidget {
  final String? csvUrl;

  const HomeScreen({super.key, this.csvUrl});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String defaultCsvUrl =
      'https://docs.google.com/spreadsheets/d/e/INSERISCI_QUI_IL_TUO_ID/pub?output=csv';

  final CsvService _csvService = CsvService();

  bool _isLoading = true;
  String? _errorMessage;
  String? _csvRawContent;

  @override
  void initState() {
    super.initState();
    _loadCsvContent();
  }

  Future<void> _loadCsvContent() async {
    final String targetUrl = (widget.csvUrl != null && widget.csvUrl!.trim().isNotEmpty)
        ? widget.csvUrl!.trim()
        : defaultCsvUrl;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // [Speculation] Sostituisci con il metodo del tuo CsvService che scarica il CSV dato l'URL
      final data = await _csvService.fetchGuideSheet(targetUrl);
      setState(() {
        _csvRawContent = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contenuto CSV'),
      ),
      body: _isLoading
          ? const LoadingWidget()
          : _errorMessage != null
              ? LoadingWidget(errorMessage: _errorMessage)
              : Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(_csvRawContent ?? ''),
                  ),
                ),
    );
  }
}