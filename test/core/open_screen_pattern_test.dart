import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tibyan/core/router/app_router.dart';

void main() {
  testWidgets('the open screen is named by its pattern, without values', (
    tester,
  ) async {
    Widget page(BuildContext _, GoRouterState _) => const SizedBox();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: page,
          routes: [GoRoute(path: 'search/:words', builder: page)],
        ),
        GoRoute(path: '/other', builder: page),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    String open() =>
        openScreenPattern(router.routerDelegate.currentConfiguration);

    expect(open(), '/');
    router.go('/search/secret?q=1');
    await tester.pumpAndSettle();
    expect(open(), '/search/:words');
    router.go('/');
    unawaited(router.push('/other?q=1'));
    await tester.pumpAndSettle();
    expect(open(), '/other');
    router.pop();
    await tester.pumpAndSettle();
    expect(open(), '/');
  });
}
