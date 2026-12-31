// omi-local smoke test: runs on an emulator via scripts/omi-local-e2e.sh.
// Verifies the local build gates, not the full app: kOmiLocalBuild is on
// (define passed by the script) and local_dev accepts a Tailscale backend
// while rejecting the omi cloud. Needs no account, device, or live backend.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:omi/env/env.dart';
import 'package:omi/env/environment_profile.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('omi-local build gates and Tailscale routing', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));

    expect(kOmiLocalBuild, isTrue, reason: 'run via scripts/omi-local-e2e.sh (OMI_LOCAL_BUILD=true)');
    Env.validateStartupRouting(
      productionFamily: false,
      configuredProfile: AppEnvironmentProfile.localDev,
      configuredApiBaseUrl: 'http://my-host.ts.net:8000/',
    );
    Env.validateStartupRouting(
      productionFamily: false,
      configuredProfile: AppEnvironmentProfile.localDev,
      configuredApiBaseUrl: 'http://100.64.0.9:8000/',
    );
    expect(
      () => Env.validateStartupRouting(
        productionFamily: false,
        configuredProfile: AppEnvironmentProfile.localDev,
        configuredApiBaseUrl: 'https://api.omi.me/',
      ),
      throwsStateError,
    );
  });
}