import 'package:flutter/foundation.dart';

import '../models/platillo.dart';
import '../repositories/platillos_repository.dart';

enum FiltroCatalogo { todos, platos, bebidas }

class PlatillosController extends ChangeNotifier {
  PlatillosController(this._repository);

  final PlatillosRepository _repository;
  List<Platillo> _platillos = [];
  FiltroCatalogo _filtro = FiltroCatalogo.todos;
  bool _cargando = false;
  String? _mensajeError;

  List<Platillo> get platillos => List.unmodifiable(_platillos);
  FiltroCatalogo get filtro => _filtro;
  bool get cargando => _cargando;
  String? get mensajeError => _mensajeError;

  List<Platillo> get platillosFiltrados {
    return switch (_filtro) {
      FiltroCatalogo.todos => platillos,
      FiltroCatalogo.platos =>
        _platillos.where((platillo) => platillo.categoriaId != 4).toList(),
      FiltroCatalogo.bebidas =>
        _platillos.where((platillo) => platillo.categoriaId == 4).toList(),
    };
  }

  Future<void> cargarPlatillos() async {
    _cargando = true;
    _mensajeError = null;
    notifyListeners();

    try {
      _platillos = await _repository.obtenerPlatillos();
    } on PlatillosRepositoryException catch (error) {
      _mensajeError = error.message;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void cambiarFiltro(FiltroCatalogo filtro) {
    if (_filtro == filtro) return;
    _filtro = filtro;
    notifyListeners();
  }

  Uri? resolverImagen(String? imagenUrl) {
    return _repository.resolverImagen(imagenUrl);
  }

  @override
  void dispose() {
    _repository.close();
    super.dispose();
  }
}
