import 'package:flutter/material.dart';
import '../models/animal.dart';
import '../services/api.dart';
import '../state/app_state.dart';
import 'detalhes_screen.dart';
import 'login_screen.dart';

class ListaScreen extends StatefulWidget {
  const ListaScreen({super.key});

  @override
  State<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends State<ListaScreen> {
  static const _porPagina = 15;

  final estado = AppState.instance;
  final List<Animal> _animais = [];
  int _proximaPagina = 1;
  bool _temMais = true;
  bool _carregando = false;
  bool _erro = false;

  @override
  void initState() {
    super.initState();
    _carregarMais();
  }

  Future<void> _carregarMais() async {
    if (_carregando || !_temMais) return;
    setState(() {
      _carregando = true;
      _erro = false;
    });
    try {
      final pagina = await Api.listarAnimais(_proximaPagina, _porPagina);
      if (!mounted) return;
      setState(() {
        _animais.addAll(pagina.itens);
        _temMais = pagina.temMais;
        _proximaPagina++;
      });
    } catch (e) {
      debugPrint('Falha ao carregar animais: $e');
      if (mounted) setState(() => _erro = true);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _recarregar() async {
    if (_carregando) return;
    setState(() {
      _animais.clear();
      _proximaPagina = 1;
      _temMais = true;
    });
    await _carregarMais();
  }

  Widget _rodape() {
    if (_erro) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Erro ao carregar os animais.'),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _carregarMais,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }
    if (_temMais) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_erro) _carregarMais();
      });
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: Text('Você viu todos os animais.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('Abrigo Patinhas'),
          actions: [
            if (estado.logado) ...[
              Center(child: Text('Olá, ${estado.usuario}')),
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Sair',
                onPressed: estado.logout,
              ),
            ] else
              IconButton(
                icon: const Icon(Icons.login),
                tooltip: 'Entrar',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
              ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _recarregar,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: _animais.length + 1,
            itemBuilder: (context, i) {
              if (i == _animais.length) return _rodape();
              final a = _animais[i];
              return Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      urlFoto(a.foto),
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.pets, size: 40),
                    ),
                  ),
                  title: Text(a.nome),
                  subtitle: Text('${a.especie} • ${a.idade}'),
                  trailing: estado.favoritos.contains(a.id)
                      ? const Icon(Icons.favorite, color: Colors.red)
                      : null,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetalhesScreen(animal: a),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
