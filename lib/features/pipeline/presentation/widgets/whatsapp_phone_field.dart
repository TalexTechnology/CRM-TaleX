import 'package:country_picker/country_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/widgets/common.dart';

class WhatsAppPhoneField extends StatelessWidget {
  const WhatsAppPhoneField({super.key, required this.controller, this.onCopy});

  final TextEditingController controller;
  final VoidCallback? onCopy;

  static final _countries = CountryService().getAll()
    ..sort((a, b) => a.name.compareTo(b.name));
  static final _prefixes = _countries
      .map((country) => country.phoneCode)
      .where(RegExp(r'^[1-9]\d*$').hasMatch)
      .toSet()
      .toList()
    ..sort((a, b) => b.length.compareTo(a.length));

  Future<void> _pickPrefix(BuildContext context) async {
    var query = '';
    final country = await showDialog<Country>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(builder: (context, setState) {
        final names = CountryLocalizations.of(context);
        final matches = _countries.where((country) => country.startsWith(query, names)).toList();
        return AlertDialog(
          title: const Text('Código de país'),
          content: SizedBox(
            width: 360,
            height: 340,
            child: Column(
              children: [
                TextField(
                  key: const ValueKey('whatsapp-country-search'),
                  decoration: const InputDecoration(
                    hintText: 'Buscar país o prefijo',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => query = value.trim()),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: matches.isEmpty
                      ? const Center(child: Text('No se encontraron países.'))
                      : ListView.builder(
                          itemCount: matches.length,
                          itemBuilder: (_, index) {
                            final item = matches[index];
                            return ListTile(
                              title: Text(names?.countryName(countryCode: item.countryCode) ?? item.name),
                              trailing: Text('+${item.phoneCode}'),
                              onTap: () => Navigator.pop(dialogContext, item),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
          ],
        );
      }),
    );
    if (country == null || !context.mounted) return;
    final current = controller.text.trim();
    final digits = current.replaceAll(RegExp(r'[^0-9]'), '');
    final previous = current.startsWith('+')
        ? _prefixes.where(digits.startsWith).firstOrNull
        : null;
    final local = previous == null ? digits : digits.substring(previous.length);
    final text = '+${country.phoneCode}${local.isEmpty ? ' ' : ' $local'}';
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FieldLabel(
      'WhatsApp del contacto',
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('whatsapp-country-picker'),
            tooltip: 'Elegir código de país',
            onPressed: () => _pickPrefix(context),
            icon: const Icon(Icons.language, size: 19),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(hintText: '+57 300 000 0000'),
            ),
          ),
          if (onCopy != null)
            IconButton(
              tooltip: 'Copiar número',
              icon: const Icon(Icons.copy_rounded, size: 17),
              onPressed: onCopy,
            ),
        ],
      ),
    );
  }
}
