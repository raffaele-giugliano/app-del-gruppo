import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/page_config.dart';

class CsvService {
  CsvService();

  /// Scarica il contenuto grezzo del file CSV dall'URL indicato
  Future<String> fetchRawCsv(String csvUrl) async {
    final uri = Uri.parse(csvUrl.trim());

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Impossibile scaricare il file CSV (HTTP ${response.statusCode})');
    }

    return utf8.decode(response.bodyBytes);
  }

  /// Scarica il file CSV dell'indice e restituisce l'elenco delle pagine configurate
  Future<List<PageConfig>> fetchGroupIndex(String indexCsvUrl) async {
    final csvContent = await fetchRawCsv(indexCsvUrl);
    return parseIndexCsv(csvContent);
  }

  /// Parsing del contenuto CSV dell'indice
  List<PageConfig> parseIndexCsv(String csvContent) {
    final lines = LineSplitter.split(csvContent)
        .where((line) => line.trim().isNotEmpty)
        .toList();

    if (lines.isEmpty) {
      throw Exception('Il file CSV scaricato è vuoto.');
    }

    final Map<String, List<TableInfo>> pageMap = {};

    // Salta l'intestazione se la prima riga contiene "pagina"
    final startIndex = lines.first.toLowerCase().contains('pagina') ? 1 : 0;

    for (int i = startIndex; i < lines.length; i++) {
      final line = lines[i];
      final columns = _parseCsvLine(line);

      if (columns.length >= 3) {
        final pageName = columns[0].trim();
        final tableName = columns[1].trim();
        final tableUrl = columns[2].trim();

        if (pageName.isNotEmpty && tableName.isNotEmpty && tableUrl.isNotEmpty) {
          final tableInfo = TableInfo(
            tableName: tableName,
            csvUrl: tableUrl,
          );

          pageMap.putIfAbsent(pageName, () => []).add(tableInfo);
        }
      }
    }

    if (pageMap.isEmpty) {
      throw Exception('Nessuna pagina/tabella valida trovata nel CSV.');
    }

    return pageMap.entries
        .map((entry) => PageConfig(
              pageName: entry.key,
              tables: entry.value,
            ))
        .toList();
  }

  /// Separazione colonne gestendo eventuali virgolette
  List<String> _parseCsvLine(String line) {
    final List<String> result = [];
    final StringBuffer current = StringBuffer();
    bool insideQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final char = line[i];

      if (char == '"') {
        insideQuotes = !insideQuotes;
      } else if (char == ',' && !insideQuotes) {
        result.add(current.toString());
        current.clear();
      } else {
        current.write(char);
      }
    }
    result.add(current.toString());

    return result;
  }
}