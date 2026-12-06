import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/platillos_controller.dart';
import '../core/theme/mangata_theme.dart';
import '../models/platillo.dart';

class CatalogoView extends StatefulWidget {
  const CatalogoView({super.key, required this.controller});

  final PlatillosController controller;

  @override
  State<CatalogoView> createState() => _CatalogoViewState();
}

class _CatalogoViewState extends State<CatalogoView> {
  PlatillosController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    unawaited(controller.cargarPlatillos());
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF181111), Color(0xFF2B1514), Color(0xFF1D1311)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              _buildFilters(),
              Expanded(
                child: ListenableBuilder(
                  listenable: controller,
                  builder: (context, child) {
                    if (controller.cargando) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: MangataTheme.gold,
                        ),
                      );
                    }

                    final error = controller.mensajeError;
                    if (error != null) return _buildError(error);

                    final platillos = controller.platillosFiltrados;
                    if (platillos.isEmpty) return _buildEmptyState();

                    return RefreshIndicator(
                      onRefresh: controller.cargarPlatillos,
                      color: MangataTheme.orange,
                      child: ListView.builder(
                        key: const ValueKey('catalog-list'),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: platillos.length,
                        itemBuilder: (context, index) => _PlatilloCard(
                          platillo: platillos[index],
                          imageUri: controller.resolverImagen(
                            platillos[index].imagenUrl,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
      child: Row(
        children: [
          const Icon(Icons.restaurant, color: MangataTheme.gold, size: 28),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Restaurante MANGATA',
                  style: TextStyle(
                    color: Color(0xFFFFB791),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'CATÁLOGO',
                  style: TextStyle(
                    color: MangataTheme.gold,
                    fontSize: 12,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (context, child) => IconButton(
              key: const ValueKey('refresh-catalog'),
              tooltip: 'Actualizar catálogo',
              onPressed: controller.cargando
                  ? null
                  : () => unawaited(controller.cargarPlatillos()),
              icon: const Icon(Icons.refresh, color: MangataTheme.cream),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, child) => Wrap(
          spacing: 8,
          children: [
            _filterChip('Todo', FiltroCatalogo.todos, 'todo'),
            _filterChip('Platos', FiltroCatalogo.platos, 'platos'),
            _filterChip('Bebidas', FiltroCatalogo.bebidas, 'bebidas'),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, FiltroCatalogo filtro, String key) {
    final selected = controller.filtro == filtro;
    return ChoiceChip(
      key: ValueKey('filter-$key'),
      label: Text(label),
      selected: selected,
      onSelected: (_) => controller.cambiarFiltro(filtro),
      selectedColor: MangataTheme.gold,
      backgroundColor: MangataTheme.wine,
      labelStyle: TextStyle(
        color: selected ? MangataTheme.wine : MangataTheme.cream,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 44, color: MangataTheme.gold),
            const SizedBox(height: 12),
            const Text(
              'No se pudo cargar el catálogo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(error, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => unawaited(controller.cargarPlatillos()),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: controller.cargarPlatillos,
      color: MangataTheme.orange,
      child: ListView(
        children: const [
          SizedBox(height: 140),
          Icon(Icons.restaurant_menu, size: 48, color: MangataTheme.gold),
          SizedBox(height: 12),
          Center(child: Text('No hay platillos en esta categoría.')),
        ],
      ),
    );
  }
}

class _PlatilloCard extends StatelessWidget {
  const _PlatilloCard({required this.platillo, required this.imageUri});

  final Platillo platillo;
  final Uri? imageUri;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 96,
                height: 96,
                child: imageUri == null
                    ? _imageFallback()
                    : Image.network(
                        imageUri.toString(),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _imageFallback(),
                      ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    platillo.nombre,
                    style: const TextStyle(
                      color: MangataTheme.cream,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (platillo.descripcion.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      platillo.descripcion,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFFB8AAA3)),
                    ),
                  ],
                  if (platillo.categoriaNombre.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      platillo.categoriaNombre,
                      style: const TextStyle(
                        color: Color(0xFFFFB791),
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    _formatPrice(platillo.precio),
                    style: const TextStyle(
                      color: MangataTheme.gold,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return const ColoredBox(
      color: Color(0xFF321D1A),
      child: Center(
        child: Icon(Icons.restaurant_menu, color: MangataTheme.gold, size: 34),
      ),
    );
  }

  String _formatPrice(double price) {
    final digits = price.round().toString();
    final grouped = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return '\$$grouped';
  }
}
