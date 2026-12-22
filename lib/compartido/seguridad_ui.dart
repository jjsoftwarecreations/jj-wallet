import 'package:flutter/material.dart';

import '../core/resultado.dart';
import '../seguridad/fortaleza.dart';
import 'colores.dart';
import 'hacker.dart';

/// Mensaje humano para cualquier error: el de dominio tal cual; el resto, genérico, sin detalles
/// técnicos (sección 7, punto 12).
String mensajeDeError(Object error) => switch (error) {
  ErrorDominio(:final mensaje) => mensaje,
  _ => 'Ocurrió un problema inesperado y no se completó la acción. No se modificó nada.',
};

/// Pantalla de una sola tarjeta centrada, para los flujos de acceso.
class MarcoCentrado extends StatelessWidget {
  const MarcoCentrado({
    required this.titulo,
    required this.hijos,
    this.icono,
    this.subtitulo,
    super.key,
  });

  final String titulo;
  final String? subtitulo;
  final IconData? icono;
  final List<Widget> hijos;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: FondoHacker(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (icono != null) ...[
                        Icon(icono, size: 48, color: tema.colorScheme.primary),
                        const SizedBox(height: 16),
                      ],
                      Text(titulo, style: tema.textTheme.headlineSmall),
                      if (subtitulo != null) ...[
                        const SizedBox(height: 8),
                        Text(subtitulo!, style: tema.textTheme.bodyLarge),
                      ],
                      const SizedBox(height: 24),
                      ...hijos,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Campo de contraseña con botón para mostrarla u ocultarla.
class CampoContrasena extends StatefulWidget {
  const CampoContrasena({
    required this.controlador,
    required this.etiqueta,
    this.autofocus = false,
    this.errorTexto,
    this.alEnviar,
    this.habilitado = true,
    super.key,
  });

  final TextEditingController controlador;
  final String etiqueta;
  final bool autofocus;
  final String? errorTexto;
  final VoidCallback? alEnviar;
  final bool habilitado;

  @override
  State<CampoContrasena> createState() => _CampoContrasenaState();
}

class _CampoContrasenaState extends State<CampoContrasena> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) => TextField(
    controller: widget.controlador,
    autofocus: widget.autofocus,
    enabled: widget.habilitado,
    obscureText: !_visible,
    autocorrect: false,
    enableSuggestions: false,
    textInputAction: TextInputAction.next,
    onSubmitted: widget.alEnviar == null ? null : (_) => widget.alEnviar!(),
    decoration: InputDecoration(
      labelText: widget.etiqueta,
      errorText: widget.errorTexto,
      errorMaxLines: 3,
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        tooltip: _visible ? 'Ocultar' : 'Mostrar',
        icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
        onPressed: () => setState(() => _visible = !_visible),
      ),
    ),
  );
}

/// Barra y texto con la fortaleza de la contraseña nueva.
class IndicadorFortaleza extends StatelessWidget {
  const IndicadorFortaleza(this.fortaleza, {super.key});

  final Fortaleza fortaleza;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final color = switch (fortaleza.nivel) {
      NivelFortaleza.insuficiente => esquema.error,
      NivelFortaleza.debil => esquema.advertencia,
      NivelFortaleza.aceptable => esquema.advertencia,
      NivelFortaleza.buena || NivelFortaleza.muyBuena => esquema.exito,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: (fortaleza.nivel.index + 1) / NivelFortaleza.values.length,
          color: color,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 6),
        Text('Fortaleza: ${fortaleza.nivel.etiqueta}', style: TextStyle(color: color)),
        if (fortaleza.consejo != null) Text(fortaleza.consejo!),
      ],
    );
  }
}

/// Botón principal que muestra un indicador mientras la acción está en curso.
class BotonPrincipal extends StatelessWidget {
  const BotonPrincipal({
    required this.texto,
    required this.alPresionar,
    this.ocupado = false,
    this.textoOcupado,
    super.key,
  });

  final String texto;
  final VoidCallback? alPresionar;
  final bool ocupado;
  final String? textoOcupado;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: ocupado ? null : alPresionar,
    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
    child: ocupado
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Flexible(child: Text(textoOcupado ?? 'Un momento…', overflow: TextOverflow.ellipsis)),
            ],
          )
        : Text(texto),
  );
}

/// Texto de error bajo un formulario.
class TextoError extends StatelessWidget {
  const TextoError(this.mensaje, {super.key});

  final String? mensaje;

  @override
  Widget build(BuildContext context) => mensaje == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(mensaje!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        );
}
