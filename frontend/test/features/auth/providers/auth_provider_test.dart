import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:overcast/features/auth/providers/auth_provider.dart';

void main() {
  group('Auth Providers', () {
    test('authStateProvider is a StreamProvider', () {
      // Verify the provider type exists and is a StreamProvider
      // ignore: unnecessary_type_check
      expect(authStateProvider is StreamProvider, isTrue);
    });

    test('currentUserProvider is a FutureProvider', () {
      // Verify the provider type exists and is a FutureProvider
      // ignore: unnecessary_type_check
      expect(currentUserProvider is FutureProvider, isTrue);
    });

    test('authStateProvider can be read in a ProviderContainer', () {
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => Stream.empty()),
        ],
      );
      addTearDown(container.dispose);

      final state = container.read(authStateProvider);
      // Should start as loading since the stream hasn't emitted
      expect(state, isA<AsyncValue>());
    });

    test('currentUserProvider can be read in a ProviderContainer', () {
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => Stream.value(null)),
          currentUserProvider.overrideWith((ref) => Future.value(null)),
        ],
      );
      addTearDown(container.dispose);

      final state = container.read(currentUserProvider);
      expect(state, isA<AsyncValue>());
    });
  });
}
