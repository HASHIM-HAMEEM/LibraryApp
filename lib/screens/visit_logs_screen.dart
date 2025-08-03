import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/visit_provider.dart';
import '../utils/app_theme.dart';

class VisitLogsScreen extends StatefulWidget {
  const VisitLogsScreen({super.key});

  @override
  State<VisitLogsScreen> createState() => _VisitLogsScreenState();
}

class _VisitLogsScreenState extends State<VisitLogsScreen> {
  String _selectedFilter = 'All';
  final List<String> _filterOptions = ['All', 'This Week', 'This Month', 'Last 3 Months'];

  @override
  void initState() {
    super.initState();
    _loadVisits();
  }

  Future<void> _loadVisits() async {
    await Provider.of<VisitProvider>(context, listen: false).fetchVisits();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit Logs'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
            itemBuilder: (context) {
              return _filterOptions.map((option) {
                return PopupMenuItem<String>(
                  value: option,
                  child: Row(
                    children: [
                      if (_selectedFilter == option)
                        Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                      if (_selectedFilter == option) const SizedBox(width: 8),
                      Text(option),
                    ],
                  ),
                );
              }).toList();
            },
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportVisits,
          ),
        ],
      ),
      body: Consumer<VisitProvider>(
        builder: (context, visitProvider, child) {
          if (visitProvider.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading your visit history...',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            );
          }

          if (visitProvider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    visitProvider.errorMessage!,
                    style: AppTextStyles.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadVisits,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final filteredVisits = _getFilteredVisits(visitProvider.visits);

          if (filteredVisits.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 80,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    visitProvider.visits.isEmpty ? 'No visit logs yet' : 'No visits for selected filter',
                    style: AppTextStyles.heading3.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    visitProvider.visits.isEmpty 
                        ? 'Start visiting the library to see your history here'
                        : 'Try selecting a different time period',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  if (visitProvider.visits.isEmpty)
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Scan QR Code'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadVisits,
            child: Column(
              children: [
                // Summary card
                Container(
                  margin: const EdgeInsets.all(16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildSummaryItem(
                              'Total Visits',
                              filteredVisits.length.toString(),
                              Icons.library_books,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          Expanded(
                            child: _buildSummaryItem(
                              'Total Hours',
                              _getTotalHours(filteredVisits),
                              Icons.access_time,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          Expanded(
                            child: _buildSummaryItem(
                              'Avg Duration',
                              _getAverageDuration(filteredVisits),
                              Icons.timer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                // Filter info
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.filter_list,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Filter: $_selectedFilter',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                // Visit list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredVisits.length,
                    itemBuilder: (context, index) {
                      final visit = filteredVisits[index];
                      return _buildVisitCard(visit, index);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTextStyles.heading3.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildVisitCard(visit, int index) {
    final isActive = visit.isActive;
    final duration = _formatDuration(visit.duration);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isActive 
                ? Colors.green.withOpacity(0.1)
                : Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Icon(
            isActive ? Icons.access_time : Icons.check_circle,
            color: isActive ? Colors.green : Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Row(
          children: [
            Text(
              DateFormat('MMM dd, yyyy').format(visit.entryTime),
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            if (isActive)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Active',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.login,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
                const SizedBox(width: 4),
                Text(
                  'Entry: ${DateFormat('hh:mm a').format(visit.entryTime)}',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
            if (visit.exitTime != null) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    Icons.logout,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Exit: ${DateFormat('hh:mm a').format(visit.exitTime!)}',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ],
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(
                  Icons.timer,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
                const SizedBox(width: 4),
                Text(
                  'Duration: $duration',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton(
          icon: Icon(
            Icons.more_vert,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'details',
              child: Row(
                children: [
                  Icon(Icons.info_outline),
                  SizedBox(width: 8),
                  Text('View Details'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'export',
              child: Row(
                children: [
                  Icon(Icons.download),
                  SizedBox(width: 8),
                  Text('Export'),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'details') {
              _showVisitDetails(visit);
            } else if (value == 'export') {
              _exportSingleVisit(visit);
            }
          },
        ),
      ),
    );
  }

  List _getFilteredVisits(List visits) {
    final now = DateTime.now();
    
    switch (_selectedFilter) {
      case 'This Week':
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        return visits.where((visit) => 
            visit.entryTime.isAfter(weekStart)).toList();
      case 'This Month':
        final monthStart = DateTime(now.year, now.month, 1);
        return visits.where((visit) => 
            visit.entryTime.isAfter(monthStart)).toList();
      case 'Last 3 Months':
        final threeMonthsAgo = DateTime(now.year, now.month - 3, now.day);
        return visits.where((visit) => 
            visit.entryTime.isAfter(threeMonthsAgo)).toList();
      default:
        return visits;
    }
  }

  String _getTotalHours(List visits) {
    final totalMinutes = visits.fold<num>(
      0,
      (sum, visit) => sum + visit.duration.inMinutes,
    ).toInt();
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  String _getAverageDuration(List visits) {
    if (visits.isEmpty) return '0h 0m';
    
    final totalMinutes = visits.fold<num>(
      0,
      (sum, visit) => sum + visit.duration.inMinutes,
    ).toInt();
    final avgMinutes = totalMinutes ~/ visits.length;
    final hours = avgMinutes ~/ 60;
    final minutes = avgMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  void _showVisitDetails(visit) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: Text(
            'Visit Details',
            style: AppTextStyles.heading3,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Date', DateFormat('MMMM dd, yyyy').format(visit.entryTime)),
              _buildDetailRow('Entry Time', DateFormat('hh:mm:ss a').format(visit.entryTime)),
              if (visit.exitTime != null)
                _buildDetailRow('Exit Time', DateFormat('hh:mm:ss a').format(visit.exitTime!)),
              _buildDetailRow('Duration', _formatDuration(visit.duration)),
              _buildDetailRow('Status', visit.isActive ? 'Active' : 'Completed'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  void _exportVisits() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Export functionality will be implemented'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _exportSingleVisit(visit) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Single visit export functionality will be implemented'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
