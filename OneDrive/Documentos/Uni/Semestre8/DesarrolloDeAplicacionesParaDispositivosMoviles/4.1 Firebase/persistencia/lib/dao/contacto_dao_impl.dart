import '../models/contacto.dart';
import '../services/database_helper.dart'; 
import 'contacto_dao.dart';

class ContactoDaoImpl implements ContactoDao {
  
  // CREATE - Insertar
  @override
  Future<int> insert(Contacto contacto) async {
    final db = await DatabaseHelper.database;
    return await db.insert('contactos', contacto.toMap());
  }

  // READ - Obtener todos
  @override
  Future<List<Contacto>> getAll() async {
    final db = await DatabaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('contactos');
    
    // Convertimos los Mapas de SQLite a Objetos de Dart
    return maps.map((e) => Contacto.fromMap(e)).toList();
  }

  // UPDATE - Actualizar
  @override
  Future<int> update(Contacto contacto) async {
    final db = await DatabaseHelper.database;
    return await db.update(
      'contactos',
      contacto.toMap(),
      where: 'id = ?',
      whereArgs: [contacto.id],
    );
  }

  // DELETE - Eliminar
  @override
  Future<int> delete(int id) async {
    final db = await DatabaseHelper.database;
    return await db.delete(
      'contactos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}