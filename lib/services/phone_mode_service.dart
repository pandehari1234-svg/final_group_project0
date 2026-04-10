import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sound_mode/permission_handler.dart';
import 'package:sound_mode/sound_mode.dart';
import 'package:sound_mode/utils/ringer_mode_statuses.dart';

import '../models/schedule.dart';

class PhoneModeService {
  bool get supportsPhoneSoundControl {
    if (kIsWeb) {
      return false;
    }
    return defaultTargetPlatform == TargetPlatform.android;
  }

  Future<bool> ensurePolicyPermission() async {
    if (!supportsPhoneSoundControl) {
      return false;
    }

    if (Platform.isAndroid) {
      try {
        final bool granted = await PermissionHandler.permissionsGranted ?? false;
        if (granted) {
          return true;
        }

        await PermissionHandler.openDoNotDisturbSetting();
        return false;
      } catch (_) {
        return false;
      }
    }

    return false;
  }

  Future<bool> applyMode(SoundModeType mode) async {
    try {
      if (!supportsPhoneSoundControl) {
        return false;
      }

      final bool granted = await ensurePolicyPermission();
      if (!granted) {
        return false;
      }

      final RingerModeStatus target = mode == SoundModeType.silent
          ? RingerModeStatus.silent
          : RingerModeStatus.vibrate;

      await SoundMode.setSoundMode(target);
      return true;
    } catch (_) {
      return false;
    }
  }
}
