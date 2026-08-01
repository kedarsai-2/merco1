import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/notification/mobile_services.dart';

void main() {
  group('notification article routing data', () {
    test('accepts canonical articleId and trims it', () {
      expect(
        MobileServices.articleIdFromData({'articleId': ' story-42 '}),
        'story-42',
      );
    });

    test('supports the legacy storyId key', () {
      expect(
        MobileServices.articleIdFromData({'storyId': 'story-7'}),
        'story-7',
      );
    });

    test('rejects missing, empty, and non-string identifiers', () {
      expect(MobileServices.articleIdFromData({}), isNull);
      expect(MobileServices.articleIdFromData({'articleId': '  '}), isNull);
      expect(MobileServices.articleIdFromData({'articleId': 42}), isNull);
    });
  });
}
