import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';

void main() => runApp(MeuAppFinanceiro());

class MeuAppFinanceiro extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'meu_app_financeiro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1A8E66),
        scaffoldBackgroundColor: const Color(0xFFF5F5F2),
      ),
      home: const HomeScreen(),
    );
  }
}

// --- DATABASE HELPER ---
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('finance.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    return await openDatabase(join(dbPath, filePath), version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT, amount REAL, date TEXT, category TEXT
      )
    ''');
  }
}

// --- INTERFACE PRINCIPAL ---
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  final Color emerald = const Color(0xFF1A8E66);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildCategoryList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: emerald,
        onPressed: () {},
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 30),
      decoration: BoxDecoration(
        color: emerald,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30), 
          bottomRight: Radius.circular(30)
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Meu Controle", style: TextStyle(color: Colors.white70, fontSize: 16)),
          SizedBox(height: 5),
          Text("R\$ 0,00", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCategoryList() {
    final Map<String, List<String>> groups = {
      "MORADIA E FIXOS": ["Aluguel", "Financiamentos", "Cartão", "Limite"],
      "CONTAS DA CASA": ["Internet e TV", "Água e Energia", "Telefone", "Gás"],
      "ALIMENTAÇÃO": ["Mercado", "Lanches", "Restaurantes", "Delivery"],
    };

    return ListView(
      padding: const EdgeInsets.all(20),
      children: groups.entries.map((entry) => _buildGroup(entry.key, entry.value)).toList(),
    );
  }

  Widget _buildGroup(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(title, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.5,
          children: items.map((item) => Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text(item, style: const TextStyle(fontSize: 13))),
          )).toList(),
        ),
      ],
    );
  }
}