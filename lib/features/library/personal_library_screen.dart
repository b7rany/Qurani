import 'package:flutter/material.dart';

import '../../core/database/qurani_database.dart';

class PersonalLibraryScreen extends StatefulWidget {
  const PersonalLibraryScreen({super.key});

  @override
  State<PersonalLibraryScreen> createState() => _PersonalLibraryScreenState();
}

class _PersonalLibraryScreenState extends State<PersonalLibraryScreen>
    with SingleTickerProviderStateMixin {
  final _db = QuraniDatabase.instance;
  late final TabController _tabs;
  bool _busy = false;
  List<Map<String, Object?>> _bookmarks = [];
  List<Map<String, Object?>> _favoriteLists = [];
  List<Map<String, Object?>> _collections = [];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _reload();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final values = await Future.wait([
      _db.getBookmarks(),
      _db.getFavoriteLists(),
      _db.getCollections(),
    ]);
    if (!mounted) return;
    setState(() {
      _bookmarks = values[0];
      _favoriteLists = values[1];
      _collections = values[2];
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      await _reload();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر حفظ التغيير: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askText(String title, String hint) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }

  Future<(int, int)?> _askVerse() async {
    final surah = TextEditingController();
    final ayah = TextEditingController();
    final value = await showDialog<(int, int)>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة آية'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: surah,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'رقم السورة (1–114)'),
            ),
            TextField(
              controller: ayah,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'رقم الآية'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              final s = int.tryParse(surah.text);
              final a = int.tryParse(ayah.text);
              if (s == null || a == null || s < 1 || s > 114 || a < 1) return;
              Navigator.pop(context, (s, a));
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
    surah.dispose();
    ayah.dispose();
    return value;
  }

  Future<void> _addBookmark() async {
    final verse = await _askVerse();
    if (verse == null) return;
    await _run(() async {
      await _db.addBookmark(surahNumber: verse.$1, ayahNumber: verse.$2);
    });
  }

  Future<void> _createFavoriteList() async {
    final name = await _askText('قائمة مفضلة جديدة', 'مثال: آيات الصبر');
    if (name == null) return;
    await _run(() async {
      await _db.createFavoriteList(name);
    });
  }

  Future<void> _createCollection() async {
    final name = await _askText('مجموعة آيات جديدة', 'اسم المجموعة');
    if (name == null) return;
    await _run(() async {
      await _db.createCollection(name);
    });
  }

  Future<void> _addToFavoriteList(int listId) async {
    final verse = await _askVerse();
    if (verse == null) return;
    await _run(() async {
      await _db.addVerseToFavoriteList(
        listId: listId,
        surahNumber: verse.$1,
        ayahNumber: verse.$2,
      );
    });
  }

  Future<void> _addToCollection(int collectionId) async {
    final verse = await _askVerse();
    if (verse == null) return;
    await _run(() async {
      await _db.addVerseToCollection(
        collectionId: collectionId,
        surahNumber: verse.$1,
        ayahNumber: verse.$2,
      );
    });
  }

  Widget _verseLabel(Map<String, Object?> row) {
    return ListTile(
      dense: true,
      title: Text('سورة ${row['surah_number']} — الآية ${row['ayah_number']}'),
      leading: const Icon(Icons.menu_book_outlined),
    );
  }

  Widget _empty(String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      );

  Widget _bookmarksTab() {
    if (_bookmarks.isEmpty) return _empty('لا توجد علامات مرجعية بعد. أضف موضعاً للعودة إليه لاحقاً.');
    return ListView.builder(
      itemCount: _bookmarks.length,
      itemBuilder: (context, index) {
        final row = _bookmarks[index];
        return Card(
          child: ListTile(
            title: Text('سورة ${row['surah_number']} — الآية ${row['ayah_number']}'),
            subtitle: row['note'] == null ? null : Text(row['note'].toString()),
            trailing: IconButton(
              tooltip: 'حذف العلامة',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _run(() async {
                await _db.removeBookmark(row['id'] as int);
              }),
            ),
          ),
        );
      },
    );
  }

  Widget _favoriteListsTab() {
    return ListView(
      children: [
        if (_favoriteLists.isEmpty)
          _empty('أنشئ قوائم مفضلة متعددة، واجعل لكل قائمة موضوعاً خاصاً بها.')
        else
          for (final list in _favoriteLists)
            Card(
              child: ExpansionTile(
                leading: const Icon(Icons.favorite_outline),
                title: Text(list['name'].toString()),
                subtitle: const Text('قائمة مستقلة للآيات المفضلة'),
                children: [
                  FutureBuilder<List<Map<String, Object?>>>(
                    future: _db.getFavoriteListItems(list['id'] as int),
                    builder: (context, snapshot) {
                      final items = snapshot.data ?? const [];
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: LinearProgressIndicator(),
                        );
                      }
                      if (items.isEmpty) return const ListTile(title: Text('القائمة فارغة'));
                      return Column(
                        children: [
                          for (final item in items)
                            _verseLabel(item),
                        ],
                      );
                    },
                  ),
                  TextButton.icon(
                    onPressed: () => _addToFavoriteList(list['id'] as int),
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة آية'),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _collectionsTab() {
    if (_collections.isEmpty) return _empty('أنشئ مجموعاتك الخاصة لتجميع الآيات حسب الموضوع أو الغرض.');
    return ListView(
      children: [
        for (final collection in _collections)
          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.folder_outlined),
              title: Text(collection['name'].toString()),
              children: [
                FutureBuilder<List<Map<String, Object?>>>(
                  future: _db.getCollectionItems(collection['id'] as int),
                  builder: (context, snapshot) {
                    final items = snapshot.data ?? const [];
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(12),
                        child: LinearProgressIndicator(),
                      );
                    }
                    if (items.isEmpty) return const ListTile(title: Text('لا توجد آيات في هذه المجموعة'));
                    return Column(children: [for (final item in items) _verseLabel(item)]);
                  },
                ),
                TextButton.icon(
                  onPressed: () => _addToCollection(collection['id'] as int),
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة آية'),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مكتبتي'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'العلامات'),
            Tab(text: 'المفضلة'),
            Tab(text: 'المجموعات'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy
            ? null
            : () {
                switch (_tabs.index) {
                  case 0:
                    _addBookmark();
                    break;
                  case 1:
                    _createFavoriteList();
                    break;
                  case 2:
                    _createCollection();
                    break;
                }
              },
        icon: const Icon(Icons.add),
        label: const Text('إضافة'),
      ),
      body: _busy
          ? const LinearProgressIndicator()
          : TabBarView(
              controller: _tabs,
              children: [
                _bookmarksTab(),
                _favoriteListsTab(),
                _collectionsTab(),
              ],
            ),
    );
  }
}
