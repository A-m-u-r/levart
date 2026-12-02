import 'dart:io';

String localPreviewProxy(Uri uri) {
  if (uri.scheme == 'http' && uri.host == '10.0.2.2' && uri.port == 8080) {
    return 'DIRECT';
  }
  return 'PROXY 127.0.0.1:9';
}

class LocalPreviewHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.findProxy = localPreviewProxy;
    return client;
  }
}
