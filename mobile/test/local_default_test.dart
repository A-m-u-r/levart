import 'package:first/shared/constants/constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a standard build uses the local server by default', () {
    expect(isLocalPreview, isTrue);
  });
}
