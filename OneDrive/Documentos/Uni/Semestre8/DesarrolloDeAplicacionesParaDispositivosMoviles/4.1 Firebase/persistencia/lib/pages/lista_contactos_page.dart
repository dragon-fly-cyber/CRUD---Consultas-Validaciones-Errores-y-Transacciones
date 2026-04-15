import 'package:flutter/material.dart';
import '../models/contacto.dart';
import '../dao/contacto_dao.dart';
import '../dao/contacto_dao_impl.dart';

class ListaContactosPage extends StatefulWidget {
  @override
  _ListaContactosPageState createState() => _ListaContactosPageState();
}

class _ListaContactosPageState extends State<ListaContactosPage> {
  final ContactoDao contactoDao = ContactoDaoImpl();
  
  // Controladores para capturar lo que el usuario escribe
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();

  void _refrescarLista() {
    setState(() {}); 
  }

  // Este modal sirve para Crear (si no mandas contacto) o Editar (si mandas contacto)
  void _mostrarFormularioDialog([Contacto? contactoExistente]) {
    // Si vamos a editar, llenamos los campos con los datos actuales
    if (contactoExistente != null) {
      _nombreController.text = contactoExistente.nombre;
      _telefonoController.text = contactoExistente.telefono;
    } else {
      // Si vamos a crear uno nuevo, vaciamos los campos
      _nombreController.clear();
      _telefonoController.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(contactoExistente == null ? 'Nuevo Contacto' : 'Editar Contacto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nombreController,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                controller: _telefonoController,
                decoration: const InputDecoration(labelText: 'Teléfono'),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Cierra el modal sin hacer nada
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Validación básica para no guardar datos vacíos
                if (_nombreController.text.isEmpty || _telefonoController.text.isEmpty) return;

                if (contactoExistente == null) {
                  // CREATE: Guardar nuevo
                  await contactoDao.insert(Contacto(
                    nombre: _nombreController.text,
                    telefono: _telefonoController.text,
                  ));
                } else {
                  // UPDATE: Actualizar existente
                  contactoExistente.nombre = _nombreController.text;
                  contactoExistente.telefono = _telefonoController.text;
                  await contactoDao.update(contactoExistente);
                }

                Navigator.pop(context); // Cierra el modal
                _refrescarLista(); // Actualiza la lista para ver los cambios
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Contactos')),
      body: FutureBuilder<List<Contacto>>(
        future: contactoDao.getAll(),
        builder: (context, snapshot) {
          
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final contactos = snapshot.data ?? [];

          if (contactos.isEmpty) {
            return const Center(child: Text('No hay contactos todavía. ¡Agrega uno!'));
          }

          return ListView.builder(
            itemCount: contactos.length,
            itemBuilder: (context, index) {
              final contacto = contactos[index];
              return ListTile(
                leading: CircleAvatar(child: Text(contacto.nombre[0].toUpperCase())), 
                title: Text(contacto.nombre),
                subtitle: Text(contacto.telefono),
                // Usamos un Row en el trailing para poner dos botones (Editar y Borrar)
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Botón Update
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _mostrarFormularioDialog(contacto),
                    ),
                    // Botón Delete
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await contactoDao.delete(contacto.id!);
                        _refrescarLista();
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      // Botón Create
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormularioDialog(), // Se llama vacío
        child: const Icon(Icons.add),
      ),
    );
  }
}