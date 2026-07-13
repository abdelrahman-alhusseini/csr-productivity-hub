import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/demo_templates.dart';
import '../models/template_option.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/section_header.dart';

class TicketTemplatesScreen extends StatefulWidget {
  const TicketTemplatesScreen({super.key});

  @override
  State<TicketTemplatesScreen> createState() => _TicketTemplatesScreenState();
}

class _TicketTemplatesScreenState extends State<TicketTemplatesScreen> {
  TemplateOption selected = ticketTemplates.first;
  final Map<String, TextEditingController> controllers = {};

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _value(String key) {
    final value = controllers[key]?.text.trim() ?? '';
    return value.isEmpty ? '________' : value;
  }


  bool _isOptionalField(String field) {
    final lower = field.toLowerCase();
    return lower.contains('optional') || lower == 'agent name';
  }

  List<String> get _missingRequiredFields {
    return selected.fields
        .where((field) => !_isOptionalField(field))
        .where((field) => (controllers[field]?.text.trim() ?? '').isEmpty)
        .toList();
  }

  bool _validateRequiredFields() {
    final missing = _missingRequiredFields;
    if (missing.isEmpty) return true;

    final display = missing.take(4).join(', ');
    final extra = missing.length > 4 ? ' +${missing.length - 4} more' : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Complete required fields first: $display$extra')),
    );
    return false;
  }

  String get generatedTicket {
    if (selected.title == 'Customer Says Appointment Was Already Cancelled') {
      return '''Customer states the appointment was already cancelled.

Customer Name: ${_value('Customer Name')}
Job Number: ${_value('Job Number')}
Appointment Date: ${_value('Appointment Date')}
Arrival Window: ${_value('Arrival Window')}
Action Taken: ${_value('Action Taken')}

Please review and confirm the job status.''';
    }

    if (selected.title == 'Membership Billing Issue') {
      return '''Membership billing issue requires review.

Customer Name: ${_value('Customer Name')}
Customer Link: ${_value('Customer Link')}
Location Link: ${_value('Location Link')}
Issue: ${_value('Issue')}
Requested Action: ${_value('Requested Action')}

Please review and advise.''';
    }

    return '''Failed inspection / safety concern reported.

Customer Name: ${_value('Customer Name')}
Job Number: ${_value('Job Number')}
Trade: ${_value('Trade')}
Issue Found: ${_value('Issue Found')}
Next Step: ${_value('Next Step')}

Please review and advise next action.''';
  }

  Future<void> _copyTicket() async {
    if (!_validateRequiredFields()) return;
    await Clipboard.setData(ClipboardData(text: generatedTicket));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ticket / note copied successfully.')),
    );
  }

  void _clearFields() {
    for (final controller in controllers.values) {
      controller.clear();
    }
    setState(() {});
  }

  Future<void> _openTemplatePicker() async {
    final chosen = await showDialog<TemplateOption>(
      context: context,
      builder: (dialogContext) => _TicketTemplatePickerDialog(
        selected: selected,
        templates: ticketTemplates,
      ),
    );

    if (chosen == null) return;
    setState(() => selected = chosen);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Ticket / Note Template Generator',
            subtitle: 'Create structured ServiceTitan notes and internal tickets with the required details.',
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 960;
              if (!isWide) {
                return Column(
                  children: [
                    _formCard(),
                    const SizedBox(height: 20),
                    _previewCard(),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _formCard()),
                  const SizedBox(width: 20),
                  Expanded(child: _previewCard()),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _formCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _openTemplatePicker,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.navy2,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.yellowSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.sticky_note_2_rounded, color: AppColors.yellow),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ticket Type',
                          style: TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          selected.title,
                          style: const TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          selected.description,
                          style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.search_rounded, color: AppColors.muted),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.yellowSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.yellow.withOpacity(0.55)),
            ),
            child: Text(
              selected.description,
              style: const TextStyle(color: AppColors.text, height: 1.35, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 18),
          ...selected.fields.map(
            (field) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: controllers.putIfAbsent(field, () => TextEditingController()),
                onChanged: (_) => setState(() {}),
                minLines: _isLongField(field) ? 2 : 1,
                maxLines: _isLongField(field) ? 4 : 1,
                style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: field,
                  hintText: 'Enter $field',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isLongField(String field) {
    final lower = field.toLowerCase();
    return lower.contains('issue') || lower.contains('action') || lower.contains('next step') || lower.contains('requested');
  }


  Widget _missingFieldsBanner(List<String> fields) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.orangeSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.orange.withOpacity(.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.orange, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Required before copying: ${fields.join(', ')}',
              style: const TextStyle(color: AppColors.text, height: 1.35, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.yellow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.sticky_note_2_rounded, color: AppColors.deepNavy, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Generated Ticket / Note',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.text),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_missingRequiredFields.isNotEmpty) ...[
            _missingFieldsBanner(_missingRequiredFields),
            const SizedBox(height: 12),
          ],
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 310, maxHeight: 460),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.deepNavy,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10)),
              ],
            ),
            child: Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                child: SelectableText(
                  generatedTicket,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    height: 1.55,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: _copyTicket,
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy Ticket / Note'),
              ),
              OutlinedButton.icon(
                onPressed: _clearFields,
                icon: const Icon(Icons.cleaning_services_rounded),
                label: const Text('Clear Fields'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TicketTemplatePickerDialog extends StatefulWidget {
  const _TicketTemplatePickerDialog({
    required this.selected,
    required this.templates,
  });

  final TemplateOption selected;
  final List<TemplateOption> templates;

  @override
  State<_TicketTemplatePickerDialog> createState() => _TicketTemplatePickerDialogState();
}

class _TicketTemplatePickerDialogState extends State<_TicketTemplatePickerDialog> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  List<TemplateOption> get filteredTemplates {
    final query = searchController.text.trim().toLowerCase();
    if (query.isEmpty) return widget.templates;
    return widget.templates.where((template) {
      return template.title.toLowerCase().contains(query) || template.description.toLowerCase().contains(query);
    }).toList();
  }

  void _select(TemplateOption template) {
    searchFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(template);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
        backgroundColor: AppColors.navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 720),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Choose Ticket Template',
                        style: TextStyle(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        searchFocusNode.unfocus();
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.close_rounded, color: AppColors.text),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: searchController,
                  focusNode: searchFocusNode,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    hintText: 'Search ticket templates...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
                    suffixIcon: searchController.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              searchController.clear();
                              setState(() {});
                              searchFocusNode.unfocus();
                            },
                            icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: Scrollbar(
                    thumbVisibility: true,
                    child: ListView.separated(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: filteredTemplates.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final template = filteredTemplates[index];
                        final isSelected = template.title == widget.selected.title;
                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _select(template),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.yellowSoft : AppColors.navy2,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isSelected ? AppColors.yellow : AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.yellow : AppColors.cardSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.sticky_note_2_rounded,
                                    color: isSelected ? AppColors.deepNavy : AppColors.muted,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        template.title,
                                        style: const TextStyle(
                                          color: AppColors.text,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        template.description,
                                        style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.3),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected) const Icon(Icons.check_circle_rounded, color: AppColors.yellow),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
