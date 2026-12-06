import 'package:flutter/foundation.dart';

import '../models/auth_session.dart';
import '../repositories/auth_repository.dart';

class LoginController extends ChangeNotifier {
  LoginController(this._repository);

  final AuthRepository _repository;
  bool _cargando = false;
  String? _mensajeError;

  bool get cargando => _cargando;
  String? get mensajeError => _mensajeError;

  Future<AuthSession?> iniciarSesion({
    required String usuario,
    required String contrasena,
  }) async {
    _cargando = true;
    _mensajeError = null;
    notifyListeners();

    try {
      return await _repository.iniciarSesion(
        usuario: usuario.trim(),
        contrasena: contrasena,
      );
    } on AuthRepositoryException catch (error) {
      _mensajeError = error.message;
      return null;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _repository.close();
    super.dispose();
  }
}
