import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import 'card.dart';

class CardRepository {
  final dbHelper = DatabaseHelper();
  static const int MAX_CARDS = 6;
  static const int MIN_CARDS = 3;

  Future<List<CardModel>> getUnassignedCards() async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'cards',
      where: 'folderId IS NULL',
    );
    return List.generate(maps.length, (i) => CardModel.fromMap(maps[i]));
  }

  Future<List<CardModel>> getCardsByFolder(int folderId) async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'cards',
      where: 'folderId = ?',
      whereArgs: [folderId],
    );
    return List.generate(maps.length, (i) => CardModel.fromMap(maps[i]));
  }

  Future<int> getCardCountInFolder(int folderId) async {
    final db = await dbHelper.database;
    final count = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM cards WHERE folderId = ?',
      [folderId],
    ));
    return count ?? 0;
  }

  Future<int> assignCardToFolder(CardModel card, int folderId) async {
    final count = await getCardCountInFolder(folderId);

    if (count >= MAX_CARDS) {
      throw Exception("This folder can only hold $MAX_CARDS cards.");
    }

    final db = await dbHelper.database;
    
    return db.update(
      'cards',
      {
        'folderId': folderId,
        'name': card.name,
        'suit': card.suit,
      },
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }

  Future<int> updateCard(CardModel card) async {
    final db = await dbHelper.database;
    return db.update(
      'cards',
      card.toMap(),
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }

  Future<int> removeCardFromFolder(int cardId) async {
    final db = await dbHelper.database;
    return db.update(
      'cards',
      {'folderId': null}, 
      where: 'id = ?',
      whereArgs: [cardId],
    );
  }
}