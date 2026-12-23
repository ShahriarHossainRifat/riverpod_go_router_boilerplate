import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';
import 'package:riverpod_go_router_boilerplate/l10n/generated/app_localizations.dart';

void main() {
  Widget wrapApp({
    required bool online,
    required Widget child,
    BannerPosition position = BannerPosition.top,
    EdgeInsets padding = const EdgeInsets.only(top: 24, bottom: 16),
  }) {
    return ProviderScope(
      overrides: [isOnlineProvider.overrideWithValue(online)],
      child: MaterialApp(
        theme: AppTheme.light,
        supportedLocales: supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 844),
            padding: padding,
            viewPadding: padding,
          ),
          child: ConnectivityWrapper(bannerPosition: position, child: child),
        ),
      ),
    );
  }

  group('ConnectivityWrapper', () {
    testWidgets(
      'online state keeps child at top=0 and preserves MediaQuery padding',
      (tester) async {
        EdgeInsets? capturedPadding;
        await tester.pumpWidget(
          wrapApp(
            online: true,
            child: Builder(
              builder: (context) {
                capturedPadding = MediaQuery.paddingOf(context);
                return const SizedBox.expand(key: Key('body'));
              },
            ),
          ),
        );

        expect(find.text('No internet connection'), findsNothing);
        expect(tester.getTopLeft(find.byKey(const Key('body'))).dy, 0);
        expect(capturedPadding, const EdgeInsets.only(top: 24, bottom: 16));
      },
    );

    testWidgets(
      'offline top banner shifts child down and removes top padding only',
      (tester) async {
        EdgeInsets? capturedPadding;
        await tester.pumpWidget(
          wrapApp(
            online: false,
            child: Builder(
              builder: (context) {
                capturedPadding = MediaQuery.paddingOf(context);
                return const SizedBox.expand(key: Key('body'));
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('No internet connection'), findsOneWidget);
        final bodyTop = tester.getTopLeft(find.byKey(const Key('body'))).dy;
        expect(bodyTop, greaterThan(24));
        expect(capturedPadding?.top, 0);
        expect(capturedPadding?.bottom, 16);

        // Uses calm surfaceContainerHighest rather than error red.
        final bannerMaterial = tester.widget<Material>(
          find
              .ancestor(
                of: find.text('No internet connection'),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(
          bannerMaterial.color,
          AppTheme.light.colorScheme.surfaceContainerHighest,
        );
      },
    );

    testWidgets(
      'offline bottom banner sits below child and removes bottom padding only',
      (tester) async {
        EdgeInsets? capturedPadding;
        await tester.pumpWidget(
          wrapApp(
            online: false,
            position: BannerPosition.bottom,
            child: Builder(
              builder: (context) {
                capturedPadding = MediaQuery.paddingOf(context);
                return const SizedBox.expand(key: Key('body'));
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('No internet connection'), findsOneWidget);
        expect(tester.getTopLeft(find.byKey(const Key('body'))).dy, 0);
        expect(
          tester.getBottomLeft(find.byKey(const Key('body'))).dy,
          lessThan(844),
        );
        expect(capturedPadding?.top, 24);
        expect(capturedPadding?.bottom, 0);
      },
    );
  });

  group('AppErrorWidget & AsyncValueWidget offline states', () {
    testWidgets(
      'renders calm offline UI for NetworkException.noConnection even when online',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [isOnlineProvider.overrideWithValue(true)],
            child: MaterialApp(
              theme: AppTheme.light,
              home: Scaffold(
                body: AppErrorWidget.fromError(
                  error: NetworkException.noConnection(),
                  onRetry: () {},
                ),
              ),
            ),
          ),
        );

        expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
        expect(find.text("You're offline"), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);
      },
    );

    testWidgets(
      'renders calm offline UI for generic NetworkException when offline',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [isOnlineProvider.overrideWithValue(false)],
            child: MaterialApp(
              theme: AppTheme.light,
              home: Scaffold(
                body: AppErrorWidget.fromError(
                  error: const NetworkException(
                    message: 'Gateway timeout',
                    statusCode: 504,
                  ),
                ),
              ),
            ),
          ),
        );

        expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
        expect(find.text("You're offline"), findsOneWidget);
      },
    );

    testWidgets(
      'preserveDataOnError keeps stale data visible on refresh failure',
      (tester) async {
        var shouldFail = false;
        final provider = FutureProvider<String>((ref) async {
          if (shouldFail) {
            throw NetworkException.noConnection();
          }
          return 'Cached content';
        });

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) => AsyncValueWidget<String>(
                    value: ref.watch(provider),
                    preserveDataOnError: true,
                    data: Text.new,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Cached content'), findsOneWidget);

        // Trigger a refresh that fails; stale data must remain visible.
        shouldFail = true;
        final container = ProviderScope.containerOf(
          tester.element(find.byType(Scaffold)),
        );
        container.invalidate(provider);
        await tester.pumpAndSettle();

        expect(find.text('Cached content'), findsOneWidget);
        expect(find.byIcon(Icons.wifi_off_rounded), findsNothing);
      },
    );
  });
}
