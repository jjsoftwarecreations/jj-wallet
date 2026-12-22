import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/colores.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/dinero.dart';
import '../../core/resultado.dart';
import '../../datos/base/app_database.dart';
import '../../repositorios/repositorio_catalogos.dart';
import '../../repositorios/repositorio_checklist.dart';

/// Metas de ahorro (Hito 10): saldo de su cuenta frente al objetivo, con barra de progreso.
class PantallaMetas extends ConsumerWidget {
  const PantallaMetas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saldos = ref.watch(saldosProvider).value ?? const <String, Dinero>{};
    final cuentas = {
      for (final c in ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[]) c.id: c.nombre,
    };
    final repo = ref.watch(repoMetasProvider);
    return ListView(
      children: [
        EncabezadoPantalla(
          titulo: 'Metas de ahorro',
          ayuda:
              'Cada meta mira el saldo de su cuenta. Para aportar cada mes, crea en «Pagos del mes» '
              'un pago de ahorro ligado a la meta.',
          textoBoton: 'Nueva meta',
          alBoton: () => abrirFormularioMeta(context),
        ),
        VistaAsync(
          ref.watch(metasProvider),
          datos: (metas) {
            final activas = metas.where((m) => m.activa).toList();
            final archivadas = metas.where((m) => !m.activa).toList();
            if (activas.isEmpty && archivadas.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Todavía no hay metas de ahorro.'),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final m in activas)
                  _TarjetaMeta(meta: m, saldo: saldos[m.cuentaId], cuenta: cuentas[m.cuentaId]),
                if (archivadas.isNotEmpty)
                  ExpansionTile(
                    title: Text('Archivadas (${archivadas.length})'),
                    children: [
                      for (final m in archivadas)
                        ListTile(
                          title: Text(m.nombre),
                          trailing: TextButton(
                            onPressed: () => repo.fijarActiva(m.id, activa: true),
                            child: const Text('Reactivar'),
                          ),
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _TarjetaMeta extends ConsumerWidget {
  const _TarjetaMeta({required this.meta, required this.saldo, required this.cuenta});

  final MetaAhorro meta;
  final Dinero? saldo;
  final String? cuenta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final actual = saldo ?? Dinero.cero;
    final avance = avanceMeta(actual, meta.objetivo);
    final objetivo = meta.objetivo;
    return Card(
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: InkWell(
        onTap: () => abrirFormularioMeta(context, meta: meta),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.flag_outlined),
                  const SizedBox(width: 8),
                  Expanded(child: Text(meta.nombre, style: tema.textTheme.titleMedium)),
                  PopupMenuButton<String>(
                    tooltip: 'Opciones de «${meta.nombre}»',
                    onSelected: (o) async {
                      if (o == 'editar') {
                        await abrirFormularioMeta(context, meta: meta);
                        return;
                      }
                      final repo = ref.read(repoMetasProvider);
                      final quitado = await repo.quitar(meta.id);
                      if (!context.mounted) {
                        return;
                      }
                      if (quitado == Quitado.archivado) {
                        avisar(context, '«${meta.nombre}» tiene pagos ligados: se archivó.');
                      } else {
                        avisar(
                          context,
                          'Se eliminó «${meta.nombre}».',
                          accion: 'Deshacer',
                          alAccion: () => repo.restaurar(meta.id),
                        );
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'editar', child: Text('Editar')),
                      PopupMenuItem(value: 'quitar', child: Text('Eliminar')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                objetivo == null
                    ? 'En ${cuenta ?? 'su cuenta'}: ${actual.formatear()}'
                    : '${actual.formatear()} de ${objetivo.formatear()} en ${cuenta ?? 'su cuenta'}',
                key: ValueKey('texto_meta_${meta.id}'),
              ),
              if (avance != null) ...[
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  key: ValueKey('barra_meta_${meta.id}'),
                  value: (avance / 10000).clamp(0, 1),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  color: avance >= 10000 ? tema.colorScheme.exito : null,
                ),
                const SizedBox(height: 4),
                Text(
                  avance >= 10000
                      ? '¡Meta cumplida!'
                      : '${avance ~/ 100} % · faltan ${(objetivo! - actual).formatear()}',
                ),
              ],
              if (meta.aporteMensual.esPositivo) ...[
                const SizedBox(height: 4),
                Text(
                  'Aporte mensual: ${meta.aporteMensual.formatear()}',
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Crea (sin [meta]) o edita una meta de ahorro.
Future<void> abrirFormularioMeta(BuildContext context, {MetaAhorro? meta}) =>
    showDialog<void>(context: context, builder: (_) => _FormularioMeta(meta));

class _FormularioMeta extends ConsumerStatefulWidget {
  const _FormularioMeta(this.meta);

  final MetaAhorro? meta;

  @override
  ConsumerState<_FormularioMeta> createState() => _FormularioMetaState();
}

class _FormularioMetaState extends ConsumerState<_FormularioMeta> {
  final _clave = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.meta?.nombre);
  late final _objetivo = TextEditingController(
    text: widget.meta?.objetivo?.formatear(conSimbolo: false),
  );
  late final _aporte = TextEditingController(
    text: widget.meta == null || widget.meta!.aporteMensual.esCero
        ? null
        : widget.meta!.aporteMensual.formatear(conSimbolo: false),
  );
  late String? _cuentaId = widget.meta?.cuentaId;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _objetivo.dispose();
    _aporte.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_clave.currentState!.validate()) {
      return;
    }
    final datos = MetasAhorroCompanion(
      nombre: Value(_nombre.text),
      cuentaId: Value(_cuentaId!),
      objetivo: Value(CampoDinero.leer(_objetivo)),
      aporteMensual: Value(CampoDinero.leer(_aporte) ?? Dinero.cero),
    );
    final repo = ref.read(repoMetasProvider);
    final r = widget.meta == null
        ? await repo.crear(datos)
        : await repo.editar(widget.meta!.id, datos);
    if (!mounted) {
      return;
    }
    switch (r) {
      case Exito():
        Navigator.pop(context);
      case Fallo(:final error):
        setState(() => _error = mensajeDeError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cuentas = (ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[])
        .where((c) => c.activa && c.controlaSaldo)
        .toList();
    return AlertDialog(
      title: Text(widget.meta == null ? 'Nueva meta de ahorro' : 'Editar meta'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _clave,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nombre,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Por ejemplo: Llantas de la minivan',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Escribe un nombre.' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: cuentas.any((c) => c.id == _cuentaId) ? _cuentaId : null,
                decoration: const InputDecoration(
                  labelText: 'Cuenta donde se ahorra',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final c in cuentas) DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                ],
                validator: (v) => v == null ? 'Elige una cuenta.' : null,
                onChanged: (v) => setState(() => _cuentaId = v),
              ),
              const SizedBox(height: 16),
              CampoDinero(
                controlador: _objetivo,
                etiqueta: 'Objetivo (opcional)',
                obligatorio: false,
                permitirCero: false,
              ),
              const SizedBox(height: 16),
              CampoDinero(
                controlador: _aporte,
                etiqueta: 'Aporte mensual (opcional)',
                obligatorio: false,
                alEnviar: _guardar,
              ),
              const SizedBox(height: 8),
              TextoError(_error),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
