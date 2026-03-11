import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../auth_state.dart';
import '../screens/login_page.dart';
import '../screens/cadastro_page.dart';
import '../screens/main_tabs_page.dart';
import '../screens/home_tab.dart';
import '../screens/products_tab.dart';
import '../screens/profile_tab.dart';
import '../screens/detalhes_page.dart';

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
