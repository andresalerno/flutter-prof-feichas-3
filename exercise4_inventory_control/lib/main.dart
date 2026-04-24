import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

void main() {
  runApp(const InventoryApp());
}

class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Controle de Estoque',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const InventoryPage(),
    );
  }
}

class InventoryDatabase {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'inventory.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE products ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'name TEXT NOT NULL, '
          'quantity INTEGER NOT NULL'
          ')',
        );
      },
    );
    return _db!;
  }

  static Future<void> insertProduct(String name, int quantity) async {
    final db = await database;
    await db.insert('products', {'name': name, 'quantity': quantity});
  }

  static Future<List<Map<String, dynamic>>> getAllProducts() async {
    final db = await database;
    return db.query('products', orderBy: 'name ASC');
  }

  static Future<void> updateQuantity(int id, int quantity) async {
    final db = await database;
    await db.update('products', {'quantity': quantity},
        where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> deleteProduct(int id) async {
    final db = await database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  List<Map<String, dynamic>> _products = [];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final products = await InventoryDatabase.getAllProducts();
    setState(() => _products = products);
  }

  Future<void> _addProduct() async {
    final name = _nameController.text.trim();
    final qty = int.tryParse(_quantityController.text.trim());

    if (name.isEmpty || qty == null || qty < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha nome e quantidade válida.')),
      );
      return;
    }

    await InventoryDatabase.insertProduct(name, qty);
    _nameController.clear();
    _quantityController.clear();
    await _loadProducts();
  }

  Future<void> _deleteProduct(int id) async {
    await InventoryDatabase.deleteProduct(id);
    await _loadProducts();
  }

  void _showEditDialog(Map<String, dynamic> product) {
    final controller = TextEditingController(
        text: (product['quantity'] as int).toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Editar: ${product['name']}'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nova Quantidade',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final qty = int.tryParse(controller.text.trim());
              if (qty != null && qty >= 0) {
                await InventoryDatabase.updateQuantity(
                    product['id'] as int, qty);
                await _loadProducts();
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle de Estoque'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nome do Produto',
                        prefixIcon: Icon(Icons.inventory_2),
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        labelText: 'Quantidade',
                        prefixIcon: Icon(Icons.numbers),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _addProduct,
                        icon: const Icon(Icons.add),
                        label: const Text('Cadastrar Produto'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_products.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${_products.length} produto(s) cadastrado(s)',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: _products.isEmpty
                ? const Center(
                    child: Text('Nenhum produto cadastrado.',
                        style: TextStyle(color: Colors.grey)),
                  )
                : ListView.builder(
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      final product = _products[index];
                      final qty = product['quantity'] as int;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: qty == 0
                              ? Colors.red.shade100
                              : Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                          child: const Icon(Icons.inventory_2),
                        ),
                        title: Text(product['name'] as String),
                        subtitle: Text(
                          qty == 0 ? 'Sem estoque' : 'Qtd: $qty',
                          style: TextStyle(
                            color: qty == 0 ? Colors.red : Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showEditDialog(product),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red),
                              onPressed: () =>
                                  _deleteProduct(product['id'] as int),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
