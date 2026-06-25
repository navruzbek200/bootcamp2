import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/contact.dart';

class ContactProvider extends ChangeNotifier {
  static const _storageKey = 'contacts_v1';

  List<Contact> _contacts = [];
  String _searchQuery = '';
  ContactCategory? _filterCategory;
  bool _showFavoritesOnly = false;

  List<Contact> get contacts => _filtered();
  String get searchQuery => _searchQuery;
  ContactCategory? get filterCategory => _filterCategory;
  bool get showFavoritesOnly => _showFavoritesOnly;

  ContactProvider() {
    _load();
  }

  List<Contact> _filtered() {
    var list = List<Contact>.from(_contacts);

    if (_showFavoritesOnly) {
      list = list.where((c) => c.isFavorite).toList();
    }
    if (_filterCategory != null) {
      list = list.where((c) => c.category == _filterCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      list = list.where((c) => c.matchesQuery(_searchQuery)).toList();
    }

    list.sort((a, b) {
      if (a.isFavorite && !b.isFavorite) return -1;
      if (!a.isFavorite && b.isFavorite) return 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return list;
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(ContactCategory? cat) {
    _filterCategory = cat;
    notifyListeners();
  }

  void toggleFavoritesFilter() {
    _showFavoritesOnly = !_showFavoritesOnly;
    notifyListeners();
  }

  Future<void> addContact(Contact contact) async {
    final newContact = contact.copyWith(id: const Uuid().v4());
    _contacts.add(newContact);
    notifyListeners();
    await _save();
  }

  Future<void> updateContact(Contact updated) async {
    final idx = _contacts.indexWhere((c) => c.id == updated.id);
    if (idx == -1) return;
    _contacts[idx] = updated;
    notifyListeners();
    await _save();
  }

  Future<void> deleteContact(String id) async {
    _contacts.removeWhere((c) => c.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> toggleFavorite(String id) async {
    final idx = _contacts.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    _contacts[idx] = _contacts[idx].copyWith(
      isFavorite: !_contacts[idx].isFavorite,
    );
    notifyListeners();
    await _save();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;
    final list = jsonDecode(raw) as List<dynamic>;
    _contacts = list
        .map((e) => Contact.fromMap(e as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_contacts.map((c) => c.toMap()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
