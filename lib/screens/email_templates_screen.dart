import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/business_unit_contacts.dart';
import '../data/demo_templates.dart';
import '../models/business_unit_contact.dart';
import '../models/template_option.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/section_header.dart';

class EmailTemplatesScreen extends StatefulWidget {
  const EmailTemplatesScreen({super.key});

  @override
  State<EmailTemplatesScreen> createState() => _EmailTemplatesScreenState();
}

class _EmailTemplatesScreenState extends State<EmailTemplatesScreen> {
  TemplateOption selected = emailTemplates.first;
  final Map<String, TextEditingController> controllers = {};
  BusinessUnitContact? selectedBusinessUnit;

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _value(String key) {
    final text = controllers[key]?.text.trim() ?? '';
    return text.isEmpty ? '________' : text;
  }

  String _optionalValue(String key) {
    final text = controllers[key]?.text.trim() ?? '';
    return text.isEmpty ? '' : text;
  }

  bool _usesBusinessUnitContact() {
    return selected.fields.any((field) => field.toLowerCase().contains('business unit')) ||
        selected.to.toLowerCase().contains('business unit');
  }

  String get _businessUnitName {
    if (selectedBusinessUnit != null) return selectedBusinessUnit!.businessUnit;
    final direct = _optionalValue('Business Unit');
    if (direct.isNotEmpty) return direct;
    final audience = _optionalValue('Audience / Business Unit');
    if (audience.isNotEmpty) return audience;
    return '________';
  }

  String get _businessUnitEmail => selectedBusinessUnit?.email ?? 'Select a business unit';

  String get _manualToEmail => _optionalValue('To Email Override');

  String get _agentName => _optionalValue('Agent Name');


  bool _isOptionalField(String field) {
    final lower = field.toLowerCase();
    return lower.contains('optional') || lower == 'agent name' || lower.contains('additional notes');
  }

  List<String> get _missingRequiredFields {
    final missing = <String>[];

    for (final field in selected.fields) {
      if (_isOptionalField(field)) continue;

      if (field.toLowerCase().contains('business unit')) {
        if (selectedBusinessUnit == null) {
          missing.add(field);
        }
        continue;
      }

      if ((controllers[field]?.text.trim() ?? '').isEmpty) {
        missing.add(field);
      }
    }

    return missing;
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

  String get _closing {
    if (_agentName.isEmpty) return 'Thank you,';
    return 'Thank you,\n$_agentName';
  }

  String get generatedTo {
    if (_manualToEmail.isNotEmpty) {
      return _manualToEmail;
    }

    // Any template addressed to the Membership Team should use the real
    // Memberships inbox, not a placeholder display name.
    if (selected.to.toLowerCase().contains('membership team')) {
      return 'memberships@michaelandson.com';
    }

    if (_usesBusinessUnitContact()) {
      if (selected.title == 'WPQ Request to Schedule') {
        return selectedBusinessUnit == null ? 'Select a business unit' : selectedBusinessUnit!.email;
      }
      if (selected.title == 'WPQ Job Booking Notification') {
        final techEmail = _optionalValue('Tech Email');
        final techPart = techEmail.isEmpty ? 'Tech email' : techEmail;
        return selectedBusinessUnit == null ? 'Select a business unit; dispatch@michaelandson.com; $techPart' : '${selectedBusinessUnit!.email}; dispatch@michaelandson.com; $techPart';
      }
      return _businessUnitEmail;
    }

    if (selected.to.toLowerCase().contains('customer email address')) {
      final customerEmail = _optionalValue('Customer Email');
      return customerEmail.isEmpty ? 'Customer email address' : customerEmail;
    }

    return selected.to.isEmpty ? 'Not specified' : selected.to;
  }

  static const String _requiredManagementCc = 'csr.management@michaelandson.com';

  String get generatedCc {
    final existingParts = selected.cc
        .split(RegExp(r'[;,]'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();

    final alreadyIncluded = existingParts.any(
      (part) => part.toLowerCase() == _requiredManagementCc.toLowerCase(),
    );

    if (!alreadyIncluded) {
      existingParts.add(_requiredManagementCc);
    }

    return existingParts.join('; ');
  }

  String get generatedSubject {
    switch (selected.title) {
      case 'Membership Cancellation Request':
        return 'Membership Team - ${_value('Customer Name')} - Membership Cancellation Request';
      case 'BMT Payment':
        return 'BMT - ${_value('Customer Name')} - Payments';
      case 'Canceled Job Confirmation':
        return 'Michael & Son Services Appointment Cancellation';
      case 'COI Request (NC & SC)':
        return '$_businessUnitName - ${_value('Customer Info')} - COI Request';
      case 'COI Request (VA, MD & DC)':
        return 'Christian Madrid - ${_value('Customer Info')} - COI Request';
      case 'CSR Kudos':
        return 'CSR Leadership - ${_value('Employee Name')} - KUDOS';
      case 'Customer Follow Up':
        return '$_businessUnitName - ${_value('Customer Name')} - ${_value('Issue')}';
      case 'Fleet Complaint':
        return 'Fleet - Driver/Truck - Complaint';
      case 'Potential Membership Customer':
        return 'Michael & Son Services: Unlock Exclusive Home Service Savings';
      case 'QMID Request':
        return 'Michael & Son Services: QMID Request';
      case 'Review Link Request':
        return 'Customer Relations - ${_value('Customer Info')} - Request for review link';
      case 'Technician Kudos':
        return '$_businessUnitName - ${_value('Employee Name')} - KUDOS';
      case 'Tool Left Behind':
        return '$_businessUnitName - ${_value('Tech Name')} - Tools Left';
      case 'Urgent List Booking':
        return '$_businessUnitName - ${_value('Customer Name')} - URGENT APPOINTMENT - ${_value('Issue / Reason')}';
      case 'WPQ Request to Schedule':
        return '$_businessUnitName - ${_value('Customer Name')} - Request to schedule WPQ';
      case 'HVAC Inspection / Tune-Up Tasks':
        return 'Michael & Son Services HVAC Inspection Tasks';
      case 'WPQ Job Booking Notification':
        return '$_businessUnitName - ${_value('Job Number')} - ${_value('Job Date')} - WPQ';
      case 'W-9':
        return 'Michael & Son Services W-9';
      default:
        return '${selected.title} - ${_value('Customer Name')}';
    }
  }

  String get generatedEmail {
    switch (selected.title) {
      case 'Membership Cancellation Request':
        return '''Hi Membership Team,

I hope you’re doing well.

Customer ${_value('Customer Name')} would like to cancel their membership for the location below:

${_value('Location Link')}

Please review the account and process the membership cancellation.

$_closing''';

      case 'BMT Payment':
        return '''Hello,

${_value('Customer Name')} would like to ${_value('Payment Request')}. They can best be reached at ${_value('Phone Number')}.

${_value('ServiceTitan Link')}

$_closing''';

      case 'Canceled Job Confirmation':
        return '''Dear ${_value('Customer Name')},

Thank you for choosing Michael & Son Services. We’ve received your request to cancel your upcoming ${_value('Service Type')} appointment. Your appointment has been successfully canceled, and no further action is needed at this time.

If you need assistance in the future or would like to reschedule, we’d be happy to help. Please don’t hesitate to contact us at 1-800-948-6453.

We appreciate the opportunity to have served you and hope to work with you again.

Warm regards,
Customer Service Team
Michael & Son Services Inc
1-800-948-6453''';

      case 'COI Request (NC & SC)':
      case 'COI Request (VA, MD & DC)':
        return '''Hello,

Please ${_value('Delivery Method')} a COI to:

Name: ${_value('Name')}
Address: ${_value('Address')}
Phone Number: ${_value('Phone Number')}
Email Address: ${_value('Email Address')}

${_value('ServiceTitan Link')}

$_closing''';

      case 'CSR Kudos':
      case 'Technician Kudos':
        return '''Hello,

${_value('Customer Name')} called in to give kudos to ${_value('Employee Name')}. ${_value('Employee Name')} provided superior service: ${_value('Kudos Details')}.

${_value('ServiceTitan Link')}

$_closing''';

      case 'Customer Follow Up':
        return '''Hello,

${_value('Customer Name')} reported ${_value('Issue')} related to Job #${_value('Job Number')}.

${_value('ServiceTitan Link')}

Please follow up by ${_value('Follow Up Method')} with ${_value('Resolution Needed')} as soon as possible.

$_closing''';

      case 'Fleet Complaint':
        return '''Hello,

Vehicle Information: ${_value('Vehicle Info')}

Time of Incident: ${_value('Time of Incident')}

Location / Road / Landmark: ${_value('Location / Road / Landmark')}

Detailed Description: ${_value('Detailed Description')}

Caller Contact Information: ${_value('Caller Contact Info')}

$_closing''';

      case 'Potential Membership Customer':
        return '''Dear ${_value('Customer Name')},

Thank you for your interest in our Home Service Membership — designed to provide comfort, protection, and big savings all year long!

Here’s what you’ll receive as a valued member:

🔧 Priority Access & Discounts

15% OFF Plumbing & Electrical Service Call Fees (Standard, Emergency, Sunday, and Holiday)

15% OFF HVAC Diagnostic Fees (Standard, Emergency, Sunday, and Holiday)

15% OFF all Repairs and Services

15% OFF all HVAC System Replacements

🛠 Proactive Maintenance – Included with Your Membership

Annual Heating Inspection

Annual Cooling Inspection

Annual Plumbing Inspection

Annual Electrical Inspection

📲 Stay Alert with Optional Video Upgrade
Enhance your membership with advanced features like video monitoring via our app. You’ll receive real-time system notifications if something goes wrong — helping you stay ahead of costly problems.

You can choose to pay for your membership either monthly or annually, giving you flexibility and convenience in how you manage your payments.

Have questions or ready to enroll?
We’re here to help — please give us a call at 1-833-539-7886

Thank you for choosing us to protect your home and comfort.

https://michaelandson.com/uploads/MEMBERSHIP-2025-MICHAELANDSON.pdf''';

      case 'QMID Request':
        return '''Hello ${_value('Customer Name')},

Thank you for reaching out! I’m happy to help with this.

Your QMID for the HVAC system installed at your home is: ${_value('QMID')}

If you have any additional questions or need further assistance, please feel free to contact our team at 1-800-948-6453.

Thank you for choosing Michael and Son Services.''';

      case 'Review Link Request':
        return '''Hello,

${_value('Customer Name')} is requesting the link to leave a review in reference to their service on:

${_value('ServiceTitan Link')}

Their email address is ${_value('Customer Email')}.

$_closing''';

      case 'Tool Left Behind':
        return '''Hello,

${_value('Tech Name')} left ${_value('Tool / Equipment')} at ${_value('Location at Home')}. Please pick up or call the customer to arrange a time to retrieve the ${_value('Tool / Equipment')}.

${_value('ServiceTitan Link')}

$_closing''';

      case 'Urgent List Booking':
        return '''Hello,

I have just booked an appointment for ${_value('Customer Name')} in $_businessUnitName. The issue is ${_value('Issue / Reason')}. The “URGENT LIST” tag has been added. Thank you!

${_value('ServiceTitan Link')}

$_closing''';

      case 'WPQ Request to Schedule':
        return '''Hello,

${_value('Customer Name')} would like to move forward with the ${_value('Estimate Name')} for ${_value('Price')}. They can best be reached at ${_value('Phone Number')}.

${_value('ServiceTitan Link')}

$_closing''';

      case 'HVAC Inspection / Tune-Up Tasks':
        return '''Dear ${_value('Customer Name')},

Please find the list of tasks that are to be done during HVAC inspections.

Adding refrigerant/freon/coolant is not included in maintenance. Tech will quote the price on site.
Chemical cleaning is not included in maintenance. Tech will quote the price on site.
Filter change is not included in maintenance. Tech will quote the price on site.

Indoor Unit Tasks:
- Disinfect work area
- Check thermostat
- Confirm system operation
- Inspect air filter
- Clean and inspect cabinet interior and exterior
- Clean and inspect blower, blower motor and blower compartment
- Spray disinfectant inside blower compartment and return
- Clean and inspect coil, pan, and condensate drain
- Check capacitor and all wiring/connections
- Visual inspection of circuit boards
- Check power switch or service disconnect
- Check for proper voltage supply
- Check all safeties are functioning
- Check motor amps
- Check for CO and smoke detection and safety
- Visual inspection of all duct connections

Outdoor Unit Tasks:
- Confirm operation
- Remove and inspect disconnect
- Clean and inspect inside cabinet and coil
- Visually inspect fan blades and motor
- Clean coil and unit with water and hose
- Tighten and check all wiring and connections
- Inspect and test capacitor
- Inspect hard start or start assist
- Check compressor and condenser fan amps and ratings
- Verify all safeties are connected and working
- Inspect refrigerant lines, valves, and ensure they are capped properly
- Review age, condition, efficiency, and expected problems/concerns

If you need assistance in the future or would like to reschedule, we’d be happy to help. Please don’t hesitate to contact us at 1-800-948-6453.

We appreciate the opportunity to have served you and hope to work with you again.

Warm regards,
Customer Service Team
Michael & Son Services Inc
1-800-948-6453''';

      case 'WPQ Job Booking Notification':
        return '''Dear All,

Please note I booked this WPQ job for ${_value('Job Date')}, where they will be ${_value('Job Details')}.

Technician: ${_value('Tech Name')}
Previous Job #: ${_value('Previous Job #')}
Upcoming Job #: ${_value('Upcoming Job #')}
Date: ${_value('Job Date')}
Additional Notes: ${_value('Additional Notes')}

$_closing''';

      case 'W-9':
        return '''Hello ${_value('Customer Name')},

As requested, please find attached a copy of our completed W-9 form for your records. If you have any additional questions or need further assistance, please feel free to contact our team at 1-800-948-6453.

Thank you for choosing Michael and Son Services.''';

      default:
        return '''Hello,

${selected.description}

$_closing''';
    }
  }

  String get fullEmailOutput => '''To: $generatedTo
CC: $generatedCc
Subject: $generatedSubject

$generatedEmail''';

  void _copyOutput() {
    if (!_validateRequiredFields()) return;
    Clipboard.setData(ClipboardData(text: fullEmailOutput));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Full email copied successfully.')),
    );
  }

  void _copyBodyOnly() {
    if (!_validateRequiredFields()) return;
    Clipboard.setData(ClipboardData(text: generatedEmail));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email body copied successfully.')),
    );
  }

  List<String> _validEmailRecipients(String raw) {
    return raw
        .split(RegExp(r'[;,]'))
        .map((part) => part.trim())
        .where((part) => part.contains('@'))
        .toList();
  }

  String _buildMailtoUriString({required bool includeBody}) {
    final toRecipients = _validEmailRecipients(generatedTo);
    final ccRecipients = _validEmailRecipients(generatedCc);

    final queryParts = <String>[
      'subject=${Uri.encodeComponent(generatedSubject)}',
      if (ccRecipients.isNotEmpty) 'cc=${Uri.encodeComponent(ccRecipients.join(','))}',
      if (includeBody) 'body=${Uri.encodeComponent(generatedEmail)}',
    ];

    return 'mailto:${toRecipients.join(',')}?${queryParts.join('&')}';
  }

  Future<void> _openInEmailApp() async {
    if (!_validateRequiredFields()) return;
    final toRecipients = _validEmailRecipients(generatedTo);

    if (toRecipients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid To email, customer email, or business unit before opening the email app.')),
      );
      return;
    }

    var includeBody = true;
    var uriString = _buildMailtoUriString(includeBody: includeBody);

    // Very long mailto links may fail silently in browsers/Windows. In that case,
    // open the draft with To/CC/Subject and copy the body so the agent can paste it.
    if (uriString.length > 1800) {
      includeBody = false;
      uriString = _buildMailtoUriString(includeBody: includeBody);
      await Clipboard.setData(ClipboardData(text: generatedEmail));
    }

    final opened = await launchUrl(Uri.parse(uriString), mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      await Clipboard.setData(ClipboardData(text: fullEmailOutput));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the email app. Full email copied to clipboard instead.')),
      );
      return;
    }

    if (!includeBody && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email body was long, so it was copied. Paste it into the email draft.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Email Template Generator',
          subtitle: 'Generate company-format emails with the correct To, CC, subject, and body.',
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 5, child: _formCard()),
            const SizedBox(width: 20),
            Expanded(flex: 6, child: _previewCard()),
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
          _searchableTemplatePicker(),
          const SizedBox(height: 12),
          Text(selected.description, style: const TextStyle(color: AppColors.muted, height: 1.4)),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.yellowSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.yellow.withOpacity(.45)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline_rounded, color: AppColors.yellow, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _usesBusinessUnitContact()
                        ? 'Choose the business unit and fill the fields. The tool will pull the correct department email from the contact sheet.'
                        : 'Fill the fields below. The tool will generate the To, CC, subject, and email body in the company format.',
                    style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w800, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _manualToEmailField(),
          const SizedBox(height: 12),
          ...selected.fields.map(
            (field) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildField(field),
            ),
          ),
        ],
      ),
    );
  }

  Widget _manualToEmailField() {
    final hasValidTo = _validEmailRecipients(generatedTo).isNotEmpty;
    final shouldHighlight = !hasValidTo;

    return TextField(
      controller: controllers.putIfAbsent('To Email Override', () => TextEditingController()),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: 'To Email Override (optional)',
        hintText: shouldHighlight ? 'Enter recipient email here' : 'Use only if you need to override the To email',
        helperText: shouldHighlight
            ? 'This template does not have a valid To email yet. Enter one here or select/fill the needed field below.'
            : 'Leave blank to use the template/customer/business unit email.',
        prefixIcon: const Icon(Icons.alternate_email_rounded),
      ),
    );
  }

  Widget _searchableTemplatePicker() {
    return _selectorBox(
      label: 'Template Type',
      value: selected.title,
      subtitle: selected.description,
      icon: Icons.article_outlined,
      onTap: _openTemplateSearch,
    );
  }

  Widget _searchableBusinessUnitPicker(String field) {
    return _selectorBox(
      label: 'Business Unit / Department',
      value: selectedBusinessUnit?.businessUnit ?? 'Select business unit',
      subtitle: selectedBusinessUnit?.email ?? 'Search by business unit, department, or email',
      icon: Icons.business_outlined,
      onTap: () => _openBusinessUnitSearch(field),
    );
  }

  Widget _selectorBox({
    required String label,
    required String value,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(color: Color(0x26000000), blurRadius: 14, offset: Offset(0, 6)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: AppColors.blue, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, color: AppColors.text, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.search_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }

  Future<void> _openTemplateSearch() async {
    final picked = await showDialog<TemplateOption>(
      context: context,
      builder: (context) => _SearchDialog<TemplateOption>(
        title: 'Choose Template',
        hintText: 'Search templates...',
        items: emailTemplates,
        selected: selected,
        itemTitle: (template) => template.title,
        itemSubtitle: (template) => template.description,
        matches: (template, query) {
          final q = query.toLowerCase();
          return template.title.toLowerCase().contains(q) || template.description.toLowerCase().contains(q);
        },
      ),
    );

    if (picked != null) {
      setState(() {
        selected = picked;
        selectedBusinessUnit = null;
        controllers['To Email Override']?.clear();
      });
    }
  }

  Future<void> _openBusinessUnitSearch(String field) async {
    final picked = await showDialog<BusinessUnitContact>(
      context: context,
      builder: (context) => _SearchDialog<BusinessUnitContact>(
        title: 'Choose Business Unit',
        hintText: 'Search business unit, title, task, or email...',
        items: businessUnitContacts,
        selected: selectedBusinessUnit,
        itemTitle: (contact) => contact.businessUnit,
        itemSubtitle: (contact) => contact.email,
        matches: (contact, query) {
          final q = query.toLowerCase();
          return contact.businessUnit.toLowerCase().contains(q) ||
              contact.email.toLowerCase().contains(q) ||
              contact.title.toLowerCase().contains(q) ||
              contact.taskAssignment.toLowerCase().contains(q) ||
              contact.comments.toLowerCase().contains(q);
        },
      ),
    );

    if (picked != null) {
      setState(() {
        selectedBusinessUnit = picked;
        controllers.putIfAbsent(field, () => TextEditingController()).text = picked.businessUnit;
      });
    }
  }

  Widget _buildField(String field) {
    if (field.toLowerCase().contains('business unit')) {
      return _searchableBusinessUnitPicker(field);
    }

    return TextField(
      controller: controllers.putIfAbsent(field, () => TextEditingController()),
      onChanged: (_) => setState(() {}),
      maxLines: _isLongField(field) ? 3 : 1,
      decoration: InputDecoration(labelText: field),
    );
  }

  bool _isLongField(String field) {
    final lower = field.toLowerCase();
    return lower.contains('description') ||
        lower.contains('details') ||
        lower.contains('resolution') ||
        lower.contains('address') ||
        lower.contains('link');
  }

  Widget _previewCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Generated Email', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          if (_missingRequiredFields.isNotEmpty) ...[
            _missingFieldsBanner(_missingRequiredFields),
            const SizedBox(height: 12),
          ],
          if (_usesBusinessUnitContact()) ...[
            _businessUnitPreview(),
            const SizedBox(height: 12),
          ],
          _metaRow('To', generatedTo),
          const SizedBox(height: 8),
          _metaRow('CC', generatedCc),
          const SizedBox(height: 8),
          _metaRow('Subject', generatedSubject),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 240, maxHeight: 430),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.deepNavy,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                child: SelectableText(
                  generatedEmail,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 14.5,
                    height: 1.55,
                    fontWeight: FontWeight.w600,
                    letterSpacing: .1,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(onPressed: _openInEmailApp, icon: const Icon(Icons.outgoing_mail), label: const Text('Open in Email App')),
              OutlinedButton.icon(onPressed: _copyBodyOnly, icon: const Icon(Icons.copy), label: const Text('Copy Body')),
              OutlinedButton.icon(onPressed: _copyOutput, icon: const Icon(Icons.copy_all), label: const Text('Copy Full Email')),
            ],
          ),
        ],
      ),
    );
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
              'Required before sending/copying: ${fields.join(', ')}',
              style: const TextStyle(color: AppColors.text, height: 1.35, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _businessUnitPreview() {
    final contact = selectedBusinessUnit;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.greenSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.green.withOpacity(.45)),
      ),
      child: Text(
        contact == null
            ? 'Business unit contact: not selected yet'
            : 'Business unit contact: ${contact.businessUnit}\nEmail: ${contact.email}${contact.title.isEmpty ? '' : '\nTitle: ${contact.title}'}',
        style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w700, height: 1.35),
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: AppColors.text, height: 1.35),
          children: [
            TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.w900)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}



class _SearchDialog<T> extends StatefulWidget {
  const _SearchDialog({
    required this.title,
    required this.hintText,
    required this.items,
    required this.itemTitle,
    required this.itemSubtitle,
    required this.matches,
    this.selected,
  });

  final String title;
  final String hintText;
  final List<T> items;
  final T? selected;
  final String Function(T item) itemTitle;
  final String Function(T item) itemSubtitle;
  final bool Function(T item, String query) matches;

  @override
  State<_SearchDialog<T>> createState() => _SearchDialogState<T>();
}

class _SearchDialogState<T> extends State<_SearchDialog<T>> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _closeDialog() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  void _pickItem(T item) {
    // Flutter Web sometimes keeps the TextField focused after typing and the
    // first click outside the field only releases focus. Using pointer-down on
    // the list item makes the selection happen immediately without needing Tab.
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = query.trim().isEmpty
        ? widget.items
        : widget.items.where((item) => widget.matches(item, query.trim())).toList();

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      backgroundColor: AppColors.navy,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 700),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (_) => _closeDialog(),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.close_rounded, color: AppColors.text, size: 26),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                autofocus: false,
                textInputAction: TextInputAction.search,
                style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w700),
                cursorColor: AppColors.yellow,
                onChanged: (value) => setState(() => query = value),
                onSubmitted: (_) {
                  if (filtered.isNotEmpty) _pickItem(filtered.first);
                },
                onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
                  suffixIcon: query.isEmpty
                      ? null
                      : Listener(
                          behavior: HitTestBehavior.opaque,
                          onPointerDown: (_) {
                            _searchController.clear();
                            setState(() => query = '');
                            _searchFocusNode.requestFocus();
                          },
                          child: const Padding(
                            padding: EdgeInsets.all(12),
                            child: Icon(Icons.close_rounded, color: AppColors.muted),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'No results found',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      )
                    : Scrollbar(
                        thumbVisibility: true,
                        child: ListView.separated(
                          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            final isSelected = item == widget.selected;

                            return _SearchResultTile(
                              title: widget.itemTitle(item),
                              subtitle: widget.itemSubtitle(item),
                              isSelected: isSelected,
                              onPick: () => _pickItem(item),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchResultTile extends StatefulWidget {
  const _SearchResultTile({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onPick,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onPick;

  @override
  State<_SearchResultTile> createState() => _SearchResultTileState();
}

class _SearchResultTileState extends State<_SearchResultTile> {
  bool hovering = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.isSelected
        ? AppColors.yellowSoft
        : hovering
            ? AppColors.cardHover
            : AppColors.card;
    final borderColor = widget.isSelected
        ? AppColors.yellow
        : hovering
            ? AppColors.muted2
            : AppColors.border;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => widget.onPick(),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => hovering = true),
        onExit: (_) => setState(() => hovering = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: widget.isSelected ? 1.4 : 1),
            boxShadow: hovering
                ? const [BoxShadow(color: Color(0x26000000), blurRadius: 16, offset: Offset(0, 8))]
                : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12.5,
                        height: 1.25,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (widget.isSelected)
                const Icon(Icons.check_circle_rounded, color: AppColors.yellow)
              else
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted2),
            ],
          ),
        ),
      ),
    );
  }
}
