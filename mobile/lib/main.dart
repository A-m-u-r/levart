import 'dart:io';

import 'package:first/app/local_preview_network.dart';
import 'package:first/app/app.dart';
import 'package:first/app/initialize_dependencies.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_config_plus/flutter_config_plus.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:first/shared/constants/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kDebugMode || isLocalPreview) {
    HttpOverrides.global = LocalPreviewHttpOverrides();
  }
  await initializeDependencies();
  if (kDebugMode || isLocalPreview) {
    return runApp(const App());
  } else {
    await SentryFlutter.init(
      (options) {
        options.dsn = FlutterConfigPlus.get("SENTRY_DSN");
        options.tracesSampleRate = 1.0;
      },
      appRunner: () => runApp(const App()),
    );
  }
}
