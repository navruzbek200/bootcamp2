import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/contact.dart';
import '../providers/contact_provider.dart';

class AddEditScreen extends StatefulWidget {
  final Contact? contact;

  const AddEditScreen({super.key, this.contact});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _address;
  late final TextEditingController _notes;
  late ContactCategory _category;
  late bool _isFavorite;

  bool get _isEdit => widget.contact != null;

  @override
  void initState() {
    super.initState();
    final c = widget.contact;
    _name = TextEditingController(text: c?.name ?? '');
    _phone = TextEditingController(text: c?.phone ?? '');
    _email = TextEditingController(text: c?.email ?? '');
    _address = TextEditingController(text: c?.address ?? '');
    _notes = TextEditingController(text: c?.notes ?? '');
    _category = c?.category ?? ContactCategory.other;
    _isFavorite = c?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ContactProvider>();
    final contact = Contact(
      id: widget.contact?.id ?? '',
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      address: _address.text.trim(),
      category: _category,
      isFavorite: _isFavorite,
      notes: _notes.text.trim(),
    );

    if (_isEdit) {
      await provider.updateContact(contact);
    } else {
      await provider.addContact(contact);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Kontaktni tahrirlash' : 'Yangi kontakt'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _save,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildField(
              controller: _name,
              label: 'Ism *',
              icon: Icons.person,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Ism kiritilishi shart' : null,
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _phone,
              label: 'Telefon *',
              icon: Icons.phone,
              keyboardType: TextInputType.phone,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Telefon kiritilishi shart' : null,
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _email,
              label: 'Email',
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _address,
              label: 'Manzil',
              icon: Icons.location_on,
            ),
            const SizedBox(height: 16),
            _buildCategorySelector(),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Muhim kontakt'),
              secondary: Icon(
                _isFavorite ? Icons.star : Icons.star_border,
                color: _isFavorite ? Colors.amber : Colors.grey,
              ),
              value: _isFavorite,
              onChanged: (v) => setState(() => _isFavorite = v),
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _notes,
              label: 'Izoh',
              icon: Icons.note,
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Kategoriya',
            style: TextStyle(color: Colors.grey[700], fontSize: 13),
          ),
        ),
        Wrap(
          spacing: 8,
          children: ContactCategory.values.map((cat) {
            final selected = _category == cat;
            return ChoiceChip(
              label: Text(cat.label),
              selected: selected,
              onSelected: (_) => setState(() => _category = cat),
            );
          }).toList(),
        ),
      ],
    );
  }
}
