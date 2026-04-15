import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper { 
  static Database? _db; 
  
  static Future<Database> get database async { 
    if (_db != null) return _db!; 
    _db = await _initDB(); 
    return _db!; 
  } 

  static Future<Database> _initDB() async { 
    final path = join(await getDatabasesPath(), 'app.db'); 
    return openDatabase( 
      path, 
      version: 1, 
      onCreate: (db, version) { 
        db.execute(''' 
          CREATE TABLE contactos( 
            id INTEGER PRIMARY KEY AUTOINCREMENT, 
            nombre TEXT, 
            telefono TEXT 
          ) 
        '''); 
      }, 
    ); 
  } 
}