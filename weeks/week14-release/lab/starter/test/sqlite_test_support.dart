import 'dart:ffi';
import 'dart:io';

import 'package:sqlite3/open.dart';

/// The drift tests run SQLite on the computer that runs `flutter test`,
/// not on a phone, so the computer must have the SQLite library.
///
/// - Linux: the sqlite3 package looks for `libsqlite3.so`, which only
///   exists when the development package (libsqlite3-dev) is installed.
///   This function falls back to the runtime library name, so the tests
///   run on any machine that has SQLite itself.
/// - Windows: the sqlite3 package tries `sqlite3.dll` (in the folders
///   Windows searches for libraries, for example a folder on the PATH)
///   and then `winsqlite3.dll`, which comes with Windows 10 and 11.
///   Nothing to install in the usual case.
/// - macOS: the sqlite3 package uses the SQLite that comes with macOS.
///
/// If a test stops with "Failed to load dynamic library", see "Database"
/// in guides/troubleshooting.md.
void configureSqliteForTests() {
  if (!Platform.isLinux) return;
  open.overrideFor(OperatingSystem.linux, () {
    try {
      return DynamicLibrary.open('libsqlite3.so');
    } on ArgumentError {
      return DynamicLibrary.open('libsqlite3.so.0');
    }
  });
}
