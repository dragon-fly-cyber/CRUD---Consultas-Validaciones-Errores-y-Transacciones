import '../models/contacto.dart';
import '../services/database_helper.dart';
import 'contacto_dao.dart';
import '../exceptions/app_exceptions.dart';

/// Implementación de [ContactoDao] que gestiona las operaciones CRUD
/// utilizando SQLite como motor de base de datos local.
class ContactoDaoImpl implements ContactoDao {
  
  /// Valida las reglas de negocio de un [Contacto] antes de interactuar con la base de datos.
  /// Lanza una [ValidacionException] si los datos son inválidos.
  void _validarContacto(Contacto contacto) {
    if (contacto.nombre.trim().isEmpty) {
      throw ValidacionException('El nombre es obligatorio');
    }

    final telefonoLimpiado = contacto.telefono.trim();

    if (telefonoLimpiado.length < 8) {
      throw ValidacionException('El teléfono debe tener al menos 8 dígitos');
    }

    final regexNumeros = RegExp(r'^[0-9]+$');
    if (!regexNumeros.hasMatch(telefonoLimpiado)) {
      throw ValidacionException('El teléfono solo debe contener números');
    }
  }

  /// Inserta un nuevo [Contacto] en la base de datos.
  @override
  Future<int> insert(Contacto contacto) async {
    try {
      _validarContacto(contacto);
      final db = await DatabaseHelper.database;
      return await db.insert('contactos', contacto.toMap());
    } on ValidacionException {
      rethrow; 
    } catch (e) {
      print('Error al insertar el contacto: $e');
      throw BaseDatosException('No se pudo guardar el contacto en el sistema');
    }
  }

  /// Inserta una lista de [Contacto] optimizando la operación mediante un Batch.
  /// Si un contacto falla, la transacción completa se cancela de forma atómica.
  @override
  Future<void> insertarMultiple(List<Contacto> contactos) async {
    try {
      final db = await DatabaseHelper.database;
      final batch = db.batch();

      for (var contacto in contactos) {
        _validarContacto(contacto); 
        batch.insert('contactos', contacto.toMap());
      }

      // Se utiliza noResult: true para optimizar el rendimiento de la transacción
      await batch.commit(noResult: true); 
    } on ValidacionException {
      rethrow;
    } catch (e) {
      print('Error en la transacción múltiple (Batch): $e');
      throw BaseDatosException('Fallo al insertar el lote de contactos. Operación cancelada');
    }
  }

  /// Recupera todos los registros de la tabla contactos.
  @override
  Future<List<Contacto>> getAll() async {
    try {
      final db = await DatabaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query('contactos');
      return maps.map((e) => Contacto.fromMap(e)).toList();
    } catch (e) {
      print('Error al obtener todos los contactos: $e');
      throw BaseDatosException('No se pudieron cargar los contactos');
    }
  }

  /// Actualiza la información de un [Contacto] existente basándose en su ID.
  @override
  Future<int> update(Contacto contacto) async {
    try {
      _validarContacto(contacto);
      final db = await DatabaseHelper.database;
      return await db.update(
        'contactos',
        contacto.toMap(),
        where: 'id = ?',
        whereArgs: [contacto.id],
      );
    } on ValidacionException {
      rethrow;
    } catch (e) {
      print('Error al actualizar el contacto: $e');
      throw BaseDatosException('No se pudo actualizar el contacto');
    }
  }

  /// Elimina un [Contacto] de la base de datos basándose en su ID.
  @override
  Future<int> delete(int id) async {
    try {
      final db = await DatabaseHelper.database;
      return await db.delete('contactos', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      print('Error al eliminar el contacto: $e');
      throw BaseDatosException('No se pudo eliminar el contacto');
    }
  }

  /// Filtra los contactos cuyo nombre o teléfono coincidan parcialmente con el [query].
  @override
  Future<List<Contacto>> searchByName(String query) async {
    try {
      final db = await DatabaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'contactos',
        where: 'nombre LIKE ? OR telefono LIKE ?', 
        whereArgs: ['%$query%', '%$query%'], 
      );
      return maps.map((e) => Contacto.fromMap(e)).toList();
    } catch (e) {
      print('Error en la búsqueda: $e');
      throw BaseDatosException('No se pudo realizar la búsqueda');
    }
  }
}