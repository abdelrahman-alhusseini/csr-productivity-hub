class TemplateOption {
  const TemplateOption({
    required this.title,
    required this.description,
    required this.fields,
    this.to = '',
    this.cc = '',
  });

  final String title;
  final String description;
  final List<String> fields;
  final String to;
  final String cc;
}
