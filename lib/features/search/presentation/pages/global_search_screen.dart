import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import 'widgets/filters_bottom_sheet.dart';
import 'widgets/search_results_list.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _isSearching = false;
  String _currentQuery = '';

  // Mock initial dataset for recent searches
  final List<String> _recentSearches = [
    'قياس الضغط',
    'سكر صائم',
    'أموكسيسيلين (Amoxicillin)',
    'تقرير المختبر'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _handleSearch(String query) {
    setState(() {
      _currentQuery = query;
      _isSearching = query.trim().isNotEmpty;
    });

    if (query.trim().isNotEmpty && !_recentSearches.contains(query)) {
      setState(() {
        _recentSearches.insert(0, query);
        if (_recentSearches.length > 10) {
          _recentSearches.removeLast();
        }
      });
    }
  }

  void _openFiltersSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const FiltersBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.pop(),
                  color: AppTheme.textColor,
                ),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocus,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن الأدوية، التشخيصات...',
                      hintStyle: Theme.of(context).textTheme.bodyMedium,
                      prefixIcon: const Icon(Icons.search, color: AppTheme.subtitleColor),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: AppTheme.subtitleColor),
                              onPressed: () {
                                _searchController.clear();
                                _handleSearch('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppTheme.pureWhite,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppTheme.azureBlue),
                      ),
                    ),
                    textInputAction: TextInputAction.search,
                    onSubmitted: _handleSearch,
                    onChanged: (val) {
                      setState(() {
                        _currentQuery = val;
                        _isSearching = val.trim().isNotEmpty;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.tune),
                  color: AppTheme.azureBlue,
                  onPressed: _openFiltersSheet,
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.azureBlue.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isSearching ? _buildSearchResults() : _buildRecentSearches(),
    );
  }

  Widget _buildRecentSearches() {
    if (_recentSearches.isEmpty) {
      return Center(
        child: Text(
          'لا توجد عمليات بحث سابقة.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'عمليات البحث الأخيرة',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recentSearches.map((term) {
              return ActionChip(
                label: Text(term),
                avatar: const Icon(Icons.history, size: 16),
                backgroundColor: AppTheme.azureBlue.withValues(alpha: 0.05),
                side: BorderSide(color: AppTheme.azureBlue.withValues(alpha: 0.2)),
                onPressed: () {
                  _searchController.text = term;
                  _handleSearch(term);
                },
              );
            }).toList(),
          ),
          
          const SizedBox(height: 32),
          Text(
            'اقتراحات للبحث',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          _buildSuggestionTile('الأدوية الوصفية', Icons.medication),
          _buildSuggestionTile('نتائج تحاليل الدم (السكر التراكمي)', Icons.science),
          _buildSuggestionTile('تاريخ الزيارات الطبية', Icons.calendar_month),
        ],
      ),
    );
  }

  Widget _buildSuggestionTile(String title, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.subtitleColor),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      trailing: const Icon(Icons.search, size: 16, color: AppTheme.subtitleColor),
      contentPadding: EdgeInsets.zero,
      onTap: () {
        _searchController.text = title;
        _handleSearch(title);
      },
    );
  }

  Widget _buildSearchResults() {
    return SearchResultsList(query: _currentQuery);
  }
}
