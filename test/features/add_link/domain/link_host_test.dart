import 'package:flutter_test/flutter_test.dart';

import 'package:linkvault/features/add_link/domain/link_host.dart';

void main() {
  test('shows the domain without www', () {
    expect(linkHostOf('https://www.theverge.com/tech/1'), 'theverge.com');
    expect(linkHostOf('example.com/a?b=c'), 'example.com');
  });

  test('keeps text that is not an address', () {
    expect(linkHostOf('  not a link  '), 'not a link');
  });
}
