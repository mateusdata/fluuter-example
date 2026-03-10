import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

class AppColors {
  static const Color primary = Colors.deepPurple;
  static const Color secondary = Colors.orangeAccent;
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color(0xFF1E1E1E);
}

class UserModel {
  final String id;
  final String name;
  final String email;

  UserModel({required this.id, required this.name, required this.email});
}

class AppGlobalContext extends InheritedWidget {
  final String nameGlobal;
  final String emailGlobal;

  const AppGlobalContext({
    super.key,
    required this.nameGlobal,
    required this.emailGlobal,
    required super.child,
  });

  static AppGlobalContext? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppGlobalContext>();
  }

  @override
  bool updateShouldNotify(AppGlobalContext oldWidget) {
    return oldWidget.emailGlobal != emailGlobal || oldWidget.nameGlobal != nameGlobal;
  }
}

class AuthNotifier extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isInitialized = false;
  String _name = '';
  String _email = '';

  bool get isAuthenticated => _isAuthenticated;
  bool get isInitialized => _isInitialized;
  String get name => _name;
  String get email => _email;

  AuthNotifier() {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _isAuthenticated = prefs.getBool('isLoggedIn') ?? false;
    _name = prefs.getString('userName') ?? 'Usuario Convidado';
    _email = prefs.getString('userEmail') ?? '';
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userEmail', email);
    
    _isAuthenticated = true;
    _email = email;
    _name = prefs.getString('userName') ?? 'Usuario Local';
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userEmail', email);
    await prefs.setString('userName', name);
    
    _isAuthenticated = true;
    _email = email;
    _name = name;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    _isAuthenticated = false;
    notifyListeners();
  }
}

final authNotifier = AuthNotifier();

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  refreshListenable: authNotifier,
  redirect: (context, state) {
    if (!authNotifier.isInitialized) return null;

    final isLoggedIn = authNotifier.isAuthenticated;
    final isGoingToLogin = state.uri.toString() == '/login';
    final isGoingToRegister = state.uri.toString() == '/cadastro';
    final isGoingToAuth = isGoingToLogin || isGoingToRegister;

    if (!isLoggedIn && !isGoingToAuth) {
      return '/login';
    }
    if (isLoggedIn && isGoingToAuth) {
      return '/';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/cadastro',
      builder: (context, state) => const CadastroPage(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainTabsPage(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/', builder: (context, state) => const HomeTab())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/produtos', builder: (context, state) => const ProductsTab())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/perfil', builder: (context, state) => const ProfileTab())],
        ),
      ],
    ),
    GoRoute(
      path: '/detalhes/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        final loggedName = authNotifier.name;
        final loggedEmail = authNotifier.email;
        
        return DetalhesUsuarioPage(
          user: UserModel(id: id, name: loggedName, email: loggedEmail),
        );
      },
    ),
  ],
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyAppWrapper());
}

class MyAppWrapper extends StatelessWidget {
  const MyAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: authNotifier,
      builder: (context, child) {
        return AppGlobalContext(
          nameGlobal: authNotifier.name,
          emailGlobal: authNotifier.email,
          child: const MyApp(),
        );
      },
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'App Refatorado',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.backgroundLight,
        cardColor: AppColors.surfaceLight,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          secondary: AppColors.secondary,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        scaffoldBackgroundColor: AppColors.backgroundDark,
        cardColor: AppColors.surfaceDark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          secondary: AppColors.secondary,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.backgroundDark,
          foregroundColor: Colors.white,
        ),
      ),
      routerConfig: router,
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _fazerLogin() {
    if (_emailController.text.isNotEmpty && _passwordController.text.isNotEmpty) {
      authNotifier.login(_emailController.text, _passwordController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Entrar',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'E-mail',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Senha',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _fazerLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Fazer Login',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.push('/cadastro'),
                child: const Text(
                  'Nao tem uma conta? Criar conta',
                  style: TextStyle(color: AppColors.primary, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _fazerCadastro() {
    if (_nameController.text.isNotEmpty && _emailController.text.isNotEmpty && _passwordController.text.isNotEmpty) {
      authNotifier.register(_nameController.text, _emailController.text, _passwordController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Criar Conta',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              TextField(
                controller: _nameController,
                keyboardType: TextInputType.name,
                decoration: InputDecoration(
                  labelText: 'Nome completo',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'E-mail',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Senha',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _fazerCadastro,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Cadastrar',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text(
                  'Ja tem uma conta? Entrar',
                  style: TextStyle(color: AppColors.primary, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainTabsPage extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainTabsPage({super.key, required this.navigationShell});

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS) {
      return Scaffold(
        extendBody: true,
        body: navigationShell,
        bottomNavigationBar: CNTabBar(
          currentIndex: navigationShell.currentIndex,
          onTap: _onTap,
          items: const [
            CNTabBarItem(
              label: 'Inicio',
              icon: CNSymbol('house'),
              activeIcon: CNSymbol('house.fill'),
            ),
            CNTabBarItem(
              label: 'Produtos',
              icon: CNSymbol('bag'),
              activeIcon: CNSymbol('bag.fill'),
            ),
            CNTabBarItem(
              label: 'Perfil',
              icon: CNSymbol('person.crop.circle'),
              activeIcon: CNSymbol('person.crop.circle.fill'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_titleForIndex(navigationShell.currentIndex)),
      ),
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Produtos'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }

  String _titleForIndex(int index) {
    const titles = ['Inicio', 'Produtos', 'Meu Perfil'];
    return titles[index];
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final nomeContexto = AppGlobalContext.of(context)?.nameGlobal ?? '';

    return SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Ola, $nomeContexto',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => context.push('/detalhes/98765'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: const Text(
                'Ir para Detalhes do Usuario',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetalhesUsuarioPage extends StatelessWidget {
  final UserModel user;

  const DetalhesUsuarioPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final emailDoContexto = AppGlobalContext.of(context)?.emailGlobal ?? "Sem email no contexto";

    final bodyContent = SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ID: ${user.id}', style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 12),
                  Text('Nome passado: ${user.name}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text('Email passado: ${user.email}', style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text('Lido direto do Contexto Global:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(emailDoContexto),
          ],
        ),
      ),
    );

    if (Platform.isIOS) {
      return CupertinoPageScaffold(
        navigationBar: const CupertinoNavigationBar(
          middle: Text('Detalhes'),
        ),
        child: bodyContent,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes'),
      ),
      body: bodyContent,
    );
  }
}

class ProductsTab extends StatefulWidget {
  const ProductsTab({super.key});

  @override
  State<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<ProductsTab> {
  String _mensagemStorage = "Carregando";
  bool _isLoading = false;
  String _apiResult = "Nenhuma requisicao feita";

  @override
  void initState() {
    super.initState();
    _carregarDadosStorage();
  }

  Future<void> _carregarDadosStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final valor = prefs.getString('meu_dado') ?? "Nenhum dado salvo";
    if (mounted) {
      setState(() {
        _mensagemStorage = valor;
      });
    }
  }

  Future<void> _salvarDadosStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('meu_dado', 'Dado salvo no Storage do Flutter');
    _carregarDadosStorage();
  }

  Future<void> _fazerRequisicaoGet() async {
    setState(() { _isLoading = true; });
    try {
      final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/users/1'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() { _apiResult = "GET Sucesso: ${data['name']}"; });
      }
    } catch (e) {
      setState(() { _apiResult = "Erro GET"; });
    }
    setState(() { _isLoading = false; });
  }

  Future<void> _fazerRequisicaoPost() async {
    setState(() { _isLoading = true; });
    try {
      final response = await http.post(
        Uri.parse('https://jsonplaceholder.typicode.com/posts'),
        body: jsonEncode({'title': 'Teste', 'body': 'Conteudo', 'userId': 1}),
        headers: {'Content-type': 'application/json; charset=UTF-8'},
      );
      if (response.statusCode == 201) {
        setState(() { _apiResult = "POST Sucesso: Status 201"; });
      }
    } catch (e) {
      setState(() { _apiResult = "Erro POST"; });
    }
    setState(() { _isLoading = false; });
  }

  Future<void> _fazerRequisicaoDelete() async {
    setState(() { _isLoading = true; });
    try {
      final response = await http.delete(Uri.parse('https://jsonplaceholder.typicode.com/posts/1'));
      if (response.statusCode == 200) {
        setState(() { _apiResult = "DELETE Sucesso: Status 200"; });
      }
    } catch (e) {
      setState(() { _apiResult = "Erro DELETE"; });
    }
    setState(() { _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('SharedPreferences (AsyncStorage)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(_mensagemStorage),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _salvarDadosStorage,
                    child: const Text('Salvar Novo Dado'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Requisicoes HTTP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  if (_isLoading) const Center(child: CircularProgressIndicator()) else Text(_apiResult, style: const TextStyle(color: AppColors.primary)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(onPressed: _fazerRequisicaoGet, child: const Text('GET')),
                      ElevatedButton(onPressed: _fazerRequisicaoPost, child: const Text('POST')),
                      ElevatedButton(onPressed: _fazerRequisicaoDelete, child: const Text('DEL')),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final name = AppGlobalContext.of(context)?.nameGlobal ?? '';
    final email = AppGlobalContext.of(context)?.emailGlobal ?? '';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: const Icon(Icons.person, size: 40, color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    name,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () => authNotifier.logout(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade100,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'Sair da Conta',
                style: TextStyle(fontSize: 16, color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}