import 'package:flutter/material.dart';
import '../models/animal.dart';
import '../services/api.dart';
import '../state/app_state.dart';

class DetalhesScreen extends StatefulWidget {
  final Animal animal;
  const DetalhesScreen({super.key, required this.animal});

  @override
  State<DetalhesScreen> createState() => _DetalhesScreenState();
}

class _DetalhesScreenState extends State<DetalhesScreen> {
  late Future<AnimalDetalhado> _detalhes =
      Api.detalharAnimal(widget.animal.id);
  bool _salvando = false;

  Future<void> _favoritar() async {
    final mensagens = ScaffoldMessenger.of(context);
    setState(() => _salvando = true);
    try {
      await AppState.instance.toggleFavorito(widget.animal.id);
    } catch (e) {
      mensagens.showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar o favorito.')),
      );
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Widget _informacoes() => FutureBuilder<AnimalDetalhado>(
        future: _detalhes,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Column(
              children: [
                const Text('Erro ao carregar os detalhes.'),
                TextButton(
                  onPressed: () => setState(() {
                    _detalhes = Api.detalharAnimal(widget.animal.id);
                  }),
                  child: const Text('Tentar novamente'),
                ),
              ],
            );
          }
          final d = snap.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Porte: ${d.porte}'),
              Text('Temperamento: ${d.temperamento}'),
              const SizedBox(height: 16),
              Text('História', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(d.historia),
            ],
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final animal = widget.animal;
    final estado = AppState.instance;
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final fav = estado.favoritos.contains(animal.id);
        return Scaffold(
          appBar: AppBar(title: Text(animal.nome)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Image.network(
                urlFoto(animal.foto),
                height: 250,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.pets, size: 120),
              ),
              const SizedBox(height: 16),
              Text('${animal.especie} • ${animal.idade}',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              _informacoes(),
              const SizedBox(height: 24),
              if (estado.logado)
                FilledButton.icon(
                  onPressed: _salvando ? null : _favoritar,
                  icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
                  label: Text(fav ? 'Remover dos favoritos' : 'Favoritar'),
                )
              else
                const Text(
                  'Faça login para favoritar este animal.',
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        );
      },
    );
  }
}
