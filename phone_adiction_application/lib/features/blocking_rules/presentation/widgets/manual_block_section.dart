import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/blocking_rules_controller.dart';
import '../../models/blocking_models.dart';

class ManualBlockSection extends StatefulWidget {
  final BlockingRulesController controller;

  const ManualBlockSection({
    super.key,
    required this.controller,
  });

  @override
  State<ManualBlockSection> createState() => _ManualBlockSectionState();
}

class _ManualBlockSectionState extends State<ManualBlockSection> {
  final _packageNameController = TextEditingController();
  final _reasonController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Add Manual Block Section
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.block,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Block App Manually',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Package Name Field
              TextField(
                controller: _packageNameController,
                decoration: const InputDecoration(
                  labelText: 'App Package Name',
                  hintText: 'e.g., com.instagram.android',
                  prefixIcon: Icon(Icons.apps),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),

              // Reason Field (Optional)
              TextField(
                controller: _reasonController,
                decoration: const InputDecoration(
                  labelText: 'Reason (Optional)',
                  hintText: 'Why are you blocking this app?',
                  prefixIcon: Icon(Icons.comment),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Block Button
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _blockApp(),
                  icon: const Icon(Icons.block),
                  label: const Text('Block App'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Currently Blocked Apps
        Expanded(
          child: Obx(() {
            final manualBlocks = widget.controller.manualBlocks;

            if (manualBlocks.isEmpty) {
              return _buildEmptyState();
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: manualBlocks.length,
              itemBuilder: (context, index) {
                final block = manualBlocks[index];
                return _buildManualBlockCard(block);
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildManualBlockCard(ManualBlock block) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.block,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getAppDisplayName(block.packageName),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        block.packageName,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: block.isActive ? Colors.red : Colors.grey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    block.isActive ? 'BLOCKED' : 'UNBLOCKED',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Block Details
            _buildDetailRow('Blocked At', _formatDateTime(block.blockedAt)),
            
            if (block.reason != null)
              _buildDetailRow('Reason', block.reason!),
            
            if (!block.isActive && block.unblockedAt != null)
              _buildDetailRow('Unblocked At', _formatDateTime(block.unblockedAt!)),

            const SizedBox(height: 12),

            // Action Button
            if (block.isActive)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showUnblockConfirmation(block),
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Unblock App'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.green,
                    side: const BorderSide(color: Colors.green),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Get.textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Get.textTheme.bodySmall?.copyWith(
                color: Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.block,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No Manually Blocked Apps',
              style: Get.textTheme.titleLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Use the form above to manually block specific apps',
              style: Get.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _blockApp() async {
    final packageName = _packageNameController.text.trim();
    final reason = _reasonController.text.trim();

    if (packageName.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter an app package name',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Check if already blocked
    final isAlreadyBlocked = widget.controller.isAppBlocked(packageName);
    if (isAlreadyBlocked) {
      Get.snackbar(
        'Info',
        'This app is already blocked',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    final success = await widget.controller.manuallyBlockApp(
      packageName,
      reason.isNotEmpty ? reason : null,
    );

    if (success) {
      _packageNameController.clear();
      _reasonController.clear();
      Get.snackbar(
        'Success',
        'App blocked successfully',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Error',
        'Failed to block app. Check your permissions.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _showUnblockConfirmation(ManualBlock block) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unblock App'),
        content: Text(
          'Are you sure you want to unblock "${_getAppDisplayName(block.packageName)}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _unblockApp(block);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            child: const Text('Unblock'),
          ),
        ],
      ),
    );
  }

  void _unblockApp(ManualBlock block) async {
    final success = await widget.controller.manuallyUnblockApp(block.packageName);

    if (success) {
      Get.snackbar(
        'Success',
        'App unblocked successfully',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Error',
        'Failed to unblock app. Check your permissions.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  String _getAppDisplayName(String packageName) {
    // Try to extract a readable name from package name
    if (packageName.contains('.')) {
      final parts = packageName.split('.');
      if (parts.length > 1) {
        return parts.last.replaceAll('_', ' ').split(' ')
            .map((word) => word[0].toUpperCase() + word.substring(1))
            .join(' ');
      }
    }
    return packageName;
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _packageNameController.dispose();
    _reasonController.dispose();
    super.dispose();
  }
}