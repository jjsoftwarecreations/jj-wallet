import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/texto.dart';

const _maximoSugerencias = 6;

/// Campo de texto con sugerencias debajo, pensado para usarse solo con el teclado:
/// - al escribir, filtra por prefijo sin tildes («gas» → Gasolina);
/// - ↑/↓ recorren las sugerencias; Enter o Tab eligen la resaltada; Esc cierra la lista;
/// - sin lista abierta, Enter llama a [alEnviar] (normalmente, guardar).
///
/// El formulario es dueño del [controlador] y del [nodoFoco]: así puede llenarlo o vaciarlo
/// (por ejemplo, al aplicar un atajo) y mover el foco.
class CampoSugerencias<T> extends StatefulWidget {
  const CampoSugerencias({
    required this.etiqueta,
    required this.opciones,
    required this.texto,
    required this.valor,
    required this.controlador,
    required this.nodoFoco,
    required this.alCambiar,
    required this.alEnviar,
    this.detalle,
    this.coincide,
    this.icono,
    this.ayuda,
    this.avanzarAlElegir = true,
    this.autofocus = false,
    super.key,
  });

  final String etiqueta;
  final List<T> opciones;
  final String Function(T) texto;
  final String? Function(T)? detalle;

  /// Criterio de búsqueda; por defecto, prefijo del nombre o de una de sus palabras.
  final bool Function(T opcion, String consulta)? coincide;
  final IconData? icono;
  final String? ayuda;
  final T? valor;
  final TextEditingController controlador;
  final FocusNode nodoFoco;
  final ValueChanged<T?> alCambiar;
  final VoidCallback alEnviar;

  /// Si es `false`, al elegir con Enter el foco no pasa al campo siguiente (lo decide quien usa
  /// el campo).
  final bool avanzarAlElegir;
  final bool autofocus;

  @override
  State<CampoSugerencias<T>> createState() => _CampoSugerenciasState<T>();
}

class _CampoSugerenciasState<T> extends State<CampoSugerencias<T>> {
  int _resaltada = 0;
  bool _oculta = false;

  @override
  void initState() {
    super.initState();
    widget.nodoFoco.addListener(_alCambiarFoco);
  }

  @override
  void didUpdateWidget(CampoSugerencias<T> anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.nodoFoco != widget.nodoFoco) {
      anterior.nodoFoco.removeListener(_alCambiarFoco);
      widget.nodoFoco.addListener(_alCambiarFoco);
    }
  }

  @override
  void dispose() {
    widget.nodoFoco.removeListener(_alCambiarFoco);
    super.dispose();
  }

  void _alCambiarFoco() {
    if (widget.nodoFoco.hasFocus) {
      // Al entrar, todo el texto queda seleccionado: escribir lo reemplaza.
      widget.controlador.selection = TextSelection(
        baseOffset: 0,
        extentOffset: widget.controlador.text.length,
      );
    }
    setState(() => _oculta = false);
  }

  List<T> get _sugerencias {
    final consulta = widget.controlador.text;
    if (consulta.trim().isEmpty) {
      return const [];
    }
    final coincide = widget.coincide;
    final filtradas = coincide == null
        ? ordenarPorCoincidencia(widget.opciones, widget.texto, consulta)
        : widget.opciones.where((o) => coincide(o, consulta)).toList();
    return filtradas.take(_maximoSugerencias).toList();
  }

  bool get _listaVisible =>
      widget.nodoFoco.hasFocus && widget.valor == null && !_oculta && _sugerencias.isNotEmpty;

  void _elegir(T opcion) {
    widget.controlador.text = widget.texto(opcion);
    widget.controlador.selection = TextSelection.collapsed(offset: widget.controlador.text.length);
    widget.alCambiar(opcion);
    setState(() => _resaltada = 0);
  }

  KeyEventResult _alTeclear(FocusNode _, KeyEvent evento) {
    if (evento is! KeyDownEvent && evento is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (!_listaVisible) {
      return KeyEventResult.ignored;
    }
    final cantidad = _sugerencias.length;
    switch (evento.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        setState(() => _resaltada = (_resaltada + 1) % cantidad);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        setState(() => _resaltada = (_resaltada - 1 + cantidad) % cantidad);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        setState(() => _oculta = true);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.tab when !HardwareKeyboard.instance.isShiftPressed:
        // Elige y deja que el Tab siga su camino normal al campo siguiente.
        _elegir(_sugerencias[_resaltada.clamp(0, cantidad - 1)]);
        return KeyEventResult.ignored;
      default:
        return KeyEventResult.ignored;
    }
  }

  void _alEnviar() {
    if (_listaVisible) {
      _elegir(_sugerencias[_resaltada.clamp(0, _sugerencias.length - 1)]);
      if (widget.avanzarAlElegir) {
        widget.nodoFoco.nextFocus();
      }
    } else {
      widget.alEnviar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sugerencias = _listaVisible ? _sugerencias : <T>[];
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _alTeclear,
          child: TextField(
            controller: widget.controlador,
            focusNode: widget.nodoFoco,
            autofocus: widget.autofocus,
            autocorrect: false,
            onChanged: (_) {
              if (widget.valor != null) {
                widget.alCambiar(null);
              }
              setState(() {
                _resaltada = 0;
                _oculta = false;
              });
            },
            onSubmitted: (_) => _alEnviar(),
            // Sin esto, Flutter quita el foco al terminar la edición con Enter y deshace el
            // salto al campo siguiente: el foco lo maneja este campo.
            onEditingComplete: () {},
            decoration: InputDecoration(
              labelText: widget.etiqueta,
              helperText: widget.ayuda,
              prefixIcon: widget.icono == null ? null : Icon(widget.icono),
              suffixIcon: widget.valor == null ? null : const Icon(Icons.check, size: 18),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        if (sugerencias.isNotEmpty)
          // Las sugerencias se eligen con ↑/↓ y Enter: no son paradas de Tab.
          ExcludeFocus(
            child: Material(
              elevation: 2,
              borderRadius: BorderRadius.circular(4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, opcion) in sugerencias.indexed)
                    ListTile(
                      dense: true,
                      selected: i == _resaltada,
                      selectedTileColor: tema.colorScheme.primaryContainer,
                      title: Text(widget.texto(opcion)),
                      subtitle: widget.detalle?.call(opcion) == null
                          ? null
                          : Text(widget.detalle!(opcion)!),
                      onTap: () {
                        _elegir(opcion);
                        if (widget.avanzarAlElegir) {
                          widget.nodoFoco.nextFocus();
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
