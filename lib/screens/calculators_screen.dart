import 'package:flutter/material.dart';

import '../calculators/calc_engine.dart';
import '../calculators/calculator_runner_screen.dart';
import '../calculators/catalog.dart';
import '../utils/theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/empty_state.dart';
import '../widgets/page_header.dart';
import '../widgets/responsive_center.dart';

class CalculatorsScreen extends StatefulWidget {
  const CalculatorsScreen({super.key});

  @override
  State<CalculatorsScreen> createState() => _CalculatorsScreenState();
}

class _CalculatorsScreenState extends State<CalculatorsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  CalculatorCategory? _category;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CalculatorDefinition> get _filtered {
    return calculatorCatalog
        .where(
          (definition) =>
              definition.matches(_query) &&
              (_category == null || definition.category == _category),
        )
        .toList(growable: false);
  }

  void _resetSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
      _category = null;
    });
    FocusScope.of(context).unfocus();
  }

  void _openCalculator(CalculatorDefinition definition) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CalculatorRunnerScreen(definition: definition),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: 'Rumus Keuangan',
            subtitle:
                '${calculatorCatalog.length} kalkulator siap bantu atur uangmu',
            icon: Icons.calculate,
            showBack: false,
            trailing: const AppLogo(
              size: 46,
              radius: 13,
              showShadow: false,
            ),
          ),
          _buildSearch(),
          _buildFilters(),
          Expanded(child: _buildGrid()),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _query = value),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Cari rumus, misalnya diskon atau BEP',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _query.trim().isEmpty
              ? null
              : IconButton(
                  tooltip: 'Hapus pencarian',
                  onPressed: _resetSearch,
                  icon: const Icon(Icons.close, size: 18),
                ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
      child: Row(
        children: [
          _CategoryChip(
            label: 'Semua',
            icon: Icons.apps,
            selected: _category == null,
            onTap: () => setState(() => _category = null),
          ),
          for (final category in CalculatorCategory.values) ...[
            const SizedBox(width: 8),
            _CategoryChip(
              label: category.label,
              icon: category.icon,
              selected: _category == category,
              onTap: () => setState(() => _category = category),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGrid() {
    final items = _filtered;
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: 'Rumus tidak ditemukan',
        message: 'Coba kata kunci lain atau pilih kategori "Semua" ya.',
        actionLabel: 'Reset Pencarian',
        actionIcon: Icons.refresh,
        onAction: _resetSearch,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth > 900 ? 900.0 : constraints.maxWidth;
        final columns = width >= 780 ? 3 : 2;
        return ResponsiveCenter(
          maxWidth: 900,
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisExtent: 172,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final definition = items[index];
              return _CalculatorCard(
                definition: definition,
                onTap: () => _openCalculator(definition),
              );
            },
          ),
        );
      },
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      avatar: Icon(
        icon,
        size: 15,
        color: selected ? Colors.white : brandDeep,
      ),
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: brandDeep,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: selected ? Colors.white : textMuted,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(color: selected ? brandDeep : borderSoft),
      ),
      onSelected: (_) => onTap(),
    );
  }
}

class _CalculatorCard extends StatelessWidget {
  const _CalculatorCard({required this.definition, required this.onTap});

  final CalculatorDefinition definition;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: definition.color.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      definition.icon,
                      color: definition.color,
                      size: 21,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 11,
                    color: textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                definition.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  color: inkGreen,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  definition.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.4,
                    color: textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                definition.category.label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9,
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w800,
                  color: brandDeep,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

