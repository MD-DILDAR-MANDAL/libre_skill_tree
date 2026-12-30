import 'package:isar_community/isar.dart';

part 'app_settings_model.g.dart';

@Collection()
class AppSettingsModel {
  Id id = 0;
  bool oledMode;
  bool remindersEnabled;
  int reminderHour;
  int reminderMinute;
  int? activeTreeId;

  AppSettingsModel({
    this.oledMode = false,
    this.remindersEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.activeTreeId,
  });
}
