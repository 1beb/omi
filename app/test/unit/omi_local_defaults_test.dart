import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:omi/backend/preferences.dart';
import 'package:omi/env/environment_profile.dart';
import 'package:omi/models/stt_provider.dart';

Future<void> _reset(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  await SharedPreferencesUtil.init();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults follow the omi-local build profile', () async {
    await _reset(const {});
    final prefs = SharedPreferencesUtil();
    final local = kOmiLocalBuild;

    if (local) {
      expect(prefs.customSttConfig.provider, SttProvider.customLive);
      expect(prefs.customSttConfig.url, 'wss://primary.neon-cirius.ts.net:8444');
      expect(prefs.customSttConfig.sendRawAudioToOmi, isTrue);
      expect(prefs.unlimitedLocalStorageEnabled, isTrue);
    } else {
      expect(prefs.customSttConfig.provider, SttProvider.omi);
      expect(prefs.unlimitedLocalStorageEnabled, isFalse);
    }
    expect(prefs.autoSyncOfflineRecordings, isTrue);
  });

  test('saved choices override the defaults', () async {
    await _reset({
      'customSttConfig': jsonEncode({'provider': 'deepgramLive'}),
      'unlimitedLocalStorageEnabled': false,
      'autoSyncOfflineRecordings': false,
    });
    final prefs = SharedPreferencesUtil();

    expect(prefs.customSttConfig.provider, SttProvider.deepgramLive);
    expect(prefs.unlimitedLocalStorageEnabled, isFalse);
    expect(prefs.autoSyncOfflineRecordings, isFalse);
  });
}
