import 'dart:convert';

enum ContactCategory {
  work,
  family,
  friends,
  other,
}

extension ContactCategoryExt on ContactCategory {
  String get label {
    switch (this) {
      case ContactCategory.work:
        return 'Ish';
      case ContactCategory.family:
        return 'Oila';
      case ContactCategory.friends:
        return "Do'stlar";
      case ContactCategory.other:
        return 'Boshqa';
    }
  }
}

class Contact {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final ContactCategory category;
  final bool isFavorite;
  final String notes;

  const Contact({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.address = '',
    this.category = ContactCategory.other,
    this.isFavorite = false,
    this.notes = '',
  });

  Contact copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? address,
    ContactCategory? category,
    bool? isFavorite,
    String? notes,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      category: category ?? this.category,
      isFavorite: isFavorite ?? this.isFavorite,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'category': category.index,
      'isFavorite': isFavorite,
      'notes': notes,
    };
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String? ?? '',
      address: map['address'] as String? ?? '',
      category: ContactCategory.values[map['category'] as int? ?? 3],
      isFavorite: map['isFavorite'] as bool? ?? false,
      notes: map['notes'] as String? ?? '',
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Contact.fromJson(String source) =>
      Contact.fromMap(jsonDecode(source) as Map<String, dynamic>);

  bool matchesQuery(String query) {
    final q = query.toLowerCase();
    return name.toLowerCase().contains(q) ||
        phone.contains(q) ||
        email.toLowerCase().contains(q);
  }
}
