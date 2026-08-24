# Standalone Email Template Generator

This branch is the isolated launch version of the Email Template Generator.

## Important

- The `main` branch remains the full CSR Productivity Hub demo.
- Do **not** deploy this branch with the existing GitHub Pages deployment workflow, because the repository has one Pages site and that would replace the full Hub site.
- The standalone branch has its own build-only CI workflow and does not deploy to Pages.

## Standalone entry point

`lib/main.dart` launches `EmailTemplatesScreen` directly inside a simple standalone shell.

## Intended production setup

Create a separate repository for this branch (recommended name: `csr-email-template-generator`) and deploy that repository independently.

## Required email-tool code

The email generator currently uses:

- `lib/screens/email_templates_screen.dart`
- `lib/data/business_unit_contacts.dart`
- `lib/data/demo_templates.dart`
- `lib/models/business_unit_contact.dart`
- `lib/models/template_option.dart`
- `lib/theme/app_theme.dart`
- `lib/widgets/app_card.dart`
- `lib/widgets/section_header.dart`
- `url_launcher`

The rest of the original Hub code is not launched by the standalone app.
