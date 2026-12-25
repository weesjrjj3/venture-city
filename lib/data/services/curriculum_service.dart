import 'dart:convert';
import 'package:flutter/services.dart';

class CurriculumService {
  Future<Map<String, dynamic>> loadJsonAsset(String path) async {
    final raw = await rootBundle.loadString(path);
    return jsonDecode(raw) as Map<String, dynamic>;
  }
}
