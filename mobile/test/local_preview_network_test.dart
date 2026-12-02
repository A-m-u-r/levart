import 'package:first/app/local_preview_network.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('local API is reachable while external requests are blocked', () {
    expect(localPreviewProxy(Uri.parse('http://10.0.2.2:8080/dev')), 'DIRECT');
    expect(localPreviewProxy(Uri.parse('https://example.com/')), 'PROXY 127.0.0.1:9');
    expect(localPreviewProxy(Uri.parse('http://10.0.2.2:8081/')), 'PROXY 127.0.0.1:9');
  });
}
