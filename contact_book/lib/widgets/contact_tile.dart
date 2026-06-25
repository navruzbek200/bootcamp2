import 'package:flutter/material.dart';
import '../models/contact.dart';

class ContactTile extends StatelessWidget {
  final Contact contact;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const ContactTile({
    super.key,
    required this.contact,
    required this.onTap,
    required this.onFavoriteToggle,
  });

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

  @override
  Widget build(BuildContext context) {
    final color = _categoryColor(contact.category);
    final initials = contact.name.isNotEmpty
        ? contact.name.trim().split(' ').map((w) => w[0]).take(2).join()
        : '?';

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withAlpha(40),
        child: Text(
          initials.toUpperCase(),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      title: Row(
        children: [
          Text(
            contact.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              contact.category.label,
              style: TextStyle(fontSize: 11, color: color),
            ),
          ),
        ],
      ),
      subtitle: Text(
        contact.phone,
        style: TextStyle(color: Colors.grey[600]),
      ),
      trailing: IconButton(
        icon: Icon(
          contact.isFavorite ? Icons.star : Icons.star_border,
          color: contact.isFavorite ? Colors.amber : Colors.grey,
        ),
        onPressed: onFavoriteToggle,
      ),
      onTap: onTap,
    );
  }
}
