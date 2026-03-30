import 'package:flutter/material.dart';

import 'schedule.dart';

class MeetingProfile {
  MeetingProfile({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.iconKey,
    required this.defaultMode,
    this.description,
  });

  final String id;
  final String name;
  final int colorValue;
  final String iconKey;
  final SoundModeType defaultMode;
  final String? description;

  Color get color => Color(colorValue);

  IconData get icon {
    switch (iconKey) {
      case 'menu_book':
        return Icons.menu_book;
      case 'work':
        return Icons.work;
      case 'bed':
        return Icons.bed;
      case 'groups':
        return Icons.groups;
      case 'label':
      default:
        return Icons.label;
    }
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'colorValue': colorValue,
      'iconKey': iconKey,
      'defaultMode': defaultMode.name,
      'description': description,
    };
  }

  factory MeetingProfile.fromJson(Map<String, dynamic> json) {
    String resolvedIconKey;
    final String? legacyKey = json['iconKey'] as String?;
    if (legacyKey != null && legacyKey.isNotEmpty) {
      resolvedIconKey = legacyKey;
    } else {
      final int? codePoint = (json['iconCodePoint'] as num?)?.toInt();
      switch (codePoint) {
        case 0xe0af:
          resolvedIconKey = 'menu_book';
          break;
        case 0xe11d:
          resolvedIconKey = 'work';
          break;
        case 0xe06b:
          resolvedIconKey = 'bed';
          break;
        case 0xe7ef:
          resolvedIconKey = 'groups';
          break;
        default:
          resolvedIconKey = 'label';
      }
    }

    return MeetingProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      colorValue: (json['colorValue'] as num).toInt(),
      iconKey: resolvedIconKey,
      defaultMode: SoundModeType.values.firstWhere(
        (SoundModeType mode) => mode.name == json['defaultMode'],
        orElse: () => SoundModeType.silent,
      ),
      description: json['description'] as String?,
    );
  }
}
