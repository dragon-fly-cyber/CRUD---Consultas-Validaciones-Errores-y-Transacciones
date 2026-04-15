import 'package:persistencia/models/contacto.dart';
abstract class ContactoDao { 
  Future<int> insert(Contacto contacto); 
  Future<List<Contacto>> getAll(); 
  Future<int> update(Contacto contacto); 
  Future<int> delete(int id); 
}