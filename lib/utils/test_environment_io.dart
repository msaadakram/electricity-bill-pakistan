import 'dart:io' show Platform;

/// True when running under `flutter test` (the test runner sets the
/// `FLUTTER_TEST` environment variable in the VM process).
bool get isTestEnvironment => Platform.environment.containsKey('FLUTTER_TEST');
