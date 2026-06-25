import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/contact.dart';
import '../providers/contact_provider.dart';
import 'add_edit_screen.dart';

class ContactDetailScreen extends StatelessWidget {
  final Contact contact;

  const ContactDetailScreen({super.key, required this.contact});

  Color _categoryColor(ContactCategory cat) {
    switch (cat) {
      case ContactCategory.work:
        return Colors.blue;
      case ContactCategory.family:
        return Colors.green;
      case ContactCategory.friends:
        return Colors.orange;
      case ContactCategory.other:
        return Colors.purple;
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("O'chirish"),
        content: Text("${contact.name} kontaktini o'chirishni tasdiqlaysizmi?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("O'chirish"),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<ContactProvider>().deleteContact(contact.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _categoryColor(contact.category);
    final initials = contact.name.trim().split(' ').map((w) => w[0]).take(2).join();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: color,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: color.withAlpha(200),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: Colors.white.withAlpha(50),
                      child: Text(
                        initials.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      contact.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              Consumer<ContactProvider>(
                builder: (context, provider, child) => IconButton(
                  icon: Icon(
                    contact.isFavorite ? Icons.star : Icons.star_border,
                    color: Colors.white,
                  ),
                  onPressed: () => provider.toggleFavorite(contact.id),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddEditScreen(contact: contact),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.white),
                onPressed: () => _confirmDelete(context),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: color.withAlpha(30),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      contact.category.label,
                      style: TextStyle(color: color, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (contact.phone.isNotEmpty)
                    ContactInfoTile(
                      icon: Icons.phone,
                      label: 'Telefon',
                      value: contact.phone,
                      color: color,
                    ),
                  if (contact.email.isNotEmpty)
                    ContactInfoTile(
                      icon: Icons.email,
                      label: 'Email',
                      value: contact.email,
                      color: color,
                    ),
                  if (contact.address.isNotEmpty)
                    ContactInfoTile(
                      icon: Icons.location_on,
                      label: 'Manzil',
                      value: contact.address,
                      color: color,
                    ),
                  if (contact.notes.isNotEmpty)
                    ContactInfoTile(
                      icon: Icons.note,
                      label: 'Izoh',
                      value: contact.notes,
                      color: color,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ContactInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const ContactInfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        subtitle: Text(value, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
