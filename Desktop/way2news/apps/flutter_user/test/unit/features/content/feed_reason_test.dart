import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/shared/models/feed_reason.dart';

void main() {
  group('FeedReason.fromJson', () {
    test('returns GENERAL_FEED default when json is null', () {
      final reason = FeedReason.fromJson(null);
      expect(reason.reasonCode, FeedReasonCode.generalFeed);
      expect(reason.availableActions, [FeedReasonAction.showFewer]);
      expect(reason.displayParameters, isEmpty);
    });

    test('parses reason codes and actions without carrying scores', () {
      final reason = FeedReason.fromJson({
        'reasonCode': 'SELECTED_DISTRICT',
        'displayParameters': {
          'districtName': 'Guntur',
          'rawScore': 'should-become-string-only',
        },
        'availableActions': ['CHANGE_LOCATION', 'SHOW_FEWER', 'UNKNOWN'],
        'recommendationScore': 99.9,
        'userId': 'should-be-ignored',
      });

      expect(reason.reasonCode, FeedReasonCode.selectedDistrict);
      expect(reason.displayParameters['districtName'], 'Guntur');
      expect(reason.displayParameters['rawScore'], 'should-become-string-only');
      expect(reason.availableActions, [
        FeedReasonAction.changeLocation,
        FeedReasonAction.showFewer,
      ]);
      // Top-level score/userId keys are never fields on FeedReason.
      expect(reason.displayParameters.containsKey('userId'), isFalse);
    });

    test('unknown reason code falls back to general feed', () {
      final reason = FeedReason.fromJson({'reasonCode': 'SECRET_RANK'});
      expect(reason.reasonCode, FeedReasonCode.generalFeed);
    });
  });
}
