import 'package:flutter/foundation.dart';
import '../services/api.dart';

class AppState extends ChangeNotifier {
  static final AppState instance = AppState();

  String? usuario;
  String? _token;
  Set<int> favoritos = {};

  bool get logado => usuario != null;

  Future<void> login(String user, String senha) async {
    final token = await Api.login(user, senha);
    favoritos = await Api.listarFavoritos(token);
    _token = token;
    usuario = user;
    notifyListeners();
  }

  void logout() {
    usuario = null;
    _token = null;
    favoritos = {};
    notifyListeners();
  }

  Future<void> toggleFavorito(int id) async {
    final token = _token;
    if (token == null) return;
    final marcar = !favoritos.contains(id);
    try {
      await Api.salvarFavorito(token, id, marcar);
    } on ApiException catch (e) {
      if (e.status == 401) logout();
      rethrow;
    }
    if (token != _token) return;
    marcar ? favoritos.add(id) : favoritos.remove(id);
    notifyListeners();
  }
}
