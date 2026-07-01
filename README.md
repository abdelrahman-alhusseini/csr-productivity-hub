# CSR Productivity & Sales Tracking Hub Demo

Flutter web demo for an internal CSR productivity hub.

## Current demo features

- Dashboard overview
- Add Cross-Sell form
- My Cross-Sells tracking
- Supervisor Cross-Sell validation
- Email Template Generator
  - Includes the copied CCO email templates
  - Adds HVAC inspection / tune-up tasks email
  - Adds WPQ job booking notification email
  - Pulls Business Unit emails from the 2026 contact sheet for templates that need department contacts
  - Uses searchable template and Business Unit selectors
  - Generates To, CC, Subject, and Body
  - Opens the generated email in the user's default email app using mailto links
  - Keeps Copy Body and Copy Full Email buttons as backup for long emails
- Ticket / Note Template Generator
- Reports page

## Run

```powershell
cd csr_productivity_hub_demo
flutter pub get
flutter run -d chrome
```

This is still a no-backend demo. Data resets on refresh.
