import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tugastpm/models/transaksi.dart';
import 'dart:convert';

class TransaksiProvider extends ChangeNotifier {
  List<TransaksiModel> _transaksi = [];

  List<TransaksiModel> get transaksi => _transaksi;

  double get totalPemasukan {
    return _transaksi
        .where((t) => t.jenis == "Pemasukan")
        .fold(0, (sum, t) => sum + t.nominal);
  }

  double get totalPengeluaran {
    return _transaksi
        .where((t) => t.jenis == "Pengeluaran")
        .fold(0, (sum, t) => sum + t.nominal);
  }

  double get saldo {
    return totalPemasukan - totalPengeluaran;
  }

  TransaksiProvider() {
    loadTransaksi();
  }

  Future<void> loadTransaksi() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('transactions');
    if (data != null) {
      List<dynamic> jsonList = json.decode(data);
      _transaksi = jsonList
          .map((json) => TransaksiModel.fromJson(json))
          .toList();
      notifyListeners();
    }
  }

  Future<void> saveTransaksi() async {
    final prefs = await SharedPreferences.getInstance();
    final String data = json.encode(_transaksi.map((t) => t.toJson()).toList());
    await prefs.setString('transactions', data);
  }

  Future<bool> addTransaksi(TransaksiModel transaction) async {
    // Validasi nominal
    if (transaction.nominal <= 0) {
      return false;
    }
    _transaksi.add(transaction);
    await saveTransaksi();
    notifyListeners();
    return true;
  }

  Future<void> deleteTransaction(String id) async {
    _transaksi.removeWhere((t) => t.id == id);
    await saveTransaksi();
    notifyListeners();
  }
}
