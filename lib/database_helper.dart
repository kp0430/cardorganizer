import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'folder.dart';
import 'card.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'card_organizer.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE folders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        previewImage TEXT,
        createdAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE cards(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        suit TEXT,
        imageUrl TEXT,
        folderId INTEGER,
        createdAt TEXT,
        FOREIGN KEY (folderId) REFERENCES folders (id) 
      )
    ''');

    final foldersToInsert = [
      Folder(name: 'Hearts', createdAt: DateTime.now()),
      Folder(name: 'Spades', createdAt: DateTime.now()),
      Folder(name: 'Diamonds', createdAt: DateTime.now()),
      Folder(name: 'Clubs', createdAt: DateTime.now()),
    ];
    
    for (var folder in foldersToInsert) {
      await db.insert('folders', folder.toMap());
    }
    /* Using the deck of cards api, the deck of cards has a pattern where 
  A = 1, 2-9 are numbers,
   0 is 10, and J , Q, K 
  are represented as J Q K respectively.

  THE URLS can be accesed via ...img/AH.png (ace of hearts)
                              ...img/2S.png (2 of spade) and so on
  */

    final suits = {
      'Hearts': 'H',
      'Spades': 'S',
      'Diamonds': 'D',
      'Clubs': 'C',
    };

    final values = {
      1: 'A',
      10: '0',
      11: 'J',
      12: 'Q',
      13: 'K',
    };

    for (var suit in suits.keys) {
      final suitCode = suits[suit]!;

      for (int i = 1; i <= 13; i++) {
        final valueCode = values[i] ?? i.toString();
        final code = '$valueCode$suitCode';
        final imageUrl = 'https://deckofcardsapi.com/static/img/$code.png';
        
       String cardName;
        switch (i) {
          case 1:
            cardName = 'Ace of $suit';
            break;
          case 11:
            cardName = 'Jack of $suit';
            break;
          case 12:
            cardName = 'Queen of $suit';
            break;
          case 13:
            cardName = 'King of $suit';
            break;
          default:
            cardName = '$i of $suit';
        }

        final card = CardModel(
          name: cardName,
          suit: suit,
          imageUrl: imageUrl,
          folderId: null, 
          createdAt: DateTime.now(),
        );

        await db.insert('cards', card.toMap());
      }
    }
  }
}