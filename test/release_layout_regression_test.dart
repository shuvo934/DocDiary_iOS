import 'package:docdiary_ios/app.dart';
import 'package:docdiary_ios/core/native_dates.dart';
import 'package:docdiary_ios/features/dashboard/dashboard_repository.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader('PatuaOne')
      ..addFont(rootBundle.load('assets/fonts/PatuaOne-Regular.ttf'))).load();
  });

  void smallViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 20);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewInsets);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> show(WidgetTester tester, Harness h) async {
    await tester.pumpWidget(
      DocDiaryApp(
        auth: h.auth,
        dashboard: DashboardRepository(h.transport, now: () => h.now),
        initializeOnStart: false,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the Login button fits above a tall keyboard', (tester) async {
    final h = Harness();
    await h.auth.initialize();
    smallViewport(tester);
    await show(tester, h);
    await tester.showKeyboard(find.byKey(const Key('password_field')));
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    final button = find.byKey(const Key('login_button'));
    await tester.ensureVisible(button);
    final viewport = tester.getRect(
      find.byKey(const Key('native_login_scroll')),
    );
    final bounds = tester.getRect(button);
    expect(bounds.top, greaterThanOrEqualTo(viewport.top - .01));
    expect(bounds.bottom, lessThanOrEqualTo(248.01));
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard period labels fit at double text size', (
    tester,
  ) async {
    final h = Harness();
    smallViewport(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await h.signIn();
    await show(tester, h);
    for (final period in SummaryPeriod.values) {
      final label = find.descendant(
        of: find.byKey(Key('dashboard_period_${period.name}')),
        matching: find.text(period.label.toUpperCase()),
      );
      expect(
        tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
        isFalse,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login and Dashboard open the company privacy policy', (
    tester,
  ) async {
    final h = Harness();
    await h.auth.initialize();
    smallViewport(tester);
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(launcher, (call) async {
      calls.add(call);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(launcher, null));

    await show(tester, h);
    final loginLink = find.text('Privacy Policy');
    await tester.ensureVisible(loginLink);
    await tester.tap(loginLink);
    await tester.pumpAndSettle();

    await h.signIn();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(calls, hasLength(2));
    for (final call in calls) {
      expect(call.method, 'launch');
      expect(
        call.arguments,
        containsPair('url', 'https://privacy.techterrain-it.com/'),
      );
      expect(call.arguments, containsPair('useSafariVC', false));
    }
  });
}
