import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';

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
