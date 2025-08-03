import 'package:flutter/material.dart';
import 'package:fablefit/models/try_on_result.dart';
import 'package:fablefit/services/storage_service.dart';
import 'package:fablefit/widgets/try_on_result_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<TryOnResult> _tryOnResults = [];
  bool _isLoading = false;
  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Favorites', 'Recent'];

  @override
  void initState() {
    super.initState();
    _loadTryOnResults();
  }

  Future<void> _loadTryOnResults() async {
    setState(() => _isLoading = true);
    
    final results = await StorageService.getTryOnResults();
    
    setState(() {
      _tryOnResults = results;
      _isLoading = false;
    });
  }

  List<TryOnResult> get _filteredResults {
    switch (_selectedFilter) {
      case 'Favorites':
        return _tryOnResults.where((result) => result.isFavorite).toList();
      case 'Recent':
        final now = DateTime.now();
        return _tryOnResults
            .where((result) => now.difference(result.createdAt).inDays <= 7)
            .toList();
      default:
        return _tryOnResults;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Try-On History'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _tryOnResults.isNotEmpty ? _showClearHistoryDialog : null,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildFilterTabs(),
                const SizedBox(height: 16),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadTryOnResults,
                    child: _buildResultsGrid(),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;
          
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() => _selectedFilter = filter);
                }
              },
              selectedColor: Theme.of(context).colorScheme.primary,
              backgroundColor: Colors.grey.shade100,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultsGrid() {
    final filteredResults = _filteredResults;
    
    if (filteredResults.isEmpty) {
      return _buildEmptyState();
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: filteredResults.length,
        itemBuilder: (context, index) {
          final result = filteredResults[index];
          return TryOnResultCard(
            result: result,
            onTap: () => _showResultDetails(result),
            onFavoriteToggled: _loadTryOnResults,
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    String message;
    String subtitle;
    IconData icon;
    
    switch (_selectedFilter) {
      case 'Favorites':
        message = 'No favorite try-ons';
        subtitle = 'Heart your favorite try-on results';
        icon = Icons.favorite_outline;
        break;
      case 'Recent':
        message = 'No recent try-ons';
        subtitle = 'Try-ons from the last 7 days will appear here';
        icon = Icons.access_time;
        break;
      default:
        message = 'No try-on history';
        subtitle = 'Your virtual try-on results will appear here';
        icon = Icons.face_retouching_natural_outlined;
    }
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade500,
                ),
          ),
          if (_selectedFilter == 'All') ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _navigateToTryOn,
              icon: const Icon(Icons.face_retouching_natural),
              label: const Text('Start Try-On'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showResultDetails(TryOnResult result) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    'Try-On Result',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AspectRatio(
                aspectRatio: 0.8,
                child: TryOnResultCard(
                  result: result,
                  onFavoriteToggled: _loadTryOnResults,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Created: ${_formatDate(result.createdAt)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Share functionality
                      },
                      child: Text('Share'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Save to gallery functionality
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClearHistoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear History'),
        content: Text('Are you sure you want to clear all try-on history? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _clearHistory();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('Clear'),
          ),
        ],
      ),
    );
  }

  Future<void> _clearHistory() async {
    // In a real app, you would implement clearing history
    // For now, we'll just reload the empty state
    setState(() {
      _tryOnResults.clear();
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('History cleared'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _navigateToTryOn() {
    // Navigate to try-on screen
  }
}