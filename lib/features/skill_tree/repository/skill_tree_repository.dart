import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:libre_skill_tree/features/skill_tree/models/app_settings_model.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';
import 'package:path_provider/path_provider.dart';

class SkillTreeRepository {
  late Isar isar;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    final existing = Isar.getInstance();
    if (existing != null && existing.isOpen) {
      isar = existing;
      return;
    }
    isar = await Isar.open(
      [SkillTreeModelSchema, AppSettingsModelSchema],
      directory: dir.path,
    );
  }

  Future<AppSettingsModel> getSettings() async {
    final existing = await isar.appSettingsModels.get(0);
    return existing ?? AppSettingsModel();
  }

  Future<void> saveSettings(AppSettingsModel settings) async {
    settings.id = 0;
    await isar.writeTxn(() => isar.appSettingsModels.put(settings));
  }

  Future<bool> getOledMode() async {
    final settings = await getSettings();
    return settings.oledMode;
  }

  Future<void> setOledMode(bool enabled) async {
    final settings = await getSettings();
    settings.oledMode = enabled;
    await saveSettings(settings);
  }

  Future<List<SkillTreeModel>> getAllTrees() =>
      isar.skillTreeModels.where().findAll();

  Future<Id> saveTree(SkillTreeModel tree) async {
    return isar.writeTxn(() => isar.skillTreeModels.put(tree));
  }

  Future<void> deleteTreeById(Id id) async {
    await isar.writeTxn(() async {
      await isar.skillTreeModels.delete(id);
    });
    if (kDebugMode) {
      debugPrint('deleted tree id=$id');
    }
  }

  Future<void> deleteTree(String treeName) async {
    await isar.writeTxn(() async {
      await isar.skillTreeModels.filter().nameEqualTo(treeName).deleteAll();
    });

    if (kDebugMode) {
      debugPrint('deleted tree $treeName');
    }
  }
}
