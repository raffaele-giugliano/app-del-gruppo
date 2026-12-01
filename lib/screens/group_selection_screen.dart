import 'package:flutter/material.dart';
import '../models/page_config.dart';
import '../services/csv_service.dart';
import 'table_view_screen.dart';

class GroupSelectionScreen extends StatefulWidget {
  final String? indexCsvUrl;

  const GroupSelectionScreen({Key? key, this.indexCsvUrl}) : super(key: key);

  @override
  State<GroupSelectionScreen> createState() => _GroupSelectionScreenState();
}

class _GroupSelectionScreenState extends State<GroupSelectionScreen> {
  static const String defaultIndexCsvUrl =
      'https://docs.google.com/spreadsheets/d/e/2PACX-1vQllsMf-2W5r2j1XQE4Rtvb_p0wBlK7pgx91BUTnsnCLz3pRKbMXWbn_uKtxTVpGq42zN_SS0VQx3di/pub?gid=1026775290&single=true&output=csv';

  final CsvService _csvService = CsvService();

  bool _isLoading = false;
  String? _errorMessage;
  List<PageConfig> _pages = [];
  PageConfig? _selectedPage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPagesFromCsv();
    });
  }

  Future<void> _loadPagesFromCsv() async {
    final String csvUrl = (widget.indexCsvUrl != null &&
            widget.indexCsvUrl!.trim().isNotEmpty)
        ? widget.indexCsvUrl!.trim()
        : defaultIndexCsvUrl;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _pages = [];
      _selectedPage = null;
    });

    try {
      final pages = await _csvService.fetchGroupIndex(csvUrl);

      setState(() {
        _pages = pages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _confirmPageSelection() {
    if (_selectedPage == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TableViewScreen(pageConfig: _selectedPage!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selezione Pagina'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadPagesFromCsv,
                icon: const Icon(Icons.refresh),
                label: const Text('RIPROVA'),
              ),
            ] else if (_pages.isNotEmpty) ...[
              DropdownButtonFormField<PageConfig>(
                decoration: InputDecoration(
                  labelText: 'Seleziona Pagina',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                value: _selectedPage,
                items: _pages.map((page) {
                  return DropdownMenuItem<PageConfig>(
                    value: page,
                    child: Text(page.pageName),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedPage = val;
                  });
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _selectedPage == null ? null : _confirmPageSelection,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  disabledForegroundColor: Colors.grey.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: _selectedPage == null ? 0 : 3,
                ),
                child: const Text(
                  'CONFERMA SELEZIONE PAGINA',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}