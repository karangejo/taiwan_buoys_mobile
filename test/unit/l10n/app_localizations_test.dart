import 'package:flutter_test/flutter_test.dart';
import 'package:taiwan_buoys_mobile/l10n/app_localizations.dart';

void main() {
  group('AppLocalizations', () {
    final en = AppLocalizations('en');
    final zh = AppLocalizations('zh-TW');

    test('EN and zh-TW strings are distinct for chart titles', () {
      expect(en.waveData48, isNot(equals(zh.waveData48)));
      expect(en.windData48, isNot(equals(zh.windData48)));
      expect(en.tideData, isNot(equals(zh.tideData)));
      expect(en.waveForecast, isNot(equals(zh.waveForecast)));
      expect(en.windForecast, isNot(equals(zh.windForecast)));
    });

    test('dayNames has exactly 7 entries in both locales', () {
      expect(en.dayNames.length, 7);
      expect(zh.dayNames.length, 7);
    });

    test('EN day names are uppercase abbreviations', () {
      expect(en.dayNames, ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN']);
    });

    test('zh-TW day names use 週 prefix', () {
      for (final name in zh.dayNames) {
        expect(name.startsWith('週'), isTrue);
      }
    });

    test('locationDisplayName returns english name for EN locale', () {
      expect(en.locationDisplayName('taitung', '台東'), 'taitung');
    });

    test('locationDisplayName returns chinese name for zh-TW locale', () {
      expect(zh.locationDisplayName('taitung', '台東'), '台東');
    });
  });
}
