// Whether the app is running under `flutter test`.
//
// Kept web-safe via conditional imports: `dart:io` is unavailable on the
// web, where this is always false.
export 'test_environment_stub.dart'
    if (dart.library.io) 'test_environment_io.dart';
