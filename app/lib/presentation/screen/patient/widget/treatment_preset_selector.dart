import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:app/domain/model/patient/treatment_protocol.dart';
import 'package:app/presentation/theme/color.dart';

class TreatmentPresetSelector extends StatelessWidget {
  final String label;
  final String? selectedPreset;
  final ValueChanged<TreatmentProtocolItem> onSelected;
  final VoidCallback? onCleared;
  final String hintText;

  const TreatmentPresetSelector({
    super.key,
    required this.label,
    required this.onSelected,
    this.selectedPreset,
    this.onCleared,
    this.hintText = 'Select from treatment protocol catalog...',
  });

  void _openCatalog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _ProtocolCatalogSheet(
        title: label,
        selectedText: selectedPreset,
        onSelected: (item) {
          Navigator.pop(ctx);
          onSelected(item);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = selectedPreset != null && selectedPreset!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => _openCatalog(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasValue ? AppColors.primaryBlue.withValues(alpha: 0.6) : Colors.grey.shade300,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  CupertinoIcons.capsule,
                  size: 18,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    hasValue ? selectedPreset! : hintText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: hasValue ? FontWeight.w600 : FontWeight.normal,
                      color: hasValue ? AppColors.textPrimary : AppColors.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (hasValue && onCleared != null) ...[
                  InkWell(
                    onTap: onCleared,
                    child: Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: Icon(
                        CupertinoIcons.clear_circled_solid,
                        size: 16,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                const Icon(
                  CupertinoIcons.chevron_down,
                  size: 15,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProtocolCatalogSheet extends StatefulWidget {
  final String title;
  final String? selectedText;
  final ValueChanged<TreatmentProtocolItem> onSelected;

  const _ProtocolCatalogSheet({
    required this.title,
    required this.onSelected,
    this.selectedText,
  });

  @override
  State<_ProtocolCatalogSheet> createState() => _ProtocolCatalogSheetState();
}

class _ProtocolCatalogSheetState extends State<_ProtocolCatalogSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedGroup = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();

    final filtered = TreatmentProtocol.catalog.where((item) {
      if (_selectedGroup != 'All' && item.treatmentGroup != _selectedGroup) {
        return false;
      }
      if (query.isEmpty) return true;
      return item.genericModality.toLowerCase().contains(query) ||
          item.classModality.toLowerCase().contains(query) ||
          item.commonFormStrength.toLowerCase().contains(query) ||
          item.treatmentGroup.toLowerCase().contains(query);
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) {
        return Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  const Icon(CupertinoIcons.bandage_fill, color: AppColors.primaryBlue, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const Text(
                          'Psoriasis Treatment Protocol Catalog (32 Regimens)',
                          style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search generic, group, or class...',
                  prefixIcon: const Icon(CupertinoIcons.search, size: 18),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(CupertinoIcons.clear_circled_solid, size: 16),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.cardSubtle,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // Group Tabs Filter
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  _buildTabChip('All', TreatmentProtocol.catalog.length),
                  const SizedBox(width: 6),
                  ...TreatmentProtocol.treatmentGroups.map((g) {
                    final count = TreatmentProtocol.byGroup(g).length;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _buildTabChip(g, count),
                    );
                  }),
                ],
              ),
            ),

            const Divider(height: 1),

            // Results List
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Text(
                          'No treatment regimens match your search.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    )
                  : ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 6),
                      itemBuilder: (ctx, index) {
                        final item = filtered[index];
                        final fullText = '${item.genericModality} (${item.commonFormStrength})';
                        final isSelected = widget.selectedText != null &&
                            (widget.selectedText == fullText ||
                                widget.selectedText!.startsWith(item.genericModality));

                        return InkWell(
                          onTap: () => widget.onSelected(item),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryBlueLight : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryBlue
                                    : Colors.grey.shade200,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: isSelected
                                      ? AppColors.primaryBlue
                                      : AppColors.primaryBlueLight,
                                  child: Icon(
                                    CupertinoIcons.bandage,
                                    size: 14,
                                    color: isSelected ? Colors.white : AppColors.primaryBlue,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.genericModality,
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.bold,
                                                color: isSelected
                                                    ? AppColors.primaryBlue
                                                    : AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.cardSubtle,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              item.treatmentGroup,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        item.classModality,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.primaryBlue,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.commonFormStrength,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 6, top: 4),
                                    child: Icon(
                                      CupertinoIcons.checkmark_alt,
                                      size: 18,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTabChip(String group, int count) {
    final isSelected = _selectedGroup == group;
    return ChoiceChip(
      label: Text('$group ($count)'),
      selected: isSelected,
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        color: isSelected ? Colors.white : AppColors.textPrimary,
      ),
      selectedColor: AppColors.primaryBlue,
      backgroundColor: AppColors.cardSubtle,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      onSelected: (_) {
        setState(() => _selectedGroup = group);
      },
    );
  }
}
