class Platillo {
  const Platillo({
    required this.id,
    required this.nombre,
    required this.precio,
    this.descripcion = '',
    this.categoriaId,
    this.categoriaNombre = '',
    this.imagenUrl,
  });

  final int id;
  final String nombre;
  final String descripcion;
  final double precio;
  final int? categoriaId;
  final String categoriaNombre;
  final String? imagenUrl;

  factory Platillo.fromJson(Map<String, dynamic> json) {
    final id = _parseInt(json['id']);
    final nombre = json['nombre'];
    final precio = _parseDouble(json['precio']);

    if (id == null || nombre is! String || precio == null) {
      throw const FormatException(
        'El platillo recibido tiene datos inválidos.',
      );
    }

    return Platillo(
      id: id,
      nombre: nombre,
      descripcion: json['descripcion'] as String? ?? '',
      precio: precio,
      categoriaId: _parseInt(json['categoria_id']),
      categoriaNombre: json['categoria_nombre'] as String? ?? '',
      imagenUrl: json['imagen_url'] as String?,
    );
  }

  static int? _parseInt(Object? value) {
    if (value is int) return value;
    return value == null ? null : int.tryParse(value.toString());
  }

  static double? _parseDouble(Object? value) {
    if (value is num) return value.toDouble();
    return value == null ? null : double.tryParse(value.toString());
  }
}
