import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/content.dart';

class CurriculumLoader {
  static const String assetPath = 'assets/data/curriculum.json';

  static Future<CurriculumData> loadFromAssets({AssetBundle? bundle}) async {
    final raw = await (bundle ?? rootBundle).loadString(assetPath);
    return parseJson(raw);
  }

  static CurriculumData parseJson(String rawJson) {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    return CurriculumData.fromJson(decoded);
  }
}
