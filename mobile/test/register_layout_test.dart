import 'package:dio/dio.dart';
import 'package:first/features/register/ui/register_screen.dart';
import 'package:first/shared/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  testWidgets('registration fits a short screen', (tester) async {
    tester.view.physicalSize = const Size(400, 350);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    GetIt.I.registerSingleton<Dio>(Dio());
    GetIt.I.registerSingleton<AuthRepository>(AuthRepository());
    addTearDown(() => GetIt.I.reset());
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
