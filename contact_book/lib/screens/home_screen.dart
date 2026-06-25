import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/contact.dart';
import '../providers/contact_provider.dart';
import '../widgets/contact_tile.dart';
import 'add_edit_screen.dart';
import 'contact_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kontaktlar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(112),
          child: _SearchAndFilter(),
        ),
      ),
      body: _ContactList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditScreen()),
        ),
        icon: const Icon(Icons.person_add),
        label: const Text('Yangi kontakt'),
      ),
    );
  }
}

class _SearchAndFilter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ContactProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: TextField(
            onChanged: provider.setSearch,
            decoration: InputDecoration(
              hintText: 'Ism, telefon yoki email...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: provider.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => provider.setSearch(''),
                    )
                  : null,
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Row(
            children: [
              FilterChip(
                label: const Icon(Icons.star, size: 16),
                selected: provider.showFavoritesOnly,
                onSelected: (_) => provider.toggleFavoritesFilter(),
                selectedColor: Colors.amber.withAlpha(60),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Hammasi'),
                selected: provider.filterCategory == null,
                onSelected: (_) => provider.setCategory(null),
              ),
              const SizedBox(width: 8),
              ...ContactCategory.values.map(
                (cat) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(cat.label),
                    selected: provider.filterCategory == cat,
                    onSelected: (_) => provider.setCategory(
                      provider.filterCategory == cat ? null : cat,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContactList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final contacts = context.watch<ContactProvider>().contacts;

    if (contacts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search, size: 72, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'Kontakt topilmadi',
              style: TextStyle(color: Colors.grey[500], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 80),
      itemCount: contacts.length,
      separatorBuilder: (context, index) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, i) {
        final contact = contacts[i];
        return ContactTile(
          contact: contact,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ContactDetailScreen(contact: contact),
            ),
          ),
          onFavoriteToggle: () =>
              context.read<ContactProvider>().toggleFavorite(contact.id),
        );
      },
    );
  }
}
