import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalPhotoRecord {
  const LocalPhotoRecord({
    required this.id,
    required this.name,
    required this.dateIso,
    required this.imagePath,
    required this.mandal,
    required this.panchayat,
  });

  final String id;
  final String name;
  final String dateIso;
  final String imagePath;
  final String mandal;
  final String panchayat;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dateIso': dateIso,
        'imagePath': imagePath,
        'mandal': mandal,
        'panchayat': panchayat,
      };

  factory LocalPhotoRecord.fromJson(Map<String, dynamic> json) {
    return LocalPhotoRecord(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      dateIso: json['dateIso'] as String? ?? DateTime.now().toIso8601String(),
      imagePath: json['imagePath'] as String? ?? '',
      mandal: json['mandal'] as String? ?? '',
      panchayat: json['panchayat'] as String? ?? '',
    );
  }
}

class PreferencesService {
  static const String _keyIsTelugu = 'is_telugu';
  static const String _keyMandal = 'selected_mandal';
  static const String _keyPanchayat = 'selected_panchayat';
  static const String _keyKuliRecords = 'photo_kuli_records';
  static const String _keyAttendanceRecords = 'nmms_attendance_records';
  static const String _keyGoogleName = 'google_user_name';
  static const String _keyGoogleEmail = 'google_user_email';

  Future<bool> loadIsTelugu() async {
    final prefs = await SharedPreferences.getInstance();
    // Default language MUST be Telugu.
    return prefs.getBool(_keyIsTelugu) ?? true;
  }

  Future<void> saveIsTelugu(bool isTelugu) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsTelugu, isTelugu);
  }

  Future<String?> loadSelectedMandal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyMandal);
  }

  Future<String?> loadSelectedPanchayat() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPanchayat);
  }

  Future<void> saveSelection({
    required String? mandal,
    required String? panchayat,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (mandal == null || mandal.isEmpty) {
      await prefs.remove(_keyMandal);
    } else {
      await prefs.setString(_keyMandal, mandal);
    }
    if (panchayat == null || panchayat.isEmpty) {
      await prefs.remove(_keyPanchayat);
    } else {
      await prefs.setString(_keyPanchayat, panchayat);
    }
  }

  Future<List<LocalPhotoRecord>> loadKuliRecords() async {
    return _loadRecords(_keyKuliRecords);
  }

  Future<void> saveKuliRecords(List<LocalPhotoRecord> records) async {
    await _saveRecords(_keyKuliRecords, records);
  }

  Future<List<LocalPhotoRecord>> loadAttendanceRecords() async {
    return _loadRecords(_keyAttendanceRecords);
  }

  Future<void> saveAttendanceRecords(List<LocalPhotoRecord> records) async {
    await _saveRecords(_keyAttendanceRecords, records);
  }

  Future<List<LocalPhotoRecord>> _loadRecords(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(key) ?? const [];
    final items = <LocalPhotoRecord>[];
    for (final raw in rawList) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          items.add(LocalPhotoRecord.fromJson(decoded));
        }
      } catch (_) {
        // Ignore corrupted record entry.
      }
    }
    return items;
  }

  Future<void> _saveRecords(String key, List<LocalPhotoRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = records.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList(key, rawList);
  }

  Future<void> saveGoogleProfile({String? name, String? email}) async {
    final prefs = await SharedPreferences.getInstance();
    if (email == null || email.isEmpty) {
      await prefs.remove(_keyGoogleName);
      await prefs.remove(_keyGoogleEmail);
    } else {
      await prefs.setString(_keyGoogleName, name ?? '');
      await prefs.setString(_keyGoogleEmail, email);
    }
  }

  Future<Map<String, String?>> loadGoogleProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_keyGoogleName),
      'email': prefs.getString(_keyGoogleEmail),
    };
  }

  Future<void> clearAllLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
