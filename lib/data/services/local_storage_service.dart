import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/analysis_result.dart';
import '../../domain/models/garden_tree.dart';

class LocalStorageService {
  static const String _gardenTreesKey = 'ai_bogbon_garden_trees_v1';
  static const String _offlineGuidesKey = 'ai_bogbon_offline_guides_v1';
  static const String _regionKey = 'ai_bogbon_selected_region_v1';

  Future<List<GardenTree>> loadGardenTrees() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_gardenTreesKey);
      if (raw == null || raw.isEmpty) return const [];
      return GardenTree.decodeList(raw);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveGardenTrees(List<GardenTree> trees) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_gardenTreesKey, GardenTree.encodeList(trees));
    } catch (_) {
      // Ignore storage write errors on restricted environments.
    }
  }

  Future<Map<String, StepGuide>> loadOfflineGuides() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_offlineGuidesKey);
      if (raw == null || raw.isEmpty) return {};
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return {};
      final result = <String, StepGuide>{};
      for (final entry in decoded.entries) {
        if (entry.value is Map<String, dynamic>) {
          result[entry.key] = StepGuide.fromJson(
            entry.value as Map<String, dynamic>,
          );
        }
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> saveOfflineGuides(Map<String, StepGuide> guides) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        guides.map((key, value) => MapEntry(key, value.toJson())),
      );
      await prefs.setString(_offlineGuidesKey, encoded);
    } catch (_) {
      // Ignore storage errors.
    }
  }

  Future<String> loadSelectedRegion() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_regionKey) ?? "Farg'ona";
    } catch (_) {
      return "Farg'ona";
    }
  }

  Future<void> saveSelectedRegion(String regionName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_regionKey, regionName);
    } catch (_) {
      // Ignore storage errors.
    }
  }
}
