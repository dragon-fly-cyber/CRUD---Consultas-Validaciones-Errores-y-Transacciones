import 'package:flutter/material.dart';
import '../models/contacto.dart';
import '../dao/contacto_dao.dart';
import '../dao/contacto_dao_impl.dart';

/// Gestor de estado para la entidad [Contacto].
/// Actúa como el intermediario (ViewModel/Controlador) entre la capa de acceso a datos (DAO)
/// y la interfaz gráfica de usuario, notificando a la UI cuando los datos cambian.
class ContactoProvider extends ChangeNotifier {
  final ContactoDao _dao = ContactoDaoImpl();
  
  List<Contacto> _contactos = [];
  bool _isLoading = true;

  /// Lista actual de contactos cargados en memoria.
  List<Contacto> get contactos => _contactos;
  
  /// Indicador de estado que determina si la aplicación está procesando datos.
  bool get isLoading => _isLoading;

  ContactoProvider() {
    cargarContactos();
  }

  /// Recupera todos los contactos desde la base de datos y actualiza la interfaz.
  Future<void> cargarContactos() async {
    _isLoading = true;
    notifyListeners(); // Avisa a la UI que muestre el indicador de carga

    try {
      _contactos = await _dao.getAll();
    } catch (e) {
      print('Error al cargar contactos: $e');
    } finally {
      _isLoading = false;
      notifyListeners(); // Avisa a la UI que el proceso terminó y ya hay datos
    }
  }

  /// Filtra la lista de contactos en la base de datos según el [query] proporcionado.
  /// Si el [query] está vacío, recarga la lista completa.
  Future<void> buscarContactos(String query) async {
    if (query.isEmpty) {
      await cargarContactos();
      return;
    }
    _contactos = await _dao.searchByName(query);
    notifyListeners();
  }

  /// Inserta un nuevo [Contacto] en la base de datos y refresca la lista.
  Future<void> agregarContacto(Contacto contacto) async {
    await _dao.insert(contacto);
    await cargarContactos(); // Recarga la lista para reflejar el cambio
  }

  /// Ejecuta una transacción masiva para insertar una lista de [nuevosContactos] de forma atómica.
  Future<void> agregarMultiplesContactos(List<Contacto> nuevosContactos) async {
    await _dao.insertarMultiple(nuevosContactos); 
    await cargarContactos();
  }

  /// Actualiza la información de un [Contacto] existente en la base de datos.
  Future<void> actualizarContacto(Contacto contacto) async {
    await _dao.update(contacto);
    await cargarContactos();
  }

  /// Elimina un registro de contacto basándose en su [id] y actualiza la vista.
  Future<void> eliminarContacto(int id) async {
    await _dao.delete(id);
    await cargarContactos();
  }
}