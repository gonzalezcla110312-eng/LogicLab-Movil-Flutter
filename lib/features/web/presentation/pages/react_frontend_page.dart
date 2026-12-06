import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../models/auth_session.dart';

enum ReactInitialAction { clientMenu, passwordRecovery, registerPqrs }

class ReactFrontendPage extends StatefulWidget {
  const ReactFrontendPage({super.key, this.initialAction, this.session});

  final ReactInitialAction? initialAction;
  final AuthSession? session;

  @override
  State<ReactFrontendPage> createState() => _ReactFrontendPageState();
}

class _ReactFrontendPageState extends State<ReactFrontendPage> {
  static const _frontendUrl = String.fromEnvironment(
    'FRONTEND_URL',
    defaultValue: 'http://127.0.0.1:5173',
  );

  late final WebViewController _controller;
  late final Uri? _frontendUri;
  bool _isLoading = true;
  String? _errorMessage;
  bool _initialActionHandled = false;
  bool _awaitingActionAfterReload = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    final uri = Uri.tryParse(_frontendUrl);
    if (uri == null ||
        !uri.hasAuthority ||
        !const ['http', 'https'].contains(uri.scheme)) {
      _frontendUri = null;
      _isLoading = false;
      _errorMessage = 'La URL del frontend no es válida: $_frontendUrl';
    } else {
      _frontendUri = uri;
      _loadFrontend();
    }
  }

  Future<void> _loadFrontend() async {
    final uri = _frontendUri;
    if (uri == null) return;

    try {
      await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await _controller.setBackgroundColor(const Color(0xFF1A1312));
      await _controller.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _isLoading = true;
              _errorMessage = null;
            });
          },
          onPageFinished: (_) {
            _handlePageFinished();
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame != true || !mounted) return;
            setState(() {
              _isLoading = false;
              _errorMessage = error.description;
            });
          },
        ),
      );
      await _controller.loadRequest(uri);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'No se pudo abrir el frontend: $error';
      });
    }
  }

  Future<void> _handlePageFinished() async {
    if (_awaitingActionAfterReload) {
      _awaitingActionAfterReload = false;
      await _runInitialAction();
      return;
    }

    if (_initialActionHandled) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    _initialActionHandled = true;
    try {
      final session = widget.session;
      if (session != null) {
        final user = Map<String, dynamic>.from(session.user);
        final role = user['rol']?.toString().toLowerCase();
        user['rol'] = switch (role) {
          'mesero' => 'Mesero',
          'cocinero' => 'Cocinero',
          'administrador' => 'Administrador',
          _ => user['rol'],
        };
        final tokenJson = jsonEncode(session.token);
        final userJson = jsonEncode(jsonEncode(user));
        await _controller.runJavaScript('''
          localStorage.setItem('token', $tokenJson);
          localStorage.setItem('usuario', $userJson);
          localStorage.removeItem('paginaActual');
          localStorage.removeItem('mesa_activa');
          localStorage.removeItem('mesaSeleccionada');
          localStorage.removeItem('mesaSeleccionadaId');
          localStorage.removeItem('pedidoIdEditar');
          location.reload();
        ''');
        return;
      }

      if (widget.initialAction != null) {
        _awaitingActionAfterReload = true;
        await _controller.runJavaScript('''
          localStorage.removeItem('token');
          localStorage.removeItem('usuario');
          localStorage.removeItem('paginaActual');
          localStorage.removeItem('mesa_activa');
          location.reload();
        ''');
        return;
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'No se pudo abrir la opción seleccionada: $error';
        });
      }
      return;
    }

    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _runInitialAction() async {
    final selector = switch (widget.initialAction) {
      ReactInitialAction.clientMenu => '.login-button-client',
      ReactInitialAction.passwordRecovery => '.login-forgot-pass',
      ReactInitialAction.registerPqrs => '.login-button-pqrs',
      null => null,
    };

    try {
      if (selector != null) {
        await _controller.runJavaScript(
          "document.querySelector('$selector')?.click();",
        );
      }
      if (mounted) setState(() => _isLoading = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'No se pudo abrir la opción seleccionada: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _errorMessage;
    if (error != null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off, size: 44),
                  const SizedBox(height: 16),
                  const Text(
                    'No se pudo conectar con MANGATA',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(error, textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                        _errorMessage = null;
                      });
                      _loadFrontend();
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Align(
              alignment: Alignment.topCenter,
              child: LinearProgressIndicator(minHeight: 2),
            ),
        ],
      ),
    );
  }
}
