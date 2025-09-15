import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/prompt.dart';

class ContentService {
  Future<List<Prompt>> loadNeverHaveIEverDA() async {
    final raw =
        await rootBundle.loadString('assets/data/never_have_i_ever_da.json');
    final map = json.decode(raw) as Map<String, dynamic>;
    final list = (map['prompts'] as List).cast<Map<String, dynamic>>();
    return list.map(Prompt.fromJson).toList();
  }

  Future<List<Prompt>> loadCategoriesDA() async {
    final raw = await rootBundle.loadString('assets/data/categories_da.json');
    final map = json.decode(raw) as Map<String, dynamic>;
    final list = (map['categories'] as List).cast<Map<String, dynamic>>();
    return list.map(Prompt.fromJson).toList();
  }
}

final contentService = ContentService();
