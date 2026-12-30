import 'package:flutter/material.dart';
import 'package:BusinessHubPro/app/localization/app_localizations.dart';
import 'exchange_form_screen.dart';
import 'package:BusinessHubPro/features/exchanges/data/datasources/exchange_db.dart';
import 'package:BusinessHubPro/features/exchanges/data/models/exchange.dart';
import 'package:BusinessHubPro/features/exchanges/presentation/widgets/exchange_list_widget.dart';
import 'package:BusinessHubPro/core/widgets/search_bar.dart';
import 'package:BusinessHubPro/features/exchanges/presentation/widgets/exchange_filter_modal.dart';
import 'package:BusinessHubPro/app/theme/app_theme.dart';

class ExchangeScreen extends StatefulWidget {
  const ExchangeScreen({Key? key}) : super(key: key);

  @override
  _ExchangeScreenState createState() => _ExchangeScreenState();
}

class _ExchangeScreenState extends State<ExchangeScreen> {
  final _refreshKey = GlobalKey<RefreshIndicatorState>();
  final _exchangeDb = ExchangeDBHelper();
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final List<Exchange> _exchanges = [];
  bool _isLoading = false;
  bool _isSearching = false;
  bool _hasMore = true;
  int _currentPage = 1;
  static const int _pageSize = 20;
  String? _selectedFromCurrency;
  String? _selectedToCurrency;
  DateTime? _selectedFromDate;
  DateTime? _selectedToDate;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _refreshData();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreExchanges();
    }
  }

  Future<void> _loadMoreExchanges() async {
    if (!_hasMore || _isLoading) return;
    setState(() => _isLoading = true);
    try {
      final exchanges = await _exchangeDb.getExchanges(
        page: _currentPage,
        pageSize: _pageSize,
        searchQuery: _searchController.text,
        fromCurrency: _selectedFromCurrency,
        toCurrency: _selectedToCurrency,
        fromDate: _selectedFromDate,
        toDate: _selectedToDate,
      );
      setState(() {
        _exchanges.addAll(exchanges);
        _hasMore = exchanges.length == _pageSize;
        _currentPage++;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading more exchanges: $e')),
        );
      }
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
      _currentPage = 1;
      _exchanges.clear();
      _hasMore = true;
    });
    try {
      final exchanges = await _exchangeDb.getExchanges(
        page: _currentPage,
        pageSize: _pageSize,
        searchQuery: _searchController.text,
        fromCurrency: _selectedFromCurrency,
        toCurrency: _selectedToCurrency,
        fromDate: _selectedFromDate,
        toDate: _selectedToDate,
      );
      setState(() {
        _exchanges.addAll(exchanges);
        _hasMore = exchanges.length == _pageSize;
        _currentPage++;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        final loc = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('${loc.errorRefreshingData}: ${e.toString()}')),
        );
      }
    }
  }

  void _onSearchChanged(String query) async {
    if (query.isEmpty) {
      _refreshData();
    } else {
      setState(() => _isLoading = true);
      try {
        final results = await _exchangeDb.searchExchanges(
          query: query,
          fromCurrency: _selectedFromCurrency,
          toCurrency: _selectedToCurrency,
          fromDate: _selectedFromDate,
          toDate: _selectedToDate,
        );
        if (mounted) {
          setState(() {
            _exchanges.clear();
            _exchanges.addAll(results);
            _hasMore = false;
            _isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error searching exchanges: $e')),
          );
        }
      }
    }
  }

  void _showFilterModal() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => ExchangeFilterModal(
        initialFromDate: _selectedFromDate,
        initialToDate: _selectedToDate,
        onApplyFilters: (fromDate, toDate) {
          setState(() {
            _selectedFromDate = fromDate;
            _selectedToDate = toDate;
          });
          _refreshData();
        },
      ),
    );
  }

  Future<void> _deleteExchange(Exchange exchange) async {
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(loc.deleteExchangeTitle),
        content: Text(loc.deleteExchangeConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(loc.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(loc.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _exchangeDb.deleteExchange(exchange.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(loc.exchangeDeleted)),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('${loc.errorDeletingExchange}: ${e.toString()}')),
          );
        }
      }
    }
  }

  void _showExchangeForm([Exchange? editingExchange]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExchangeFormScreen(
          exchange: editingExchange,
        ),
      ),
    );

    if (result == true && mounted) {
      _refreshData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    if (_isLoading && _exchanges.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading exchange data...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? CommonSearchBar(
                controller: _searchController,
                debounceDuration: const Duration(milliseconds: 500),
                isLoading: _isLoading,
                onChanged: _onSearchChanged,
                onSubmitted: (_) => FocusScope.of(context).unfocus(),
                onCancel: () {
                  setState(() => _isSearching = false);
                  _searchController.clear();
                  _refreshData();
                },
                hintText: loc.search,
              )
            : Row(
                children: [
                  Icon(Icons.currency_exchange,
                      size: 24, color: AppTheme.primaryColor),
                  const SizedBox(width: 12),
                  Text(
                    loc.exchange,
                    style: const TextStyle(
                      fontSize: 20,
                      fontFamily: 'VazirBold',
                    ),
                  ),
                  if (_exchanges.isNotEmpty) ...[
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_exchanges.length}',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
        actions: [
          if (!_isSearching) ...[
            // Filter indicator
            if (_selectedFromCurrency != null ||
                _selectedToCurrency != null ||
                _selectedFromDate != null ||
                _selectedToDate != null)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.filter_list,
                        size: 16, color: Colors.orange[700]),
                    const SizedBox(width: 4),
                    Text(
                      loc.activeFilters,
                      style: TextStyle(
                        color: Colors.orange[700],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: loc.refresh,
              onPressed: _refreshData,
            ),
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: loc.search,
              onPressed: () => setState(() => _isSearching = true),
            ),
            IconButton(
              icon: const Icon(Icons.filter_list),
              tooltip: loc.filter,
              onPressed: _showFilterModal,
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
      body: Container(
        width: double.infinity,
        color: Theme.of(context).scaffoldBackgroundColor,
        child: RefreshIndicator(
          key: _refreshKey,
          onRefresh: _refreshData,
          child: ExchangeListWidget(
            exchanges: _exchanges,
            isLoading: _isLoading,
            hasMore: _hasMore,
            scrollController: _scrollController,
            onEdit: _showExchangeForm,
            onDelete: _deleteExchange,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'exchange_add_fab',
        onPressed: () => _showExchangeForm(),
        tooltip: loc.newExchange,
        icon: const Icon(Icons.add),
        label: Text(loc.newExchange),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
