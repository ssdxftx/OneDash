import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/presentation/features/settings/providers/app_settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'custom headers are persisted and exposed to the network layer',
    () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(appSettingsControllerProvider.future);
      await container
          .read(appSettingsControllerProvider.notifier)
          .setCustomHeaders({' X-Test ': ' value '});

      expect(container.read(networkSettingsProvider).headers, {
        'X-Test': 'value',
      });
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('settings_custom_headers'), '{"X-Test":"value"}');
    },
  );

  test('invalid persisted headers fall back to an empty map', () async {
    SharedPreferences.setMockInitialValues({
      'settings_custom_headers': '{not-json',
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final settings = await container.read(appSettingsControllerProvider.future);
    expect(settings.customHeaders, isEmpty);
  });
}
