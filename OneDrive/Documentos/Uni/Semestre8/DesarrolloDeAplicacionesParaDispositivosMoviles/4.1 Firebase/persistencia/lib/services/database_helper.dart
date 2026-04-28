import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Clase Singleton encargada de gestionar la conexión y 
/// configuración inicial de la base de datos SQLite.
class DatabaseHelper { 
  static Database? _db; 
  
  /// Devuelve la instancia activa de la base de datos. 
  /// Si no existe, la inicializa.
  static Future<Database> get database async { 
    if (_db != null) return _db!; 
    _db = await _initDB(); 
    return _db!; 
  } 

  static Future<Database> _initDB() async { 
    final path = join(await getDatabasesPath(), 'app.db'); 
    return openDatabase( 
      path, 
      version: 2, 
      onCreate: (db, version) { 
        _crearTabla(db);
      }, 
      onUpgrade: (db, oldVersion, newVersion) async {
        // Se gestionan las migraciones de esquema para evitar pérdida de datos.
        if (oldVersion < 2) {
          // TODO: Implementar sentencias ALTER TABLE aquí si el modelo cambia en el futuro.
          print('Migración a versión $newVersion ejecutada correctamente.');
        }
      }
    ); 
  }

  /// Define y ejecuta la estructura inicial de la tabla [contactos].
  static void _crearTabla(Database db) {
    db.execute(''' 
      CREATE TABLE contactos( 
        id INTEGER PRIMARY KEY AUTOINCREMENT, 
        nombre TEXT NOT NULL, 
        telefono TEXT NOT NULL 
      ) 
    ''');
  }
}