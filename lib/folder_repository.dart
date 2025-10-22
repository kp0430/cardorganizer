import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import 'folder.dart';

class FolderRepository {
  final dbHelper = DatabaseHelper();
  Future<List<Folder>> getAllFolders() async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        f.*, 
        COUNT(c.id) as cardCount,
        (SELECT imageUrl FROM cards WHERE folderId = f.id ORDER BY createdAt LIMIT 1) as previewImage
      FROM folders f
      LEFT JOIN cards c ON f.id = c.folderId
      GROUP BY f.id
    ''');
    return List.generate(maps.length, (i){
      final folder = Folder.fromMap(maps[i]);
      folder.cardCount = maps[i]['cardCount'] as int;
      return folder;
    });
  }
  Future<void> deleteFolder(int folderId) async {
    final db = await dbHelper.database;

    await db.transaction((txn) async {
      await txn.delete(
        'cards',
        where: 'folderId = ?',
        whereArgs: [folderId],
      );

      await txn.delete(
        'folders',
        where: 'id = ?',
        whereArgs: [folderId],
      );
    });
  }
}