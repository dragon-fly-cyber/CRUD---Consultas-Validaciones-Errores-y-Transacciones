import '../models/contacto.dart';

/// Interfaz que define el contrato para las operaciones de base de datos
/// relacionadas con la entidad [Contacto].
abstract class ContactoDao { 
  /// Inserta un nuevo [Contacto] en la base de datos.
  /// Retorna el ID del registro insertado.
  Future<int> insert(Contacto contacto); 

  /// Inserta una lista de [Contacto] de forma masiva optimizada (Batch/Transacción).
  Future<void> insertarMultiple(List<Contacto> contactos);
  
  /// Recupera todos los contactos almacenados en la base de datos.
  Future<List<Contacto>> getAll(); 
  
  /// Actualiza los datos de un [Contacto] existente.
  /// Retorna el número de filas afectadas.
  Future<int> update(Contacto contacto); 
  
  /// Elimina un [Contacto] específico mediante su [id].
  /// Retorna el número de filas afectadas.
  Future<int> delete(int id); 
  
  /// Busca contactos cuyo nombre o teléfono coincidan parcialmente con el [query].
  Future<List<Contacto>> searchByName(String query); 
}