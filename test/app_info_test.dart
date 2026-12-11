import 'dart:io';

import 'package:billchecker/app_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppInfo.version matches the version in pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*(\S+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec);

    expect(match, isNotNull, reason: 'pubspec.yaml has no version field');
    final pubspecVersion = match!.group(1)!.split('+').first;
    expect(AppInfo.version, pubspecVersion);
  });
}
