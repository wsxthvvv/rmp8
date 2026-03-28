import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:prakt8_shop/screens/cart_tab.dart';
import 'package:prakt8_shop/screens/catalog_tab.dart';
import 'package:prakt8_shop/screens/notes_tab.dart';
import 'package:prakt8_shop/services/notes_repository.dart';
import 'package:prakt8_shop/services/shop_repository.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.repository});

  final ShopRepository repository;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  late final NotesRepository _notesRepository = NotesRepository();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await widget.repository.ensureDemoCatalogUpToDate();
      } catch (e) {
        debugPrint('ensureDemoCatalogUpToDate: $e');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Не удалось обновить каталог: $e\n'
              'Проверьте правила Firestore: delete для products и запись в _meta.',
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Ошибка: пользователь не найден')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Практическая работа №8'),
        actions: [
          IconButton(
            tooltip: 'Выйти',
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          CatalogTab(repository: widget.repository, uid: uid),
          CartTab(repository: widget.repository, uid: uid),
          NotesTab(repository: _notesRepository),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.store_outlined),
            selectedIcon: Icon(Icons.store),
            label: 'Каталог',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Корзина',
          ),
          NavigationDestination(
            icon: Icon(Icons.note_alt_outlined),
            selectedIcon: Icon(Icons.note_alt),
            label: 'Заметки',
          ),
        ],
      ),
    );
  }
}
