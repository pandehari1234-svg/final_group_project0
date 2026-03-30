import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../models/app_settings.dart';
import '../models/meeting_profile.dart';
import '../models/schedule.dart';

class ExportImportService {
  Future<String> exportData({
    required List<Schedule> schedules,
    required List<MeetingProfile> profiles,
    required AppSettings settings,
  }) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final DateTime now = DateTime.now();
    final String fileName =
        'smart_meeting_backup_${now.year}${now.month}${now.day}_${now.hour}${now.minute}${now.second}.json';
    final File file = File('${directory.path}/$fileName');

    final Map<String, dynamic> payload = <String, dynamic>{
      'version': 1,
      'exportedAt': now.toIso8601String(),
      'schedules': schedules.map((Schedule s) => s.toJson()).toList(),
      'profiles': profiles.map((MeetingProfile p) => p.toJson()).toList(),
      'settings': settings.toJson(),
    };

    await file.writeAsString(jsonEncode(payload));
    return file.path;
  }

  Future<Map<String, dynamic>?> importDataFromFilePicker() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['json'],
    );

    if (result == null || result.files.single.path == null) {
      return null;
    }

    final File file = File(result.files.single.path!);
    final String content = await file.readAsString();
    return jsonDecode(content) as Map<String, dynamic>;
  }
}
