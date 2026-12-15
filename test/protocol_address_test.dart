import 'package:dr/protocol_address.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only the kind of page reaches the network protocol', () {
    expect(protocolAddress('/students/238382/grades?studentId=1'), '/grades');
    expect(protocolAddress('/users/Alice/private'), '/unknown');
    expect(protocolAddress('https://school/v2/api/auth/login?password=test'),
        '/auth/login');
  });
}
