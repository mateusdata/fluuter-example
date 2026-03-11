import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';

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
        print("response: $data");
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
