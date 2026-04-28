/// Modelo de datos que representa un contacto en el sistema.
class Contacto { 
  int? id; 
  String nombre; 
  String telefono; 
 
  Contacto({ 
    this.id, 
    required this.nombre, 
    required this.telefono, 
  }); 
 
  /// Convierte la instancia actual a un [Map] para facilitar 
  /// su inserción o actualización en la base de datos (SQLite).
  Map<String, dynamic> toMap() { 
    return { 
      'id': id, 
      'nombre': nombre, 
      'telefono': telefono, 
    }; 
  } 
 
  /// Crea una instancia de [Contacto] a partir de un [Map] 
  /// recuperado desde la base de datos.
  factory Contacto.fromMap(Map<String, dynamic> map) { 
    return Contacto( 
      id: map['id'], 
      nombre: map['nombre'], 
      telefono: map['telefono'], 
    ); 
  } 
}