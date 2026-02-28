import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/services/app_limits_service.dart';
import 'package:phone_adiction_application/features/usage_monitoring/services/usage_tracking_service.dart';
import 'package:phone_adiction_application/models/app_limit_models.dart';

class AppLimitsPage extends StatefulWidget {
  const AppLimitsPage({super.key});

  @override
  State<AppLimitsPage> createState() => _AppLimitsPageState();
}

class _AppLimitsPageState extends State<AppLimitsPage> {
  late final AppLimitsService _limitsService;
  late final UsageTrackingService _usageService;

  @override
  void initState() {
    super.initState();
    _limitsService = Get.find<AppLimitsService>();
    _usageService = Get.find<UsageTrackingService>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('App Limits'),
        elevation: 0,
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddLimitDialog,
          ),
        ],
      ),
      body: Obx(() {
        if (_limitsService.limits.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () async {
            // Refresh usage data
            setState(() {});
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _limitsService.limits.length,
            itemBuilder: (context, index) {
              final limit = _limitsService.limits[index];
              return _buildLimitCard(limit);
            },
          ),
        );
      }),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No App Limits Set',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Tap the + button to add time limits for apps',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddLimitDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Limit'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLimitCard(AppLimit limit) {
    final usage = _limitsService.todayUsage[limit.packageName] ?? Duration.zero;
    final remaining = _limitsService.getRemainingTime(limit.packageName);
    final progress = usage.inMinutes / limit.dailyLimit.inMinutes;
    final isExceeded = remaining == Duration.zero;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () => _showEditLimitDialog(limit),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isExceeded ? Colors.red[100] : Colors.blue[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isExceeded ? Icons.block : Icons.apps,
                      color: isExceeded ? Colors.red[700] : Colors.blue[700],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          limit.appName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Daily Limit: ${limit.dailyLimitFormatted}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: limit.isEnabled,
                    onChanged: (value) {
                      _limitsService.updateLimit(
                        limitId: limit.id,
                        isEnabled: value,
                      );
                    },
                    activeColor: Colors.blue[600],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isExceeded ? Colors.red : Colors.blue,
                  ),
                ),
              ),
              
              const SizedBox(height: 12),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Used Today',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDuration(usage),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isExceeded ? Colors.red : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Remaining',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isExceeded ? 'Blocked' : _formatDuration(remaining),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isExceeded ? Colors.red : Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              if (isExceeded) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.block, size: 16, color: Colors.red[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'App is currently blocked',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.red[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showAddLimitDialog() {
    final apps = _usageService.appUsageList
        .where((app) => 
          app.packageName != null && 
          !_limitsService.hasLimit(app.packageName!)
        )
        .toList();

    if (apps.isEmpty) {
      Get.snackbar(
        'No Apps Available',
        'All apps already have limits set',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => _AddLimitDialog(apps: apps),
    );
  }

  void _showEditLimitDialog(AppLimit limit) {
    showDialog(
      context: context,
      builder: (context) => _EditLimitDialog(limit: limit),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
    return '${minutes}m';
  }
}

// Dialog for adding a new app limit
class _AddLimitDialog extends StatefulWidget {
  final List apps;

  const _AddLimitDialog({required this.apps});

  @override
  State<_AddLimitDialog> createState() => _AddLimitDialogState();
}

class _AddLimitDialogState extends State<_AddLimitDialog> {
  String? selectedPackageName;
  String? selectedAppName;
  int hours = 1;
  int minutes = 0;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add App Limit'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select App',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedPackageName,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Choose an app',
              ),
              items: widget.apps.map((app) {
                return DropdownMenuItem<String>(
                  value: app.packageName,
                  child: Text(app.appName ?? app.packageName ?? 'Unknown'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedPackageName = value;
                  final app = widget.apps.firstWhere(
                    (a) => a.packageName == value,
                  );
                  selectedAppName = app.appName ?? app.packageName;
                });
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Daily Time Limit',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text('Hours'),
                      TextField(
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        controller: TextEditingController(text: hours.toString()),
                        onChanged: (value) {
                          hours = int.tryParse(value) ?? 1;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      const Text('Minutes'),
                      TextField(
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        controller: TextEditingController(text: minutes.toString()),
                        onChanged: (value) {
                          minutes = int.tryParse(value) ?? 0;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (selectedPackageName == null || selectedAppName == null) {
              Get.snackbar(
                'Error',
                'Please select an app',
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }

            if (hours == 0 && minutes == 0) {
              Get.snackbar(
                'Error',
                'Please set a valid time limit',
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }

            final limitsService = Get.find<AppLimitsService>();
            final success = await limitsService.addLimit(
              packageName: selectedPackageName!,
              appName: selectedAppName!,
              dailyLimit: Duration(hours: hours, minutes: minutes),
            );

            if (success) {
              Navigator.pop(context);
              Get.snackbar(
                'Success',
                'App limit added for $selectedAppName',
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            } else {
              Get.snackbar(
                'Error',
                'Failed to add app limit',
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
          ),
          child: const Text('Add Limit'),
        ),
      ],
    );
  }
}

// Dialog for editing an existing app limit
class _EditLimitDialog extends StatefulWidget {
  final AppLimit limit;

  const _EditLimitDialog({required this.limit});

  @override
  State<_EditLimitDialog> createState() => _EditLimitDialogState();
}

class _EditLimitDialogState extends State<_EditLimitDialog> {
  late int hours;
  late int minutes;

  @override
  void initState() {
    super.initState();
    hours = widget.limit.dailyLimit.inHours;
    minutes = widget.limit.dailyLimit.inMinutes.remainder(60);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit Limit for ${widget.limit.appName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Daily Time Limit',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    const Text('Hours'),
                    TextField(
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      controller: TextEditingController(text: hours.toString()),
                      onChanged: (value) {
                        hours = int.tryParse(value) ?? 1;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [
                    const Text('Minutes'),
                    TextField(
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      controller: TextEditingController(text: minutes.toString()),
                      onChanged: (value) {
                        minutes = int.tryParse(value) ?? 0;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () async {
            final limitsService = Get.find<AppLimitsService>();
            final confirmed = await Get.dialog<bool>(
              AlertDialog(
                title: const Text('Delete Limit?'),
                content: Text('Are you sure you want to remove the limit for ${widget.limit.appName}?'),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(result: false),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () => Get.back(result: true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );

            if (confirmed == true) {
              await limitsService.removeLimit(widget.limit.id);
              Navigator.pop(context);
              Get.snackbar(
                'Deleted',
                'App limit removed',
                backgroundColor: Colors.orange,
                colorText: Colors.white,
              );
            }
          },
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Delete'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (hours == 0 && minutes == 0) {
              Get.snackbar(
                'Error',
                'Please set a valid time limit',
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
              return;
            }

            final limitsService = Get.find<AppLimitsService>();
            final success = await limitsService.updateLimit(
              limitId: widget.limit.id,
              dailyLimit: Duration(hours: hours, minutes: minutes),
            );

            if (success) {
              Navigator.pop(context);
              Get.snackbar(
                'Success',
                'App limit updated',
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            } else {
              Get.snackbar(
                'Error',
                'Failed to update app limit',
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
