import 'package:flutter/material.dart';

void main() {
  runApp(const IaxtechApp());
}

class IaxtechApp extends StatelessWidget {
  const IaxtechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IA-XTECH',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF07110C),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF39F58A),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const PortalPage(),
    );
  }
}

class PortalPage extends StatelessWidget {
  const PortalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('IA-XTECH')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Selecione uma opção', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 28),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: [
                    _PortalCard(label: 'Clientes', icon: Icons.badge_outlined, onTap: () {}),
                    _PortalCard(label: 'Suporte', icon: Icons.support_agent, onTap: () {}),
                    _PortalCard(label: 'Agenda', icon: Icons.event_note_outlined, onTap: () {}),
                    _PortalCard(
                      label: 'Gestão IA',
                      icon: Icons.settings_outlined,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const GestaoPage()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PortalCard extends StatelessWidget {
  const _PortalCard({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      height: 125,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(top: 14, left: 14, child: Icon(icon, color: const Color(0xFF39F58A), size: 30)),
              Center(child: Text(label, style: const TextStyle(color: Color(0xFF39F58A), fontWeight: FontWeight.bold, fontSize: 17))),
            ],
          ),
        ),
      ),
    );
  }
}

class GestaoPage extends StatelessWidget {
  const GestaoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestão IA')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _MenuSection(title: 'Cadastros', icon: Icons.people_outline, items: ['Clientes', 'Fornecedores']),
          _MenuSection(title: 'Comercial', icon: Icons.assignment_outlined, items: ['Orçamentos', 'Adicionais', 'Contratos', 'Implantações']),
          _MenuSection(title: 'Financeiro', icon: Icons.account_balance_wallet_outlined, items: ['Contas a receber', 'Contas a pagar', 'Vencimentos do dia', 'Cobranças', 'Notas fiscais', 'Livro caixa']),
        ],
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.title, required this.icon, required this.items});

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Icon(icon, color: const Color(0xFF39F58A)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        children: [
          for (final item in items)
            ListTile(
              leading: const Icon(Icons.chevron_right, color: Color(0xFF9FB3A6)),
              title: Text(item),
              onTap: () {},
            ),
        ],
      ),
    );
  }
}
