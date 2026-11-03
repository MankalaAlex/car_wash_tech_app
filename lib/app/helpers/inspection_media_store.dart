import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'shared_preferences.dart';

/// Persists car-inspection photos (before / after wash) so they are not lost
/// when the app is closed or killed by the OS.
///
/// Picked files usually live in a temporary/cache directory which the system
/// may wipe at any time. Every picked file is therefore **copied** into the
/// app's documents directory, and the resulting paths are stored in
/// SharedPreferences (keyed by booking id + type). On screen open the paths are
/// read back and only the files that still exist are restored.
class InspectionMediaStore {
  InspectionMediaStore._();

  static const String _rootFolder = 'inspection_media';

  static String _prefsKey(String bookingId, String type) =>
      'inspection_${type.toUpperCase()}_images_$bookingId';

  static Future<Directory> _folder(String bookingId, String type) async {
    final root = await getApplicationDocumentsDirectory();
    final sep = Platform.pathSeparator;
    final dir = Directory(
      '${root.path}$sep$_rootFolder$sep$bookingId'
      '$sep${type.toUpperCase()}',
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Copies [source] into permanent storage and returns the stored copy.
  static Future<File> persist(
    File source, {
    required String bookingId,
    required String type,
  }) async {
    final dir = await _folder(bookingId, type);
    final sep = Platform.pathSeparator;
    final ext =
        source.path.split('.').length > 1 ? source.path.split('.').last : 'jpg';
    final name = '${DateTime.now().microsecondsSinceEpoch}.$ext';
    return source.copy('${dir.path}$sep$name');
  }

  /// Saves the current list of paths for this booking/section.
  static Future<void> savePaths({
    required String bookingId,
    required String type,
    required List<String> paths,
  }) async {
    await SharedPrefsHelper.setList(_prefsKey(bookingId, type), paths);
  }

  /// Reads the saved paths and returns only the files that still exist.
  static Future<List<File>> load({
    required String bookingId,
    required String type,
  }) async {
    final paths = await SharedPrefsHelper.getList(
      _prefsKey(bookingId, type),
    );

    final files = <File>[];
    for (final path in paths) {
      final file = File(path);
      if (await file.exists()) files.add(file);
    }

    // Prune stale paths (file deleted by the OS or by the user).
    if (files.length != paths.length) {
      await savePaths(
        bookingId: bookingId,
        type: type,
        paths: files.map((f) => f.path).toList(),
      );
    }

    return files;
  }

  /// Deletes a single stored file (never a user gallery/camera original,
  /// because everything kept here is our own copy).
  static Future<void> removeFile(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Ignore: worst case an orphan file stays in the app folder.
    }
  }

  /// Clears the saved draft for one section (used after a successful upload).
  static Future<void> clear({
    required String bookingId,
    required String type,
  }) async {
    final files = await load(bookingId: bookingId, type: type);
    for (final file in files) {
      await removeFile(file);
    }
    await SharedPrefsHelper.setList(_prefsKey(bookingId, type), <String>[]);
  }
}
