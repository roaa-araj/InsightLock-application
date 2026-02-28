import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:installed_apps/app_category.dart';

import '../../controllers/blocking_rules_controller.dart';

class AddRuleBottomSheet extends StatefulWidget {
  final BlockingRulesController controller;

  const AddRuleBottomSheet({super.key, required this.controller});

  @override
  State<AddRuleBottomSheet> createState() => _AddRuleBottomSheetState();
}

class _AddRuleBottomSheetState extends State<AddRuleBottomSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Form controllers and state
  final _nameController = TextEditingController();
  final _packageNameController = TextEditingController();
  AppCategory? _selectedCategory;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  Duration _usageLimit = const Duration(hours: 1);
  List<int> _selectedDays = [1, 2, 3, 4, 5, 6, 7];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _packageNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 20),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Text(
                  'Add Blocking Rule',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Tab Bar
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Time Based'),
              Tab(text: 'Usage Limit'),
              Tab(text: 'Category'),
            ],
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTimeBasedTab(),
                _buildUsageLimitTab(),
                _buildCategoryTab(),
              ],
            ),
          ),

          // Action Buttons
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildTimeBasedTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create a time-based blocking rule',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),

          // Rule Name
          _buildTextField(
            controller: _nameController,
            label: 'Rule Name',
            hint: 'e.g., No Social Media at Night',
            icon: Icons.label,
          ),
          const SizedBox(height: 16),

          // App Package Name
          _buildTextField(
            controller: _packageNameController,
            label: 'App Package Name',
            hint: 'e.g., com.instagram.android',
            icon: Icons.apps,
          ),
          const SizedBox(height: 24),

          // Time Range
          Text(
            'Blocking Time Range',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildTimeSelector('Start Time', _startTime, (time) {
                  setState(() => _startTime = time);
                }),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTimeSelector('End Time', _endTime, (time) {
                  setState(() => _endTime = time);
                }),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Days Selection
          _buildDaysSelector(),
        ],
      ),
    );
  }

  Widget _buildUsageLimitTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create a usage limit rule',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),

          // Rule Name
          _buildTextField(
            controller: _nameController,
            label: 'Rule Name',
            hint: 'e.g., Instagram 1 Hour Limit',
            icon: Icons.label,
          ),
          const SizedBox(height: 16),

          // App Package Name
          _buildTextField(
            controller: _packageNameController,
            label: 'App Package Name',
            hint: 'e.g., com.instagram.android',
            icon: Icons.apps,
          ),
          const SizedBox(height: 24),

          // Usage Limit
          Text(
            'Daily Usage Limit',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _buildUsageLimitSelector(),

          const SizedBox(height: 24),

          // Days Selection
          _buildDaysSelector(),
        ],
      ),
    );
  }

  Widget _buildCategoryTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create a category-based rule',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),

          // Rule Name
          _buildTextField(
            controller: _nameController,
            label: 'Rule Name',
            hint: 'e.g., Limit All Social Media Apps',
            icon: Icons.label,
          ),
          const SizedBox(height: 24),

          // Category Selection
          Text(
            'App Category',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _buildCategorySelector(),

          const SizedBox(height: 24),

          // Usage Limit
          Text(
            'Daily Usage Limit',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _buildUsageLimitSelector(),

          const SizedBox(height: 24),

          // Days Selection
          _buildDaysSelector(),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Widget _buildTimeSelector(
    String label,
    TimeOfDay? time,
    Function(TimeOfDay) onTimeSelected,
  ) {
    return GestureDetector(
      onTap: () async {
        final TimeOfDay? picked = await showTimePicker(
          context: context,
          initialTime: time ?? TimeOfDay.now(),
        );
        if (picked != null) {
          onTimeSelected(picked);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[50],
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time, color: Colors.grey),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelMedium),
                Text(
                  time?.format(context) ?? 'Select time',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsageLimitSelector() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${_usageLimit.inHours}h ${_usageLimit.inMinutes.remainder(60)}m',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Slider(
          value: _usageLimit.inMinutes.toDouble(),
          min: 15,
          max: 480,
          // 8 hours
          divisions: 31,
          label:
              '${_usageLimit.inHours}h ${_usageLimit.inMinutes.remainder(60)}m',
          onChanged: (value) {
            setState(() {
              _usageLimit = Duration(minutes: value.round());
            });
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('15m', style: Theme.of(context).textTheme.bodySmall),
            Text('8h', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AppCategory.values.map((category) {
        final isSelected = _selectedCategory == category;
        return FilterChip(
          label: Text(_getCategoryDisplayName(category)),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              _selectedCategory = selected ? category : null;
            });
          },
          avatar: Icon(
            _getCategoryIcon(category),
            size: 18,
            color: isSelected ? Theme.of(context).colorScheme.onPrimary : null,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDaysSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Days of Week',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(7, (index) {
            final dayNumber = index + 1;
            final dayName = [
              'Mon',
              'Tue',
              'Wed',
              'Thu',
              'Fri',
              'Sat',
              'Sun',
            ][index];
            final isSelected = _selectedDays.contains(dayNumber);

            return FilterChip(
              label: Text(dayName),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedDays.add(dayNumber);
                  } else {
                    _selectedDays.remove(dayNumber);
                  }
                });
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Colors.grey[200]!, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: FilledButton(
              onPressed: _createRule,
              child: const Text('Create Rule'),
            ),
          ),
        ],
      ),
    );
  }

  void _createRule() async {
    if (_nameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter a rule name');
      return;
    }

    if (_selectedDays.isEmpty) {
      Get.snackbar('Error', 'Please select at least one day');
      return;
    }

    bool success = false;

    switch (_tabController.index) {
      case 0: // Time Based
        if (_packageNameController.text.trim().isEmpty) {
          Get.snackbar('Error', 'Please enter an app package name');
          return;
        }
        if (_startTime == null || _endTime == null) {
          Get.snackbar('Error', 'Please select start and end times');
          return;
        }

        success = await widget.controller.createTimeBasedRule(
          name: _nameController.text.trim(),
          packageName: _packageNameController.text.trim(),
          timeStart: _startTime!,
          timeEnd: _endTime!,
          daysOfWeek: _selectedDays,
        );
        break;

      case 1: // Usage Limit
        if (_packageNameController.text.trim().isEmpty) {
          Get.snackbar('Error', 'Please enter an app package name');
          return;
        }

        success = await widget.controller.createUsageLimitRule(
          name: _nameController.text.trim(),
          packageName: _packageNameController.text.trim(),
          usageDurationLimit: _usageLimit,
          daysOfWeek: _selectedDays,
        );
        break;

      case 2: // Category
        if (_selectedCategory == null) {
          Get.snackbar('Error', 'Please select an app category');
          return;
        }

        success = await widget.controller.createCategoryRule(
          name: _nameController.text.trim(),
          targetCategory: _selectedCategory!,
          usageDurationLimit: _usageLimit,
          daysOfWeek: _selectedDays,
        );
        break;
    }

    if (success) {
      Navigator.pop(context);
    }
  }

  String _getCategoryDisplayName(AppCategory category) {
    switch (category) {
      case AppCategory.game:
        return 'Games';
      case AppCategory.social:
        return 'Social Media';
      case AppCategory.audio:
        return 'Entertainment';
      case AppCategory.video:
        return 'Entertainment';
      case AppCategory.image:
        return 'Entertainment';
      // case AppCategory.entertainment:
      //   return 'Entertainment';
      case AppCategory.productivity:
        return 'Productivity';
      // case AppCategory.education:
      //   return 'Education';
      // case AppCategory.tools:
      //   return 'Tools';
      // case AppCategory.communication:
      //   return 'Communication';
      // case AppCategory.finance:
      //   return 'Finance';
      // case AppCategory.shopping:
      //   return 'Shopping';
      case AppCategory.news:
        return 'News';
      default:
        return category.name;
    }
  }

  IconData _getCategoryIcon(AppCategory category) {
    switch (category) {
      case AppCategory.game:
        return Icons.sports_esports;
      case AppCategory.social:
        return Icons.people;
      case AppCategory.audio:
        return Icons.movie;
      case AppCategory.video:
        return Icons.movie;
      case AppCategory.image:
        return Icons.movie;
      case AppCategory.productivity:
        return Icons.work;
      case AppCategory.news:
        return Icons.newspaper;
      default:
        return Icons.apps;
    }
  }
}
