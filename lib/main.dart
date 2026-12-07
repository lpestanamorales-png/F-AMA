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
    final db = await DatabaseHelper().database;
    final resultado = await db.query('productos', orderBy: 'nombre ASC');
    setState(() {
      _productos = resultado;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventario')),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _productos.isEmpty
              ? const Center(
                  child: Text('No hay productos todavía.\n(El formulario para añadir vendrá después)'),
                )
              : ListView.builder(
                  itemCount: _productos.length,
                  itemBuilder: (context, index) {
                    final p = _productos[index];
                    return ListTile(
                      title: Text(p['nombre']),
                      subtitle: Text('Stock: ${p['stock']} ${p['unidad']}'),
                      trailing: Text('\$${p['precio_venta']}'),
                    );
                  },
                ),
    );
  }
}
