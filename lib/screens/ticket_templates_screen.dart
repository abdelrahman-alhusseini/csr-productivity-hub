import 'package:flutter/material.dart';

import '../data/demo_templates.dart';
import '../models/template_option.dart';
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

  String _value(String key) => controllers[key]?.text.trim().isEmpty ?? true ? '________' : controllers[key]!.text.trim();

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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Ticket / Note Template Generator',
          subtitle: 'Create structured ServiceTitan notes and internal tickets with the required details.',
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _formCard()),
            const SizedBox(width: 20),
            Expanded(child: _previewCard()),
          ],
        ),
      ],
    );
  }

  Widget _formCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<TemplateOption>(
            value: selected,
            items: ticketTemplates.map((template) => DropdownMenuItem(value: template, child: Text(template.title))).toList(),
            onChanged: (value) => setState(() => selected = value!),
            decoration: const InputDecoration(labelText: 'Ticket Type'),
          ),
          const SizedBox(height: 12),
          Text(selected.description),
          const SizedBox(height: 18),
          ...selected.fields.map((field) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: controllers.putIfAbsent(field, () => TextEditingController()),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(labelText: field),
                ),
              )),
        ],
      ),
    );
  }

  Widget _previewCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Generated Ticket / Note', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(14)),
            child: SelectableText(generatedTicket, style: const TextStyle(height: 1.5)),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.copy), label: const Text('Copy')),
              const SizedBox(width: 10),
              FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.download), label: const Text('Download')),
            ],
          ),
        ],
      ),
    );
  }
}
