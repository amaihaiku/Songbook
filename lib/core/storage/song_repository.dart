import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class SongRepository {
  /// Returns the base directory for all songbooks.
  Future<Directory> getBaseDirectory() async {
    final appDocsDir = await getApplicationDocumentsDirectory();
    final songbooksDir = Directory(p.join(appDocsDir.path, 'Songbooks'));
    if (!await songbooksDir.exists()) {
      await songbooksDir.create(recursive: true);
    }
    return songbooksDir;
  }

  /// Lists all available songbooks (directories).
  Future<List<String>> listSongbooks() async {
    final baseDir = await getBaseDirectory();
    final entities = baseDir.listSync();
    return entities
        .whereType<Directory>()
        .map((e) => p.basename(e.path))
        .toList();
  }

  /// Creates a new songbook folder.
  Future<void> createSongbook(String name) async {
    final baseDir = await getBaseDirectory();
    final dir = Directory(p.join(baseDir.path, name));
    if (!await dir.exists()) {
      await dir.create();
    }
  }

  /// Gets the directory for a specific songbook.
  Future<Directory> getSongbookDirectory(String name) async {
    final baseDir = await getBaseDirectory();
    final dir = Directory(p.join(baseDir.path, name));
    if (!await dir.exists()) {
      await dir.create();
    }
    return dir;
  }

  /// Lists all songs (.pro files) in a specific songbook.
  Future<List<File>> listSongs(String songbookName) async {
    final dir = await getSongbookDirectory(songbookName);
    final entities = dir.listSync();
    return entities
        .whereType<File>()
        .where((e) => e.path.endsWith('.pro'))
        .toList();
  }

  /// Saves a song to a specific songbook.
  Future<void> saveSong(String songbookName, String fileName, String content) async {
    final dir = await getSongbookDirectory(songbookName);
    final file = File(p.join(dir.path, fileName));
    await file.writeAsString(content);
  }

  /// Reads a song.
  Future<String> readSong(File file) async {
    if (await file.exists()) {
      return await file.readAsString();
    }
    throw Exception('File not found');
  }
}
