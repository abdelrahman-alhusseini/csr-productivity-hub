import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/booking_path_data.dart' as booking_data;
import '../models/booking_path_node.dart';
import '../theme/app_theme.dart';

class BookingPathMapScreen extends StatefulWidget {
  const BookingPathMapScreen({super.key});

  @override
  State<BookingPathMapScreen> createState() => _BookingPathMapScreenState();
}

class _BookingPathMapScreenState extends State<BookingPathMapScreen> {
  final TextEditingController searchController = TextEditingController();
  List<BookingPathNode> selectedPath = [];
  List<BookingSearchResult> searchResults = [];
  BookingPathNode? stagedNode;
  String selectedTab = 'Recommendation';

  static const List<String> quickSearches = [
    'no ac',
    'no heat',
    'toilet clogged',
    'water heater leak',
    'gas leak',
    'multiple drains',
    'WPQ',
    'same day cancellation',
    'membership',
    'CCOF',
  ];

  BookingPathNode? get currentNode => selectedPath.isEmpty ? null : selectedPath.last;
  bool get isSearching => searchController.text.trim().isNotEmpty;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => searchResults = booking_data.searchBookingPaths(value));
  }

  void _applyQuickSearch(String query) {
    searchController.text = query;
    searchController.selection = TextSelection.collapsed(offset: query.length);
    _onSearchChanged(query);
  }

  void _stageNode(BookingPathNode node) {
    setState(() => stagedNode = node);
  }

  void _openStagedNode() {
    final node = stagedNode;
    if (node == null) return;
    setState(() {
      selectedPath = [...selectedPath, node];
      stagedNode = null;
      selectedTab = 'Recommendation';
      searchController.clear();
      searchResults = [];
    });
  }

  void _openSearchResult(BookingSearchResult result) {
    setState(() {
      selectedPath = result.path;
      stagedNode = null;
      selectedTab = 'Recommendation';
      searchController.clear();
      searchResults = [];
    });
  }

  void _backOneLevel() {
    if (selectedPath.isEmpty) return;
    setState(() {
      selectedPath = selectedPath.sublist(0, selectedPath.length - 1);
      stagedNode = null;
      selectedTab = 'Recommendation';
    });
  }

  void _goHome() {
    setState(() {
      selectedPath = [];
      stagedNode = null;
      selectedTab = 'Recommendation';
      searchController.clear();
      searchResults = [];
    });
  }

  List<BookingPathNode> get _options {
    final node = currentNode;
    return node == null ? booking_data.bookingPathRoots : node.children;
  }

  int get _stepIndex {
    if (currentNode?.isFinal == true) return 3;
    if (selectedPath.isEmpty) return 0;
    if (selectedPath.length == 1) return 1;
    return 2;
  }

  String get _questionText {
    if (currentNode?.isFinal == true) return 'Recommended booking action';
    if (selectedPath.isEmpty) return 'What can we help you with today?';
    final node = currentNode!;
    if (node.title == 'Plumbing Issue') return 'Can you describe your Plumbing Issue?';
    if (node.title == 'Heating or Cooling System') return 'What HVAC path best matches the customer request?';
    if (node.title == 'Heating or Cooling System Repair') return 'Can you describe the HVAC related need/issue?';
    if (node.title == 'COD Clean & Check or HCA/BMT Inspection') return 'Is the system working or does it need repair?';
    if (node.title == 'Water or Drain Line Replacement') return 'Is the line inside or outside?';
    if (node.title == 'Gas') return 'Is this a gas leak or install/replacement?';
    if (node.title == 'Well Work') return 'What type of well issue is the customer reporting?';
    if (node.title == 'Septic') return 'What septic line issue is being reported?';
    return 'Select the best option below.';
  }

  @override
  Widget build(BuildContext context) {
    final node = currentNode;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: _CallBookingFrame(
          stepIndex: _stepIndex,
          path: selectedPath,
          onHome: _goHome,
          onBack: selectedPath.isEmpty ? null : _backOneLevel,
          onNext: (currentNode?.isFinal == true || stagedNode == null) ? null : _openStagedNode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SearchBar(controller: searchController, onChanged: _onSearchChanged),
              const SizedBox(height: 18),
              if (!isSearching && selectedPath.isEmpty) ...[
                _QuickSearchShortcuts(queries: quickSearches, onSelected: _applyQuickSearch),
                const SizedBox(height: 18),
              ],
              if (isSearching)
                _SearchResults(results: searchResults, onOpen: _openSearchResult)
              else if (node?.isFinal == true)
                _RecommendationView(
                  node: node!,
                  path: selectedPath,
                  selectedTab: selectedTab,
                  onTabChanged: (tab) => setState(() => selectedTab = tab),
                )
              else
                _OptionSelectionView(
                  title: _questionText,
                  subtitle: selectedPath.isEmpty
                      ? 'Select the category that best matches the customer request.'
                      : (node?.description ?? 'Choose the next option.'),
                  options: _options,
                  stagedNode: stagedNode,
                  onSelect: _stageNode,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CallBookingFrame extends StatelessWidget {
  const _CallBookingFrame({
    required this.child,
    required this.stepIndex,
    required this.path,
    required this.onHome,
    required this.onBack,
    required this.onNext,
  });

  final Widget child;
  final int stepIndex;
  final List<BookingPathNode> path;
  final VoidCallback onHome;
  final VoidCallback? onBack;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.28), blurRadius: 32, offset: const Offset(0, 18))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FrameBrand(),
                const SizedBox(width: 28),
                Expanded(child: _StepProgress(activeIndex: stepIndex)),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  onPressed: _showLocationPreview,
                  icon: const Icon(Icons.location_on_outlined, size: 18),
                  label: const Text('Show location'),
                ),
              ],
            ),
            if (path.isNotEmpty) ...[
              const SizedBox(height: 18),
              _Breadcrumb(path: path, onHome: onHome),
            ],
            const SizedBox(height: 26),
            child,
            const SizedBox(height: 28),
            Row(
              children: [
                OutlinedButton(onPressed: onBack, child: const Text('Back')),
                const Spacer(),
                ElevatedButton(
                  onPressed: onNext,
                  style: ElevatedButton.styleFrom(minimumSize: const Size(116, 48)),
                  child: const Text('Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showLocationPreview() {}
}

class _FrameBrand extends StatelessWidget {
  const _FrameBrand();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.yellow,
          child: Icon(Icons.call_rounded, color: AppColors.deepNavy, size: 20),
        ),
        SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Call Booking', style: TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w900)),
            Text('Assistant', style: TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w900)),
          ],
        ),
      ],
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.activeIndex});

  final int activeIndex;
  static const steps = ['Category', 'Details', 'Questions', 'Recommendation', 'Appointment'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: List.generate(steps.length, (index) {
            final active = index <= activeIndex;
            final current = index == activeIndex;
            return Expanded(
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active ? AppColors.yellow : AppColors.cardSoft,
                      border: Border.all(color: current ? AppColors.yellow : AppColors.border, width: current ? 2 : 1),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: active ? AppColors.deepNavy : AppColors.muted,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  if (index != steps.length - 1)
                    Expanded(
                      child: Container(
                        height: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        color: index < activeIndex ? AppColors.yellow : AppColors.border,
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(steps.length, (index) {
            final active = index == activeIndex;
            return Expanded(
              child: Text(
                steps[index],
                textAlign: index == 0 ? TextAlign.left : TextAlign.center,
                style: TextStyle(
                  color: active ? AppColors.yellow : AppColors.muted,
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.path, required this.onHome});

  final List<BookingPathNode> path;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        InkWell(
          onTap: onHome,
          borderRadius: BorderRadius.circular(20),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [Icon(Icons.home_rounded, size: 16, color: AppColors.muted), SizedBox(width: 4), Text('Start', style: TextStyle(color: AppColors.muted))],
            ),
          ),
        ),
        for (final node in path) ...[
          const Icon(Icons.chevron_right_rounded, size: 17, color: AppColors.muted2),
          Text(node.title, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w700)),
        ],
      ],
    );
  }
}

class _QuickSearchShortcuts extends StatelessWidget {
  const _QuickSearchShortcuts({required this.queries, required this.onSelected});

  final List<String> queries;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.flash_on_rounded, color: AppColors.yellow, size: 20),
              SizedBox(width: 8),
              Text('Quick issue search', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Try a common issue to jump directly to the recommended path, probing questions, notes, and exceptions.',
            style: TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.35),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: queries.map((query) {
              return ActionChip(
                label: Text(query),
                avatar: const Icon(Icons.search_rounded, size: 16),
                onPressed: () => onSelected(query),
                backgroundColor: AppColors.navy2,
                side: const BorderSide(color: AppColors.border),
                labelStyle: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w800),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}


class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              ),
        hintText: 'Search issue, rule, service, fee, or path...',
      ),
    );
  }
}

class _OptionSelectionView extends StatelessWidget {
  const _OptionSelectionView({
    required this.title,
    required this.subtitle,
    required this.options,
    required this.stagedNode,
    required this.onSelect,
  });

  final String title;
  final String subtitle;
  final List<BookingPathNode> options;
  final BookingPathNode? stagedNode;
  final ValueChanged<BookingPathNode> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: AppColors.text, fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final count = width > 1100 ? 4 : width > 820 ? 3 : width > 560 ? 2 : 1;
            return GridView.builder(
              itemCount: options.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: count,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: count == 1 ? 3.8 : 0.92,
              ),
              itemBuilder: (context, index) {
                final option = options[index];
                return _ChoiceCard(
                  node: option,
                  selected: identical(option, stagedNode),
                  onTap: () => onSelect(option),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _ChoiceCard extends StatefulWidget {
  const _ChoiceCard({required this.node, required this.selected, required this.onTap});

  final BookingPathNode node;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_ChoiceCard> createState() => _ChoiceCardState();
}

class _ChoiceCardState extends State<_ChoiceCard> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    final node = widget.node;
    final selected = widget.selected;
    final iconBg = selected ? AppColors.yellowSoft : node.color.withOpacity(0.14);
    return MouseRegion(
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: hovered || selected ? AppColors.cardSoft : AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? AppColors.yellow : hovered ? node.color : AppColors.border, width: selected ? 2 : 1),
            boxShadow: selected ? [BoxShadow(color: AppColors.yellow.withOpacity(0.16), blurRadius: 22, offset: const Offset(0, 12))] : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(16)),
                child: Icon(node.icon, color: selected ? AppColors.yellow : node.color, size: 30),
              ),
              const SizedBox(height: 14),
              Text(node.title, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.text, fontSize: 14, fontWeight: FontWeight.w900, height: 1.16)),
              const SizedBox(height: 7),
              Text(node.description, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 11, height: 1.25)),
              const SizedBox(height: 12),
              Container(
                height: 22,
                width: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.yellow : Colors.transparent,
                  border: Border.all(color: selected ? AppColors.yellow : AppColors.muted2),
                ),
                child: selected ? const Icon(Icons.check_rounded, size: 15, color: AppColors.deepNavy) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecommendationView extends StatelessWidget {
  const _RecommendationView({required this.node, required this.path, required this.selectedTab, required this.onTabChanged});

  final BookingPathNode node;
  final List<BookingPathNode> path;
  final String selectedTab;
  final ValueChanged<String> onTabChanged;

  @override
  Widget build(BuildContext context) {
    final tabs = ['Recommendation', 'Questions', 'Notes', 'Exceptions'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 54,
              width: 54,
              decoration: BoxDecoration(color: node.color.withOpacity(0.18), borderRadius: BorderRadius.circular(18)),
              child: Icon(node.icon, color: node.color, size: 32),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(node.title, style: const TextStyle(color: AppColors.text, fontSize: 26, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(node.description, style: const TextStyle(color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: tabs.map((tab) {
            final selected = selectedTab == tab;
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onTabChanged(tab),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                decoration: BoxDecoration(
                  color: selected ? AppColors.yellow : AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: selected ? AppColors.yellow : AppColors.border),
                ),
                child: Text(tab, style: TextStyle(color: selected ? AppColors.deepNavy : AppColors.text, fontWeight: FontWeight.w900)),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        if (selectedTab == 'Recommendation') _RecommendationTab(node: node, path: path),
        if (selectedTab == 'Questions') _QuestionsTab(node: node),
        if (selectedTab == 'Notes') _NotesTab(node: node),
        if (selectedTab == 'Exceptions') _ExceptionsTab(node: node),
      ],
    );
  }
}

class _RecommendationTab extends StatelessWidget {
  const _RecommendationTab({required this.node, required this.path});

  final BookingPathNode node;
  final List<BookingPathNode> path;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PathCard(path: path, node: node),
        const SizedBox(height: 14),
        _InfoBox(title: 'WHEN TO USE THIS PATH', icon: Icons.check_circle_outline_rounded, color: AppColors.green, children: node.useWhen),
        if (node.doNotUseWhen.isNotEmpty) ...[
          const SizedBox(height: 14),
          _InfoBox(title: 'DO NOT USE WHEN', icon: Icons.error_outline_rounded, color: AppColors.red, children: node.doNotUseWhen),
        ],
      ],
    );
  }
}

class _PathCard extends StatelessWidget {
  const _PathCard({required this.path, required this.node});

  final List<BookingPathNode> path;
  final BookingPathNode node;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('RECOMMENDED PATH / ACTION', style: TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w900, letterSpacing: .6)),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(color: AppColors.deepNavy, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
            child: Text(node.serviceTitanPath ?? path.map((e) => e.title).join(' > '), style: const TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w900, height: 1.35)),
          ),
        ],
      ),
    );
  }
}

class _QuestionsTab extends StatelessWidget {
  const _QuestionsTab({required this.node});

  final BookingPathNode node;

  @override
  Widget build(BuildContext context) {
    final questions = node.questions.isEmpty ? const ['No questions added yet.'] : node.questions;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('QUESTIONS TO ASK THE CUSTOMER', style: TextStyle(fontSize: 12, color: AppColors.text, fontWeight: FontWeight.w900, letterSpacing: .6)),
          const SizedBox(height: 14),
          ...questions.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(radius: 13, backgroundColor: AppColors.yellow, child: Text('${entry.key + 1}', style: const TextStyle(color: AppColors.deepNavy, fontSize: 12, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 12),
                  Expanded(child: Text(entry.value, style: const TextStyle(color: AppColors.text, height: 1.35))),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _NotesTab extends StatelessWidget {
  const _NotesTab({required this.node});

  final BookingPathNode node;

  @override
  Widget build(BuildContext context) {
    final notes = node.notesTemplate ?? 'Customer reports [issue]. Add relevant details here.';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('NOTES TO INCLUDE IN SERVICETITAN', style: TextStyle(fontSize: 12, color: AppColors.text, fontWeight: FontWeight.w900, letterSpacing: .6)),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.deepNavy, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
            child: SelectableText(notes, style: const TextStyle(color: AppColors.text, height: 1.55)),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: notes));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notes copied.')));
              }
            },
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy Notes'),
          ),
        ],
      ),
    );
  }
}

class _ExceptionsTab extends StatelessWidget {
  const _ExceptionsTab({required this.node});

  final BookingPathNode node;

  @override
  Widget build(BuildContext context) {
    return _InfoBox(title: 'EXCEPTIONS / ASK SUPERVISOR IF', icon: Icons.report_problem_outlined, color: AppColors.orange, children: node.exceptions.isEmpty ? const ['No exceptions added yet.'] : node.exceptions);
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.title, required this.icon, required this.color, required this.children});

  final String title;
  final IconData icon;
  final Color color;
  final List<String> children;

  Color get background {
    if (color == AppColors.green) return AppColors.greenSoft;
    if (color == AppColors.red) return AppColors.redSoft;
    if (color == AppColors.yellow) return AppColors.yellowSoft;
    return AppColors.orangeSoft;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: .5)),
            ],
          ),
          const SizedBox(height: 10),
          ...children.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ', style: TextStyle(color: color, fontWeight: FontWeight.w900)),
                    Expanded(child: Text(item, style: const TextStyle(color: AppColors.text, height: 1.35))),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.results, required this.onOpen});

  final List<BookingSearchResult> results;
  final ValueChanged<BookingSearchResult> onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Search Results (${results.length})', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          if (results.isEmpty)
            const Text('No path matched this search yet. Try no AC, water heater, gas leak, WPQ, CCOF, emergency, membership, or same day cancellation.', style: TextStyle(color: AppColors.muted))
          else
            ...results.map((result) {
              final pathText = result.path.map((e) => e.title).join(' > ');
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onOpen(result),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.navy2, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                    child: Row(
                      children: [
                        Icon(result.node.icon, color: result.node.color, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(result.node.title, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 3),
                              Text(pathText, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
