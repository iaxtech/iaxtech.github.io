import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final senha = TextEditingController();
  bool carregando = false;

  @override
  void dispose() {
    email.dispose();
    senha.dispose();
    super.dispose();
  }

  Future<void> entrar() async {
    setState(() => carregando = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.text.trim(), password: senha.text);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const GestaoPage()));
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final mensagem = e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential' ? 'E-mail ou senha incorretos.' : 'Não foi possível entrar. Tente novamente.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagem)));
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  Future<void> esqueciSenha() async {
    final endereco = email.text.trim();
    if (endereco.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe seu e-mail primeiro.')));
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: endereco);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enviamos o link de redefinição para seu e-mail.')));
    } on FirebaseAuthException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Não foi possível enviar o e-mail de redefinição.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 430), child: Card(margin: const EdgeInsets.all(24), child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.memory_outlined, color: Color(0xFF39F58A), size: 64),
      const SizedBox(height: 12),
      Text('Gestão IA-XTECH', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: const Color(0xFF39F58A), fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      const Text('Entre com seu e-mail e senha.', style: TextStyle(color: Color(0xFF9FB3A6))),
      const SizedBox(height: 24),
      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.email_outlined))),
      const SizedBox(height: 14),
      TextField(controller: senha, obscureText: true, decoration: const InputDecoration(labelText: 'Senha', prefixIcon: Icon(Icons.lock_outline))),
      Align(alignment: Alignment.centerRight, child: TextButton(onPressed: esqueciSenha, child: const Text('Esqueci minha senha'))),
      const SizedBox(height: 8),
      SizedBox(width: double.infinity, child: FilledButton(onPressed: carregando ? null : entrar, child: Text(carregando ? 'Entrando...' : 'Entrar'))),
    ]))))));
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
                    _PortalCard(label: 'Clientes', icon: Icons.badge_outlined, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClientsPage()))),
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

class ClientsPage extends StatefulWidget {
  const ClientsPage({super.key});

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  final search = TextEditingController();
  String empresaFinanceiro = '';

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void abrirEdicao() {
    showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Editar cliente'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Cadastro único para IA-TECH e New IA-XTECH.'),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  value: empresaFinanceiro.isEmpty ? null : empresaFinanceiro,
                  decoration: const InputDecoration(labelText: 'Empresa do financeiro / destino da cobrança'),
                  items: const [
                    DropdownMenuItem(value: 'IA-TECH', child: Text('IA-TECH')),
                    DropdownMenuItem(value: 'New IA-XTECH', child: Text('New IA-XTECH')),
                  ],
                  onChanged: (value) => setDialogState(() => empresaFinanceiro = value ?? ''),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clientes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [Expanded(child: TextField(controller: search, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar cliente por nome ou CNPJ'))), const SizedBox(width: 12), FilledButton.icon(onPressed: abrirEdicao, icon: const Icon(Icons.person_add_alt_1), label: const Text('Novo cliente'))]),
          const SizedBox(height: 14),
          Row(children: [Text('Clientes cadastrados: 0', style: Theme.of(context).textTheme.titleMedium), const SizedBox(width: 18), const Chip(label: Text('Cadastro único'))]),
          const SizedBox(height: 18),
          Card(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [const Icon(Icons.people_outline, size: 44, color: Color(0xFF39F58A)), const SizedBox(height: 10), const Text('Nenhum cliente cadastrado.'), const SizedBox(height: 6), const Text('O cliente será criado uma única vez e poderá usar o financeiro de qualquer uma das empresas.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9FB3A6))), const SizedBox(height: 16), OutlinedButton(onPressed: abrirEdicao, child: const Text('Abrir cadastro de cliente'))]))),
        ],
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
        children: [
          _MenuSection(title: 'Cadastros', icon: Icons.people_outline, items: ['Clientes', 'Fornecedores']),
          _MenuSection(title: 'Comercial', icon: Icons.assignment_outlined, items: ['Orçamentos', 'Adicionais', 'Contratos', 'Implantações']),
          _MenuSection(title: 'Financeiro', icon: Icons.account_balance_wallet_outlined, items: ['Contas a receber', 'Contas a pagar', 'Vencimentos do dia', 'Cobranças', 'Notas fiscais', 'Livro caixa']),
          _MenuSection(title: 'Configurações', icon: Icons.settings_outlined, items: ['Usuários', 'Perfis de usuários', 'Segurança']),
        ],
      ),
    );
  }
}

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final email = TextEditingController();
  bool enviando = false;

  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  Future<void> redefinirSenha() async {
    final endereco = email.text.trim();
    if (endereco.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe o e-mail do usuário.')));
      return;
    }
    setState(() => enviando = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: endereco);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link de redefinição enviado para o usuário.')));
    } on FirebaseAuthException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Não foi possível enviar o link. Verifique o e-mail.')));
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Usuários')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Gerenciar acessos', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            const Text('Como administrador, você pode enviar uma redefinição de senha para qualquer usuário cadastrado.', style: TextStyle(color: Color(0xFF9FB3A6))),
            const SizedBox(height: 18),
            TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'E-mail do usuário', prefixIcon: Icon(Icons.email_outlined))),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: enviando ? null : redefinirSenha, icon: const Icon(Icons.lock_reset), label: Text(enviando ? 'Enviando...' : 'Enviar redefinição de senha')),
          ]))),
          const SizedBox(height: 16),
          const Card(child: Padding(padding: EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Usuários cadastrados'), SizedBox(height: 8), Text('A lista de usuários e os perfis de acesso serão conectados ao Firestore na próxima etapa.', style: TextStyle(color: Color(0xFF9FB3A6)))]))),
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
              onTap: () {
                if (item == 'Clientes') Navigator.push(context, MaterialPageRoute(builder: (_) => const ClientsPage()));
                if (item == 'Usuários') Navigator.push(context, MaterialPageRoute(builder: (_) => const UsersPage()));
              },
            ),
        ],
      ),
    );
  }
}
