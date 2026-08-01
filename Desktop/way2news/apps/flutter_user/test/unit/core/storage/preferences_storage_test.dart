import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';

void main() {
  late PreferencesStorage prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = PreferencesStorage(await SharedPreferences.getInstance());
  });

  group('district/state', () {
    test('district and state are unset by default', () {
      expect(prefs.district, isNull);
      expect(prefs.state, isNull);
    });

    test('setting a district derives Andhra Pradesh as the state', () async {
      await prefs.setDistrict('Guntur');

      expect(prefs.district, 'Guntur');
      expect(prefs.state, 'Andhra Pradesh');
    });

    test('clearing the district does not clear a separately-set state',
        () async {
      await prefs.setDistrict('Guntur');
      await prefs.setDistrict(null);

      expect(prefs.district, isNull);
      // State is not implicitly cleared — setDistrict(null) only removes district.
      expect(prefs.state, 'Andhra Pradesh');
    });

    test('setState can be set and cleared independently', () async {
      await prefs.setState('Andhra Pradesh');
      expect(prefs.state, 'Andhra Pradesh');

      await prefs.setState(null);
      expect(prefs.state, isNull);
    });
  });

  group('interests', () {
    test('interests are empty by default', () {
      expect(prefs.interests, isEmpty);
    });

    test('setInterests stores and returns exactly what was set', () async {
      await prefs.setInterests({'Politics', 'Sports'});

      expect(prefs.interests, {'Politics', 'Sports'});
    });

    test('setInterests replaces the previous selection entirely', () async {
      await prefs.setInterests({'Politics', 'Sports'});
      await prefs.setInterests({'Technology'});

      expect(prefs.interests, {'Technology'});
    });
  });

  group('language', () {
    test('defaults to en', () {
      expect(prefs.languageCode, 'en');
    });

    test('setLanguageCode updates the stored code', () async {
      await prefs.setLanguageCode('te');
      expect(prefs.languageCode, 'te');
    });
  });
}
