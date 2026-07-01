import 'package:flutter/material.dart';

import '../models/cross_sell.dart';
import '../services/cross_sell_store.dart';
import '../widgets/app_card.dart';
import '../widgets/section_header.dart';

class AddCrossSellScreen extends StatefulWidget {
  const AddCrossSellScreen({super.key, required this.store, required this.onSaved});

  final CrossSellStore store;
  final VoidCallback onSaved;

  @override
  State<AddCrossSellScreen> createState() => _AddCrossSellScreenState();
}

class _AddCrossSellScreenState extends State<AddCrossSellScreen> {
  final formKey = GlobalKey<FormState>();
  final jobNumber = TextEditingController();
  final jobLink = TextEditingController();
  final originalJobLink = TextEditingController();
  final customerName = TextEditingController();
  final notes = TextEditingController();

  String originalType = 'HVAC';
  String crossSellType = 'Plumbing';
  DateTime bookedDate = DateTime.now();

  @override
  void dispose() {
    jobNumber.dispose();
    jobLink.dispose();
    originalJobLink.dispose();
    customerName.dispose();
    notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Add Cross-Sell',
          subtitle: 'Submit a cross-sell opportunity for supervisor validation.',
        ),
        const SizedBox(height: 22),
        AppCard(
          child: Form(
            key: formKey,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _departmentDropdown('Original Call Type', originalType, (value) => setState(() => originalType = value!))),
                    const SizedBox(width: 18),
                    Expanded(child: _departmentDropdown('Cross-Sell Type', crossSellType, (value) => setState(() => crossSellType = value!))),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: _input('Job Number', jobNumber, required: true)),
                    const SizedBox(width: 18),
                    Expanded(child: _input('Job Link', jobLink, required: true)),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: _input('Original Job Link (Optional)', originalJobLink)),
                    const SizedBox(width: 18),
                    Expanded(child: _input('Customer Name (Optional)', customerName)),
                  ],
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: notes,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Cross-Sell Details / Notes',
                    hintText: 'Example: Customer called for HVAC no cooling. Agent asked about plumbing and booked a leaking faucet estimate.',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Notes are required' : null,
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(onPressed: () => formKey.currentState?.reset(), child: const Text('Clear')),
                    const SizedBox(width: 12),
                    FilledButton.icon(onPressed: _save, icon: const Icon(Icons.send), label: const Text('Submit')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _departmentDropdown(String label, String value, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      items: const ['HVAC', 'Plumbing', 'Electrical', 'Remodeling', 'Restoration', 'Other']
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label),
    );
  }

  Widget _input(String label, TextEditingController controller, {bool required = false}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: required ? '$label *' : label),
      validator: required ? (value) => value == null || value.trim().isEmpty ? '$label is required' : null : null,
    );
  }

  void _save() {
    if (!formKey.currentState!.validate()) return;
    widget.store.add(
      CrossSell(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        agentName: 'Abdelrahman H.',
        originalCallType: originalType,
        crossSellType: crossSellType,
        jobNumber: jobNumber.text.trim(),
        jobLink: jobLink.text.trim(),
        originalJobLink: originalJobLink.text.trim().isEmpty ? null : originalJobLink.text.trim(),
        customerName: customerName.text.trim().isEmpty ? null : customerName.text.trim(),
        dateBooked: bookedDate,
        notes: notes.text.trim(),
        status: CrossSellStatus.pending,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cross-sell submitted for validation.')));
    widget.onSaved();
  }
}
