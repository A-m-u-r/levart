import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:appmetrica_plugin/appmetrica_plugin.dart';
import 'package:auto_route/auto_route.dart';
import 'package:first/app/router/router.dart';
import 'package:first/shared/widgets/gradient_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_config_plus/flutter_config_plus.dart';
import 'package:first/shared/constants/constants.dart';

@RoutePage()
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashState createState() {
    return SplashState();
  }
}

class SplashState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsFlutterBinding.ensureInitialized().addPostFrameCallback((_) async {
      if (!kDebugMode && !isLocalPreview) {
        await requestTrackingTransparency();
      }
      _load();
    });
  }

  Future<void> requestTrackingTransparency() async {
    if(!Platform.isIOS || Platform.isMacOS){
      initAppMetrica();
      return;
    }

    await Future.delayed(const Duration(milliseconds: 1000));
    final status = await AppTrackingTransparency.trackingAuthorizationStatus;
    if (status == TrackingStatus.notDetermined) {
      await _showTrackingDialog();
      final requestStatus =
          await AppTrackingTransparency.requestTrackingAuthorization();
      if (requestStatus == TrackingStatus.authorized) {
        initAppMetrica();
      }
    }
  }

  initAppMetrica() async {
    final yaApiKey = FlutterConfigPlus.get("YANDEX_APP_METRICA_API_KEY");
    if (yaApiKey == null) {
      throw Exception('YANDEX_APP_METRICA_API_KEY not found');
    }
    final id = await AppTrackingTransparency.getAdvertisingIdentifier();
    await AppMetrica.setUserProfileID(id);
    await AppMetrica.activate(AppMetricaConfig(yaApiKey));
  }

  Future<void> _showTrackingDialog() async {
    await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Дайте доступ к отслеживанию'),
            content: Text(
              'Это нужно для улучшения качества сервиса. Нажмите "Далее',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black),
            ),
            actions: [
              GradientButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Далее'),
              )
            ],
          );
        });
  }

  Future<void> _load() async {
    context.router.replace(const StartRoute());
    /*final token = await GetIt.I<UserManager>().getToken();
    if (context.mounted) {
      if (token == null) {
        context.router.replace(const LoginRoute());
      } else {
        context.router.replace(const StartRoute());
      }
    }*/
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Center(
            child: Image.asset(
      'assets/load_logo.png',
    )));
  }
}
