import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/car.dart';
import '../model/workshop.dart';
import '../utils/app_color.dart';
import '../utils/progress_step.dart';
import '../utils/text_style.dart';
import '../view_model/service_view_model.dart';
import 'time_slot.dart';

class ServiceListPage extends StatefulWidget {
  final Workshop workshop;
  final Car car;

  const ServiceListPage({
    super.key,
    required this.workshop,
    required this.car,
  });

  @override
  State<ServiceListPage> createState() => _ServiceListPageState();
}

class _ServiceListPageState extends State<ServiceListPage> {
  late ServiceViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = Provider.of<ServiceViewModel>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    await viewModel.loadServicesAndCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Select Services', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _plateChip(widget.car.plateNumber),
          ),
        ],
      ),
      body: Consumer<ServiceViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 64),
                  const SizedBox(height: 16),
                  Text('Error: ${viewModel.errorMessage}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => viewModel.clearError(),
                    child: const Text('Dismiss'),
                  ),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final categories = viewModel.categories;
          final bool hasSelected = categories.any(
                (c) => c.singleSelect ? c.selectedId != null : c.selectedIds.isNotEmpty,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _stepsRow(),
                const SizedBox(height: 16),
                _workshopCard(),
                const SizedBox(height: 20),
                ...List.generate(categories.length, (i) => _categoryCard(categories[i])),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Consumer<ServiceViewModel>(
        builder: (context, viewModel, child) {
          final categories = viewModel.categories;
          final bool hasSelected = categories.any(
                (c) => c.singleSelect ? c.selectedId != null : c.selectedIds.isNotEmpty,
          );
          final double total = viewModel.getTotalSelectedPrice();

          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: hasSelected
                      ? () {
                    final selectedServices = viewModel.getSelectedServices();

                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TimeSlotPage(
                          workshop: widget.workshop,
                          car: widget.car,
                          selectedServices: selectedServices,
                        ),
                      ),
                    );
                  }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: Colors.black12,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    hasSelected
                        ? 'Confirm services • RM ${total.toStringAsFixed(2)}'
                        : 'Confirm services',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // UI Components
  Widget _workshopCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              widget.workshop.imageUrl,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image_not_supported, color: Colors.grey),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.workshop.name,
                  style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.workshop.location,
                  style: AppTextStyles.caption.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.star, size: 16, color: Colors.amber[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.workshop.rating}',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.workshop.startTime} - ${widget.workshop.endTime}',
                      style: AppTextStyles.caption.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _plateChip(String plate) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF111827).withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.directions_car, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            plate,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepsRow() {
    return Row(
      children: [
        ProgressStep(
          icon: Icons.home_repair_service,
          isActive: true,
          isCompleted: true,
        ),
        Expanded(child: Container(height: 3, color: Colors.blue)),
        ProgressStep(
          icon: Icons.build,
          isActive: true,
          isCompleted: false,
        ),
        Expanded(child: Container(height: 3, color: Colors.grey[300]!)),
        ProgressStep(
          icon: Icons.access_time,
          isActive: false,
          isCompleted: false,
        ),
        Expanded(child: Container(height: 3, color: Colors.grey[300]!)),
        ProgressStep(
          icon: Icons.description,
          isActive: false,
          isCompleted: false,
        ),
      ],
    );
  }

  Widget _categoryCard(ServiceCategoryUI cat) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with selection indicator
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => setState(() => cat.expanded = !cat.expanded),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(cat.icon, size: 20, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cat.title, style: AppTextStyles.h2),
                        if (_getSelectedCount(cat) > 0)
                          Text(
                            '${_getSelectedCount(cat)} selected',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    cat.expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
            ),
          ),
          if (cat.expanded) const Divider(height: 1),
          if (cat.expanded)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                children: List.generate(cat.items.length, (index) {
                  final item = cat.items[index];
                  final bool checked = cat.singleSelect
                      ? (cat.selectedId == item.id)
                      : cat.selectedIds.contains(item.id);

                  return Column(
                    children: [
                      _serviceRow(
                        item: item,
                        checked: checked,
                        onCheckChanged: (value) {
                          setState(() {
                            if (cat.singleSelect) {
                              if (value == true) {
                                cat.selectedId = item.id;
                              } else {
                                cat.selectedId = null;
                              }
                            } else {
                              if (value == true) {
                                cat.selectedIds.add(item.id);
                              } else {
                                cat.selectedIds.remove(item.id);
                              }
                            }
                          });
                        },
                      ),
                      if (index != cat.items.length - 1)
                        Divider(height: 1, color: Colors.grey[200]),
                    ],
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _serviceRow({
    required ServiceItem item,
    required bool checked,
    required ValueChanged<bool?> onCheckChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox
          Container(
            margin: const EdgeInsets.only(top: 2),
            child: SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: checked,
                onChanged: onCheckChanged,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                side: const BorderSide(color: Colors.black54, width: 1.4),
                activeColor: AppColors.primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Service content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Price row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'RM ${item.price.toStringAsFixed(2)}',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),

                // Description
                if (item.paragraph != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Text(
                      item.paragraph!,
                      style: AppTextStyles.caption.copyWith(
                        height: 1.4,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ],

                // Bullet points
                if (item.bullets != null && item.bullets!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What\'s included:',
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...List.generate(item.bullets!.length, (i) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(top: 6, right: 8),
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    item.bullets![i],
                                    style: AppTextStyles.caption.copyWith(
                                      height: 1.4,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _getSelectedCount(ServiceCategoryUI cat) {
    if (cat.singleSelect) {
      return cat.selectedId != null ? 1 : 0;
    } else {
      return cat.selectedIds.length;
    }
  }
}