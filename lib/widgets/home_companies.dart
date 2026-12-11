import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/company.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';
import 'company_logo.dart';

class HomeCompanySection extends StatefulWidget {
  const HomeCompanySection({
    required this.companies,
    required this.outsidePakistan,
    required this.onOutsidePakistanChanged,
    required this.onCompanyTap,
    super.key,
  });

  final List<Company> companies;
  final bool outsidePakistan;
  final ValueChanged<bool> onOutsidePakistanChanged;
  final ValueChanged<Company> onCompanyTap;

  @override
  State<HomeCompanySection> createState() => _HomeCompanySectionState();
}

class _HomeCompanySectionState extends State<HomeCompanySection> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Company> get _filtered {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return widget.companies;
    }
    return widget.companies
        .where(
          (company) =>
              company.name.toLowerCase().contains(query) ||
              company.area.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(20, 34, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            eyebrow: 'Step 01 · Pick provider',
            title: widget.outsidePakistan
                ? 'Pay bills from outside Pakistan'
                : 'Select your electricity distribution company',
            titleSize: 25,
            eyebrowTrailing: _ProviderCount(count: filtered.length),
          ),
          const SizedBox(height: 18),
          _RegionToggle(
            outsidePakistan: widget.outsidePakistan,
            onChanged: widget.onOutsidePakistanChanged,
          ),
          const SizedBox(height: 14),
          _ProviderSearch(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 18),
          if (filtered.isEmpty)
            _EmptyProviders(query: _query)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 640 ? 3 : 2;
                final cellWidth =
                    (constraints.maxWidth - 12 * (columns - 1)) / columns;
                final scaler = MediaQuery.textScalerOf(context);
                // Reserve room for the (up to) two-line name, a two-line area
                // and the VIEW row once system text grows. At normal sizes
                // the original card proportions still win, so the layout is
                // unchanged.
                final minimumHeight =
                    26 +
                    10 +
                    scaler.scale(15) * 1.5 * 2 +
                    3 +
                    scaler.scale(11.5) * 1.3 * 2 +
                    10 +
                    math.max(24, scaler.scale(10) * 1.2) +
                    18;
                final cellHeight = math.max(cellWidth / 0.82, minimumHeight);
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: cellHeight,
                  ),
                  itemBuilder: (context, index) {
                    final company = filtered[index];
                    final staggerIndex = index > 8 ? 8 : index;
                    return FadeSlideIn(
                      delay: Duration(milliseconds: 45 * staggerIndex),
                      child: PressableScale(
                        child: _CompanyCard(
                          company: company,
                          onTap: () => widget.onCompanyTap(company),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ProviderCount extends StatelessWidget {
  const _ProviderCount({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.hub_outlined, size: 13, color: AppColors.primary),
          const SizedBox(width: 6),
          Flexible(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: count.toDouble()),
              duration: AppMotion.medium,
              curve: AppMotion.emphasized,
              builder: (context, animated, child) {
                // Reduced motion: show the final count instead of counting.
                final shown = MediaQuery.disableAnimationsOf(context)
                    ? count
                    : animated.round();
                return FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$shown PROVIDERS',
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontFamily: AppTheme.bodyFont,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                      color: Colors.white,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RegionToggle extends StatelessWidget {
  const _RegionToggle({required this.outsidePakistan, required this.onChanged});

  final bool outsidePakistan;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onChanged(!outsidePakistan),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              // Muted (5.6:1 on the section background) replaces mint
              // (1.4:1), which left the unselected toggle outline invisible.
              color: outsidePakistan ? AppColors.primary : AppColors.muted,
              width: 1.6,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: outsidePakistan ? AppColors.ink : AppColors.pale,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  outsidePakistan
                      ? Icons.public_rounded
                      : Icons.location_on_outlined,
                  size: 21,
                  color: outsidePakistan
                      ? AppColors.primary
                      : AppColors.deepForest,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Are you currently outside Pakistan?',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      // Local companies are replaced (not merged) while this
                      // is on, so say so plainly instead of implying the
                      // overseas providers are simply added to the list.
                      outsidePakistan
                          ? 'Showing overseas providers instead.'
                          : 'Show overseas providers instead.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(value: outsidePakistan, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProviderSearch extends StatelessWidget {
  const _ProviderSearch({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: const TextStyle(
        fontFamily: AppTheme.bodyFont,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
      decoration: InputDecoration(
        hintText: 'Search provider or area',
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.deepForest,
          size: 20,
        ),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.muted,
                  size: 18,
                ),
              ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}

class _EmptyProviders extends StatelessWidget {
  const _EmptyProviders({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.muted),
      ),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: AppColors.pale,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: AppColors.deepForest,
              size: 24,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'No provider found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 5),
          Text(
            'Nothing matches “$query”. Try another name or area.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  const _CompanyCard({required this.company, required this.onTap});

  final Company company;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            // Muted instead of mint (1.4:1 on the section background) so the
            // white card boundary stays perceivable against the pale page.
            border: Border.all(color: AppColors.muted),
          ),
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: AppColors.paleAlt,
                        shape: BoxShape.circle,
                      ),
                      child: CompanyLogo(company: company, size: 66),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                company.name,
                // Two lines so long overseas names (e.g. "Special
                // Communication Organization", "K-Electric New Connection")
                // stay readable instead of truncating after a few words.
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                company.area,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'VIEW BILL',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontFamily: AppTheme.bodyFont,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                          color: AppColors.deepForest,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: AppColors.ink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 13,
                      color: Colors.white,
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
}
