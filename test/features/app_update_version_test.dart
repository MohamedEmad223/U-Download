import 'package:flutter_test/flutter_test.dart';
import 'package:u_download/features/app_update/domain/app_update_info.dart';

void main() {
  test('detects newer versions', () {
    expect(isNewerVersion('v1.0.2', '1.0.1'), isTrue);
    expect(isNewerVersion('1.1.0', '1.0.9'), isTrue);
    expect(isNewerVersion('2.0', '1.9.9'), isTrue);
  });

  test('ignores same or older versions', () {
    expect(isNewerVersion('v1.0.1', '1.0.1'), isFalse);
    expect(isNewerVersion('1.0.0', '1.0.1'), isFalse);
    expect(isNewerVersion('garbage', '1.0.1'), isFalse);
  });
}
