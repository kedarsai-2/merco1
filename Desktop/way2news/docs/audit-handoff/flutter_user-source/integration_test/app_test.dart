import 'package:integration_test/integration_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'groups/api_contracts.dart';
import 'groups/auth_edges.dart';
import 'groups/feed_content.dart';
import 'groups/profile_settings.dart';
import 'helpers/test_harness.dart';

/// Single integration test entrypoint — required for macOS/desktop runners
/// that cannot relaunch the app across multiple test files.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(BackendFixture.reset);

  registerAuthEdgeTests();
  registerApiContractTests();
  registerFeedContentTests();
  registerProfileSettingsTests();
}
