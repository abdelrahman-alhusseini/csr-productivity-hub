import '../models/template_option.dart';

const emailTemplates = [
  TemplateOption(
    title: 'Membership Cancellation Request',
    description: 'Send to Membership Team when a customer wants to cancel a membership.',
    to: 'memberships@michaelandson.com',
    fields: ['Customer Name', 'Location Link', 'Agent Name'],
  ),
  TemplateOption(
    title: 'BMT Payment',
    description: 'Send when a customer needs help with BMT payment, balance, or payment method.',
    to: 'bmtinvoices@michaelandson.com',
    fields: ['Customer Name', 'Payment Request', 'Phone Number', 'ServiceTitan Link', 'Agent Name'],
  ),
  TemplateOption(
    title: 'Canceled Job Confirmation',
    description: 'Send to customer after verifying that the job/service is allowed to be cancelled.',
    to: 'Customer email address',
    cc: 'csr.management@michaelandson.com',
    fields: ['Customer Email', 'Customer Name', 'Service Type'],
  ),
  TemplateOption(
    title: 'COI Request (NC & SC)',
    description: 'Request a Certificate of Insurance for NC or SC customers.',
    to: 'Business Unit contact sheet',
    cc: 'csr.management@michaelandson.com',
    fields: ['Business Unit', 'Customer Info', 'Delivery Method', 'Name', 'Address', 'Phone Number', 'Email Address', 'ServiceTitan Link', 'Agent Name'],
  ),
  TemplateOption(
    title: 'COI Request (VA, MD & DC)',
    description: 'Request a Certificate of Insurance for VA, MD, or DC customers.',
    to: 'christian.madrid@michaelandson.com',
    cc: 'csr.management@michaelandson.com',
    fields: ['Customer Info', 'Delivery Method', 'Name', 'Address', 'Phone Number', 'Email Address', 'ServiceTitan Link', 'Agent Name'],
  ),
  TemplateOption(
    title: 'CSR Kudos',
    description: 'Send when a customer calls to give kudos to a CSR or internal employee.',
    to: 'CSR.Management@michaelandson.com',
    cc: 'danielle.myrick@michaelandson.com; dispatch@michaelandson.com; richmondcsr@michaelandson.com',
    fields: ['Customer Name', 'Employee Name', 'Kudos Details', 'ServiceTitan Link', 'Agent Name'],
  ),
  TemplateOption(
    title: 'Customer Follow Up',
    description: 'Send after checking the Customer Resolution process and confirming email follow-up is needed.',
    to: 'Business Unit contact sheet',
    cc: 'csr.concierge@michaelandson.com',
    fields: ['Audience / Business Unit', 'Customer Name', 'Issue', 'Job Number', 'ServiceTitan Link', 'Follow Up Method', 'Resolution Needed', 'Agent Name'],
  ),
  TemplateOption(
    title: 'Fleet Complaint',
    description: 'Send when someone reports a Michael & Son vehicle complaint.',
    to: 'Fleet@michaelandson.com',
    cc: 'CSR.Management@michaelandson.com',
    fields: ['Vehicle Info', 'Time of Incident', 'Location / Road / Landmark', 'Detailed Description', 'Caller Contact Info', 'Agent Name'],
  ),
  TemplateOption(
    title: 'Potential Membership Customer',
    description: 'Send to a customer interested in Home Service Membership information.',
    to: 'Customer email address',
    cc: 'CSR.Management@michaelandson.com',
    fields: ['Customer Email', 'Customer Name'],
  ),
  TemplateOption(
    title: 'QMID Request',
    description: 'Send customer their QMID for an installed HVAC system.',
    to: 'Customer email address',
    cc: 'CSR.Management@michaelandson.com',
    fields: ['Customer Email', 'Customer Name', 'QMID'],
  ),
  TemplateOption(
    title: 'Review Link Request',
    description: 'Send to Customer Relations when a customer requests a review link.',
    to: 'csr.concierge@michaelandson.com',
    cc: 'CSR.Management@michaelandson.com',
    fields: ['Customer Name', 'Customer Info', 'ServiceTitan Link', 'Customer Email', 'Agent Name'],
  ),
  TemplateOption(
    title: 'Technician Kudos',
    description: 'Send when a customer calls to give kudos to a technician.',
    to: 'Employee Business Unit contact sheet',
    cc: 'csr.concierge@michaelandson.com; Regional Manager',
    fields: ['Business Unit', 'Customer Name', 'Employee Name', 'Kudos Details', 'ServiceTitan Link', 'Agent Name'],
  ),
  TemplateOption(
    title: 'Tool Left Behind',
    description: 'Send when a technician left a tool or equipment at the customer location.',
    to: 'Business Unit Department Email',
    cc: 'csr.management@michaelandson.com; tech; dispatch',
    fields: ['Business Unit', 'Tech Name', 'Tool / Equipment', 'Location at Home', 'ServiceTitan Link', 'Agent Name'],
  ),
  TemplateOption(
    title: 'Urgent List Booking',
    description: 'Send after booking an appointment with the URGENT LIST tag added.',
    to: 'Business Unit Department Email',
    cc: 'CSR.Management@michaelandson.com; dispatch@michaelandson.com',
    fields: ['Business Unit', 'Customer Name', 'Issue / Reason', 'ServiceTitan Link', 'Agent Name'],
  ),
  TemplateOption(
    title: 'WPQ Request to Schedule',
    description: 'Request department scheduling for WPQs such as R&D drain/water line, HVAC parts, or electrical with permit.',
    to: 'Business Unit contact sheet',
    fields: ['Business Unit', 'Customer Name', 'Estimate Name', 'Price', 'Phone Number', 'ServiceTitan Link', 'Agent Name'],
  ),

  TemplateOption(
    title: 'HVAC Inspection / Tune-Up Tasks',
    description: 'Send the standard list of HVAC inspection tasks and maintenance exclusions to a customer.',
    to: 'Customer email address',
    cc: 'CSR.Management@michaelandson.com',
    fields: ['Customer Email', 'Customer Name'],
  ),
  TemplateOption(
    title: 'WPQ Job Booking Notification',
    description: 'Notify the business unit, dispatch, and technician after booking a WPQ job.',
    to: 'Business Unit contact sheet; dispatch@michaelandson.com; technician',
    cc: 'csr.management@michaelandson.com',
    fields: ['Business Unit', 'Tech Email', 'Job Number', 'Job Date', 'Job Details', 'Tech Name', 'Previous Job #', 'Upcoming Job #', 'Additional Notes', 'Agent Name'],
  ),
  TemplateOption(
    title: 'W-9',
    description: 'Send the completed W-9 form to the customer.',
    to: 'Customer email address',
    cc: 'CSR.Management@michaelandson.com',
    fields: ['Customer Email', 'Customer Name'],
  ),
];

const ticketTemplates = [
  TemplateOption(
    title: 'Customer Says Appointment Was Already Cancelled',
    description: 'Use when customer calls after tech is still on the way.',
    fields: ['Customer Name', 'Job Number', 'Appointment Date', 'Arrival Window', 'Action Taken'],
  ),
  TemplateOption(
    title: 'Membership Billing Issue',
    description: 'Use for membership charge/cancellation confusion.',
    fields: ['Customer Name', 'Customer Link', 'Location Link', 'Issue', 'Requested Action'],
  ),
  TemplateOption(
    title: 'Failed Inspection / Safety Concern',
    description: 'Use when inspector/tech reports safety-related issue.',
    fields: ['Customer Name', 'Job Number', 'Trade', 'Issue Found', 'Next Step'],
  ),
];
