import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/animal.dart';

const _host = String.fromEnvironment('HOST', defaultValue: '10.0.2.2');

const _urlAnimais = 'http://$_host:8001';
const _urlAutenticacao = 'http://$_host:8002';
const _urlFavoritos = 'http://$_host:8003';
const _urlArquivos = 'http://$_host:8080';
const _tempoLimite = Duration(seconds: 10);

String urlFoto(String arquivo) => '$_urlArquivos/imagens/$arquivo';

class ApiException implements Exception {
  final int status;
  ApiException(this.status);

  @override
  String toString() => 'Erro na API (status $status)';
}

class PaginaAnimais {
  final List<Animal> itens;
  final bool temMais;
  PaginaAnimais(this.itens, this.temMais);
}

class Api {
  static dynamic _ler(http.Response r) {
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw ApiException(r.statusCode);
    }
    return r.bodyBytes.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes));
  }

  static Future<PaginaAnimais> listarAnimais(int pagina, int limite) async {
    final url = Uri.parse('$_urlAnimais/animais?pagina=$pagina&limite=$limite');
    final dados = _ler(await http.get(url).timeout(_tempoLimite));
    final itens =
        (dados['itens'] as List).map((e) => Animal.fromJson(e)).toList();
    return PaginaAnimais(itens, dados['tem_mais'] as bool);
  }

  static Future<AnimalDetalhado> detalharAnimal(int id) async {
    final url = Uri.parse('$_urlAnimais/animais/$id');
    final dados = _ler(await http.get(url).timeout(_tempoLimite));
    return AnimalDetalhado.fromJson(dados);
  }

  static Future<String> login(String usuario, String senha) async {
    final resposta = await http
        .post(
          Uri.parse('$_urlAutenticacao/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'usuario': usuario, 'senha': senha}),
        )
        .timeout(_tempoLimite);
    return _ler(resposta)['token'] as String;
  }

  static Map<String, String> _auth(String token) =>
      {'Authorization': 'Bearer $token'};

  static Future<Set<int>> listarFavoritos(String token) async {
    final url = Uri.parse('$_urlFavoritos/favoritos');
    final dados =
        _ler(await http.get(url, headers: _auth(token)).timeout(_tempoLimite));
    return (dados['favoritos'] as List).cast<int>().toSet();
  }

  static Future<void> salvarFavorito(String token, int id, bool marcar) async {
    final url = Uri.parse('$_urlFavoritos/favoritos/$id');
    final requisicao = marcar
        ? http.put(url, headers: _auth(token))
        : http.delete(url, headers: _auth(token));
    _ler(await requisicao.timeout(_tempoLimite));
  }
}
