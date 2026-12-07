import 'package:flutter/material.dart';
import 'db/database_helper.dart';

void main() {
  runApp(const FerreteriaApp());
}

class FerreteriaApp extends StatelessWidget {
  const FerreteriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ferretería',
      theme: ThemeData(primarySwatch: Colors.brown),
      home: const PantallaInventario(),
    );
  }
}

class PantallaInventario extends StatefulWidget {
  const PantallaInventario({super.key});

  @override
  State<PantallaInventario> createState() => _PantallaInventarioState();
}

class _PantallaInventarioState extends State<PantallaInventario> {
  List<Map<String, dynamic>> _productos = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  Future<void> _cargarProductos() async {
    setState(() => _cargando = true);
    final db = await DatabaseHelper().database;
    final resultado = await db.query('productos', orderBy: 'nombre ASC');
    setState(() {
      _productos = resultado;
      _cargando = false;
    });
  }

  // Función que abre el formulario y recarga la lista al volver
  void _abrirFormulario() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FormularioProducto()),
    );
    _cargarProductos(); // Recarga la lista cuando volvemos del formulario
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventario')),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _productos.isEmpty
              ? const Center(
                  child: Text('No hay productos todavía.\nToca el botón + para añadir uno.'),
                )
              : ListView.builder(
                  itemCount: _productos.length,
                  itemBuilder: (context, index) {
                    final p = _productos[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(p['nombre'][0].toUpperCase()),
                      ),
                      title: Text(p['nombre']),
                      subtitle: Text('Stock: ${p['stock']} ${p['unidad']}'),
                      trailing: Text(
                        '\$${p['precio_venta']}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    );
                  },
                ),
      // Aquí agregamos el botón flotante "+"
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormulario,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// --- NUEVA PANTALLA PARA AÑADIR PRODUCTOS ---
class FormularioProducto extends StatefulWidget {
  const FormularioProducto({super.key});

  @override
  State<FormularioProducto> createState() => _FormularioProductoState();
}

class _FormularioProductoState extends State<FormularioProducto> {
  final _nombreController = TextEditingController();
  final _precioController = TextEditingController();
  final _stockController = TextEditingController();

  Future<void> _guardarProducto() async {
    if (_nombreController.text.isEmpty || _precioController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El nombre y el precio son obligatorios')),
      );
      return;
    }

    final nuevoProducto = {
      'nombre': _nombreController.text,
      'precio_venta': double.parse(_precioController.text),
      'stock': double.tryParse(_stockController.text) ?? 0,
      'unidad': 'unidad',
    };

    await DatabaseHelper().insertarProducto(nuevoProducto);
    
    if (mounted) {
      Navigator.pop(context); // Vuelve a la pantalla anterior
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo Producto')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nombreController,
              decoration: const InputDecoration(labelText: 'Nombre del producto'),
            ),
            TextField(
              controller: _precioController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Precio de venta (\$)'),
            ),
            TextField(
              controller: _stockController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Cantidad inicial en stock'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _guardarProducto,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Guardar Producto'),
            ),
          ],
        ),
      ),
    );
  }
}
