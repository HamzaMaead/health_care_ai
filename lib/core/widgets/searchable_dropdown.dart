import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SearchableDropdown extends StatelessWidget {
  final String hintText;
  final String? value;
  final List<String> items;
  final String Function(String) itemAsString;
  final void Function(String?) onChanged;
  final String? Function(String?)? validator;
  final bool allowAdd;

  const SearchableDropdown({
    super.key,
    required this.hintText,
    required this.value,
    required this.items,
    required this.itemAsString,
    required this.onChanged,
    this.validator,
    this.allowAdd = false,
  });

  void _showSearchDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _SearchDialog(
        items: items,
        itemAsString: itemAsString,
        allowAdd: allowAdd,
        onSelected: (newValue) {
          onChanged(newValue);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: value,
      validator: validator,
      builder: (FormFieldState<String> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => _showSearchDialog(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: state.hasError ? Colors.red : Colors.grey.shade400,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        value != null ? itemAsString(value!) : hintText,
                        style: TextStyle(
                          fontSize: 16,
                          color: value != null ? Colors.black : Colors.grey.shade600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down, color: Colors.grey),
                  ],
                ),
              ),
            ),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 12.0),
                child: Text(
                  state.errorText!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SearchDialog extends StatefulWidget {
  final List<String> items;
  final String Function(String) itemAsString;
  final ValueChanged<String> onSelected;
  final bool allowAdd;

  const _SearchDialog({
    required this.items,
    required this.itemAsString,
    required this.onSelected,
    this.allowAdd = false,
  });

  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  late List<String> _filteredItems;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems(String query) {
    setState(() {
      _filteredItems = widget.items
          .where((item) => widget.itemAsString(item)
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    String query = _searchController.text.trim();
    bool showAddOption = widget.allowAdd &&
        query.isNotEmpty &&
        !widget.items.any((item) => widget.itemAsString(item).toLowerCase() == query.toLowerCase());

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          TextField(
            controller: _searchController,
            onChanged: _filterItems,
            decoration: InputDecoration(
              hintText: 'البحث...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredItems.length + (showAddOption ? 1 : 0),
              itemBuilder: (context, index) {
                if (showAddOption && index == _filteredItems.length) {
                  return ListTile(
                    leading: const Icon(Icons.add_circle_outline, color: AppTheme.azureBlue),
                    title: Text('إضافة "$query"', style: const TextStyle(color: AppTheme.azureBlue, fontWeight: FontWeight.bold)),
                    onTap: () => widget.onSelected(query),
                  );
                }
                final item = _filteredItems[index];
                return ListTile(
                  title: Text(widget.itemAsString(item)),
                  onTap: () => widget.onSelected(item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
