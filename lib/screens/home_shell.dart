import 'package:flutter/material.dart';

import '../services/cross_sell_store.dart';
import '../theme/app_theme.dart';
import 'add_cross_sell_screen.dart';
import 'dashboard_screen.dart';
import 'email_templates_screen.dart';
import 'my_cross_sells_screen.dart';
import 'reports_screen.dart';
import 'ticket_templates_screen.dart';
import 'validate_cross_sells_screen.dart';

enum HubPage {
  dashboard,
  myCrossSells,
  addCrossSell,
  validateCrossSells,
  emailTemplates,
  ticketTemplates,
  reports,
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final CrossSellStore store = CrossSellStore();
  HubPage selectedPage = HubPage.dashboard;

  String get pageTitle {
    switch (selectedPage) {
      case HubPage.dashboard:
        return 'Dashboard';
      case HubPage.myCrossSells:
        return 'My Cross-Sells';
      case HubPage.addCrossSell:
        return 'Add Cross-Sell';
      case HubPage.validateCrossSells:
        return 'Validate Cross-Sells';
      case HubPage.emailTemplates:
        return 'Email Templates';
      case HubPage.ticketTemplates:
        return 'Ticket / Note Templates';
      case HubPage.reports:
        return 'Reports & Export';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          body: Row(
            children: [
              _Sidebar(
                selectedPage: selectedPage,
                onChanged: (page) => setState(() => selectedPage = page),
              ),
              Expanded(
                child: Column(
                  children: [
                    _TopBar(title: pageTitle),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: _buildPage(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPage() {
    switch (selectedPage) {
      case HubPage.dashboard:
        return DashboardScreen(store: store, goToAdd: () => setState(() => selectedPage = HubPage.addCrossSell));
      case HubPage.myCrossSells:
        return MyCrossSellsScreen(store: store);
      case HubPage.addCrossSell:
        return AddCrossSellScreen(store: store, onSaved: () => setState(() => selectedPage = HubPage.myCrossSells));
      case HubPage.validateCrossSells:
        return ValidateCrossSellsScreen(store: store);
      case HubPage.emailTemplates:
        return const EmailTemplatesScreen();
      case HubPage.ticketTemplates:
        return const TicketTemplatesScreen();
      case HubPage.reports:
        return ReportsScreen(store: store);
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.text)),
          const Spacer(),
          const CircleAvatar(backgroundColor: AppColors.blueSoft, child: Icon(Icons.person, color: AppColors.blue)),
          const SizedBox(width: 10),
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Abdelrahman H.', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
              Text('CSR Agent', style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.selectedPage, required this.onChanged});

  final HubPage selectedPage;
  final ValueChanged<HubPage> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 255,
      color: AppColors.deepNavy,
      child: Column(
        children: [
          Container(
            height: 92,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: const Row(
              children: [
                CircleAvatar(backgroundColor: AppColors.blue, child: Icon(Icons.hub, color: Colors.white)),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CSR Hub', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                      Text('Productivity & Sales', style: TextStyle(color: Color(0xFF9DB2C7), fontSize: 11, letterSpacing: 1)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _NavItem(icon: Icons.dashboard_outlined, label: 'Dashboard', page: HubPage.dashboard, selected: selectedPage == HubPage.dashboard, onTap: onChanged),
          _NavItem(icon: Icons.list_alt, label: 'My Cross-Sells', page: HubPage.myCrossSells, selected: selectedPage == HubPage.myCrossSells, onTap: onChanged),
          _NavItem(icon: Icons.add_box_outlined, label: 'Add Cross-Sell', page: HubPage.addCrossSell, selected: selectedPage == HubPage.addCrossSell, onTap: onChanged),
          _NavItem(icon: Icons.verified_outlined, label: 'Validate Cross-Sells', page: HubPage.validateCrossSells, selected: selectedPage == HubPage.validateCrossSells, onTap: onChanged),
          _NavItem(icon: Icons.email_outlined, label: 'Email Templates', page: HubPage.emailTemplates, selected: selectedPage == HubPage.emailTemplates, onTap: onChanged),
          _NavItem(icon: Icons.article_outlined, label: 'Ticket / Note Templates', page: HubPage.ticketTemplates, selected: selectedPage == HubPage.ticketTemplates, onTap: onChanged),
          _NavItem(icon: Icons.bar_chart, label: 'Reports', page: HubPage.reports, selected: selectedPage == HubPage.reports, onTap: onChanged),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.all(18),
            child: Text('Demo version • data is stored in memory', style: TextStyle(color: Color(0xFF9DB2C7), fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.page, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final HubPage page;
  final bool selected;
  final ValueChanged<HubPage> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onTap(page),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: selected ? AppColors.blue : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
            ],
          ),
        ),
      ),
    );
  }
}
