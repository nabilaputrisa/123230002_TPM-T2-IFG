import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class CurrencyConverterPage extends StatefulWidget {
  const CurrencyConverterPage({super.key});

  @override
  State<CurrencyConverterPage> createState() => _CurrencyConverterPageState();
}

class _CurrencyConverterPageState extends State<CurrencyConverterPage> {
  final TextEditingController _nominalController = TextEditingController();
  String _selectedCurrency = "USD";
  double? _conversionResult;
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, double>? _exchangeRates;
  String _lastUpdated = "";

  final List<Map<String, String>> _currencies = [
    {"code": "USD", "name": "Dollar Amerika", "flag": "🇺🇸"},
    {"code": "EUR", "name": "Euro", "flag": "🇪🇺"},
    {"code": "JPY", "name": "Yen Jepang", "flag": "🇯🇵"},
    {"code": "GBP", "name": "Pound Sterling", "flag": "🇬🇧"},
    {"code": "SGD", "name": "Dollar Singapura", "flag": "🇸🇬"},
    {"code": "MYR", "name": "Ringgit Malaysia", "flag": "🇲🇾"},
    {"code": "KRW", "name": "Won Korea", "flag": "🇰🇷"},
    {"code": "CNY", "name": "Yuan China", "flag": "🇨🇳"},
  ];

  @override
  void initState() {
    super.initState();
    _fetchExchangeRates();
  }

  Future<void> _fetchExchangeRates() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse('https://api.frankfurter.dev/v1/latest?from=IDR'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = data['rates'] as Map<String, dynamic>;

        setState(() {
          _exchangeRates = rates.map(
            (key, value) => MapEntry(key, value.toDouble()),
          );
          _lastUpdated = data['date'] ?? "";
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              'Gagal mengambil data kurs. Kode: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  void _convertCurrency() {
    if (_nominalController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Masukkan nominal terlebih dahulu';
      });
      return;
    }

    double? nominal = double.tryParse(_nominalController.text);
    if (nominal == null || nominal <= 0) {
      setState(() {
        _errorMessage = 'Masukkan nominal yang valid (lebih dari 0)';
      });
      return;
    }

    if (_exchangeRates == null ||
        !_exchangeRates!.containsKey(_selectedCurrency)) {
      setState(() {
        _errorMessage = 'Data kurs tidak tersedia.';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      double rate = _exchangeRates![_selectedCurrency]!;
      _conversionResult = nominal * rate;
    });
  }

  String _formatNumber(double number) {
    final formatter = NumberFormat('#,###.00', 'id_ID');
    String formatted = formatter.format(number);
    return formatted.replaceAll(',', '.');
  }

  @override
  Widget build(BuildContext context) {
    _currencies.firstWhere(
      (c) => c['code'] == _selectedCurrency,
      orElse: () => {"code": "USD", "name": "Dollar Amerika", "flag": "🇺🇸"},
    );

    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        title: const Text(
          'Konversi Mata Uang',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.teal,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchExchangeRates,
            tooltip: 'Refresh Kurs',
          ),
        ],
      ),
      body: Container(
        color: Colors.grey.shade900,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Status Kurs
              Card(
                elevation: 4,
                color: Colors.grey.shade800,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(
                        _isLoading ? Icons.sync : Icons.check_circle,
                        color: _isLoading ? Colors.orange : Colors.green,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isLoading
                                  ? "Memperbarui kurs..."
                                  : "Kurs Real-Time",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            if (_lastUpdated.isNotEmpty)
                              Text(
                                "Update: $_lastUpdated",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (!_isLoading)
                        TextButton(
                          onPressed: _fetchExchangeRates,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.teal,
                          ),
                          child: const Text('Refresh'),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Input Nominal
              Card(
                elevation: 4,
                color: Colors.grey.shade800,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nominal (IDR - Rupiah)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nominalController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Masukkan nominal dalam Rupiah',
                          hintStyle: const TextStyle(color: Colors.grey),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade600),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.teal),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Pilih Mata Uang
              Card(
                elevation: 4,
                color: Colors.grey.shade800,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pilih Mata Uang Tujuan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedCurrency,
                        dropdownColor: Colors.grey.shade800,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade600),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.teal),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade700,
                        ),
                        items: _currencies.map((currency) {
                          return DropdownMenuItem(
                            value: currency['code'],
                            child: Text(
                              '${currency['flag']} ${currency['code']} - ${currency['name']}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCurrency = value!;
                            _conversionResult = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Konversi
              ElevatedButton(
                onPressed: _isLoading ? null : _convertCurrency,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 32,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text(
                  'Konversi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade900,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error, color: Colors.red.shade300),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red.shade300),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (_conversionResult != null) ...[
                const SizedBox(height: 24),
                Card(
                  elevation: 8,
                  color: Colors.grey.shade800,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        colors: [Colors.teal, Colors.teal],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          const Text(
                            'Hasil Konversi',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_formatNumber(_conversionResult!)} $_selectedCurrency',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (_exchangeRates != null)
                            Text(
                              '1 IDR = ${_exchangeRates![_selectedCurrency]!.toStringAsFixed(6)} $_selectedCurrency',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nominalController.dispose();
    super.dispose();
  }
}
