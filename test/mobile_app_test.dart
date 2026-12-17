import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velainow_mobile_app/main.dart';
import 'package:velainow_mobile_app/screen_catalog.dart';

void main() {
  testWidgets('Every design screen renders at a compact mobile width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    expect(screenCatalog.length, 54);
    expect(screensById.length, screenCatalog.length);

    for (final screen in screenCatalog) {
      await tester.pumpWidget(
        VelaiNowApp(key: ValueKey(screen.id), initialScreen: screen.id),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MobileScreen), findsOneWidget, reason: screen.id);
      expect(tester.takeException(), isNull, reason: screen.id);
    }
  });

  testWidgets('Worker can sign in and submit a demo application', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const VelaiNowApp());
    await tester.pumpAndSettle();

    for (final label in ['Get started', 'Send verification code']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byType(TextField).first, '482610');
    await tester.tap(find.text('Verify and continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Find work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bakery assistant').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply for this job'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit application'));
    await tester.pumpAndSettle();
    expect(find.text('Application sent.'), findsOneWidget);
  });

  testWidgets('Employer can submit a demo job for review', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const VelaiNowApp(initialScreen: 'employer'));
    await tester.pumpAndSettle();

    for (final label in [
      'Create a job',
      'Continue to pay & schedule',
      'Review job post',
      'Submit for review',
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.text('Job submitted.'), findsOneWidget);
  });
}
