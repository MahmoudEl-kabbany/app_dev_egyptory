import 'dart:async';

import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

FirebaseException fb(String code) => FirebaseException(plugin: 'cloud_firestore', code: code, message: 'raw $code');

void main() {
  test('Firebase and network errors map to friendly kinds', () {
    expect(errorKind(fb('permission-denied')), AppErrorKind.permission);
    expect(errorKind(FirebaseException(plugin: 'firebase_storage', code: 'unauthorized')), AppErrorKind.permission);
    expect(errorKind(fb('unavailable')), AppErrorKind.network);
    expect(errorKind(fb('not-found')), AppErrorKind.notFound);
    expect(errorKind(fb('resource-exhausted')), AppErrorKind.busy);
    expect(errorKind(fb('unauthenticated')), AppErrorKind.signIn);
    expect(errorKind(TimeoutException('slow')), AppErrorKind.timeout);
    expect(errorKind(StateError('boom')), AppErrorKind.generic);
  });

  Widget app(Widget home) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: home),
      );

  testWidgets('ErrorView shows a friendly message, not the raw error', (tester) async {
    await tester.pumpWidget(app(ErrorView(error: fb('permission-denied'), onRetry: () {})));
    expect(find.text("You don't have access to this. It may be private, or your access changed."), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('[cloud_firestore/'), findsNothing); // raw text only under "Details"
  });

  testWidgets('showErrorSnackBar shows the friendly message', (tester) async {
    await tester.pumpWidget(app(Builder(
      builder: (context) => TextButton(
        onPressed: () => showErrorSnackBar(ScaffoldMessenger.of(context), fb('unavailable')),
        child: const Text('go'),
      ),
    )));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('No connection. Check your internet and try again.'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
  });
}
