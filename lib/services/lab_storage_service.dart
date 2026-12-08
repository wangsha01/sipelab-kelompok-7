import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/sample_lab_data.dart';
import '../models/equipment.dart';
import '../models/loan_request.dart';

class LabStorageService {
  static const String _equipmentsKey = 'sipelab_equipments_v1';
  static const String _loansKey = 'sipelab_loans_v1';

  static Future<void> loadAll() async {
    final prefs = await SharedPreferences.getInstance();

    final rawEquipments = prefs.getString(_equipmentsKey);
    if (rawEquipments != null && rawEquipments.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawEquipments) as List<dynamic>;
        final loadedEquipments = decoded
            .map((item) => Equipment.fromJson(item as Map<String, dynamic>))
            .toList();
        initialEquipments
          ..clear()
          ..addAll(loadedEquipments);
      } catch (_) {
        // Jika data korup, pertahankan data awal yang ada
      }
    }

    final rawLoans = prefs.getString(_loansKey);
    if (rawLoans != null && rawLoans.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawLoans) as List<dynamic>;
        final loadedLoans = decoded
            .map((item) => LoanRequest.fromJson(item as Map<String, dynamic>))
            .toList();
        initialLoanRequests
          ..clear()
          ..addAll(loadedLoans);
      } catch (_) {
        // Jika data korup, pertahankan data awal yang ada
      }
    }
  }

  static Future<void> saveAll() async {
    final prefs = await SharedPreferences.getInstance();

    final encodedEquipments = jsonEncode(
      initialEquipments.map((item) => item.toJson()).toList(),
    );
    final encodedLoans = jsonEncode(
      initialLoanRequests.map((item) => item.toJson()).toList(),
    );

    await prefs.setString(_equipmentsKey, encodedEquipments);
    await prefs.setString(_loansKey, encodedLoans);
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_equipmentsKey);
    await prefs.remove(_loansKey);
  }
}