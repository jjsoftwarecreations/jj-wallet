import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dinero.dart';
import 'hacker.dart';
import 'seguridad_ui.dart';

/// Pregunta antes de una acción; devuelve `true` si la persona confirma.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  required String accion,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, true),
            child: Text(accion),
          ),
        ],
      ),
    ) ??
    false;

/// Mensaje breve en la parte inferior, con una acción opcional (por ejemplo, «Deshacer»).
void avisar(BuildContext context, String mensaje, {String? accion, VoidCallback? alAccion}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(mensaje),
        // Con acción, Flutter la dejaría fija hasta tocarla: se da más tiempo y se cierra sola.
        persist: false,
        duration: Duration(seconds: accion == null ? 4 : 8),
        action: accion == null ? null : SnackBarAction(label: accion, onPressed: alAccion!),
      ),
    );
}

/// Muestra datos que llegan de la base: indicador mientras cargan y mensaje claro si fallan.
class VistaAsync<T> extends StatelessWidget {
  const VistaAsync(this.valor, {required this.datos, super.key});

  final AsyncValue<T> valor;
  final Widget Function(T datos) datos;

  @override
  Widget build(BuildContext context) => switch (valor) {
    AsyncData(:final value) => datos(value),
    AsyncError(:final error) => Center(child: Text(mensajeDeError(error))),
    _ => const Center(child: CircularProgressIndicator()),
  };
}

/// Encabezado de una pantalla de administración: título, ayuda y botón principal.
class EncabezadoPantalla extends StatelessWidget {
  const EncabezadoPantalla({
    required this.titulo,
    this.ayuda,
    this.textoBoton,
    this.alBoton,
    super.key,
  });

  final String titulo;
  final String? ayuda;
  final String? textoBoton;
  final VoidCallback? alBoton;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // El título va en el prompt de Kali, como un comando recién escrito (Hito 20).
                PromptKali(
                  ruta: rutaDePrompt(titulo),
                  hijo: Text(titulo, style: tema.textTheme.headlineSmall),
                ),
                if (ayuda != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    ayuda!,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (textoBoton != null)
            FilledButton.icon(
              onPressed: alBoton,
              icon: const Icon(Icons.add),
              label: Text(textoBoton!),
            ),
        ],
      ),
    );
  }
}

/// Campo para escribir un monto. Acepta los formatos de la sección 5.1 (`12,50`, `$1,234.56`…).
class CampoDinero extends StatelessWidget {
  const CampoDinero({
    required this.controlador,
    required this.etiqueta,
    this.obligatorio = true,
    this.permitirCero = true,
    this.ayuda,
    this.autofocus = false,
    this.alEnviar,
    super.key,
  });

  final TextEditingController controlador;
  final String etiqueta;
  final bool obligatorio;
  final bool permitirCero;
  final String? ayuda;
  final bool autofocus;
  final VoidCallback? alEnviar;

  /// Lee el monto del controlador; `null` si está vacío o no es válido.
  static Dinero? leer(TextEditingController controlador) =>
      controlador.text.trim().isEmpty ? null : Dinero.parsear(controlador.text).valorONulo;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controlador,
    autofocus: autofocus,
    textAlign: TextAlign.right,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    onFieldSubmitted: alEnviar == null ? null : (_) => alEnviar!(),
    decoration: InputDecoration(
      labelText: etiqueta,
      helperText: ayuda,
      prefixText: r'$ ',
      border: const OutlineInputBorder(),
    ),
    validator: (texto) {
      if (texto == null || texto.trim().isEmpty) {
        return obligatorio ? 'Escribe un monto.' : null;
      }
      final resultado = Dinero.parsear(texto);
      final monto = resultado.valorONulo;
      if (monto == null) {
        return resultado.errorONulo!.mensaje;
      }
      if (monto.esNegativo) {
        return 'El monto no puede ser negativo.';
      }
      if (!permitirCero && monto.esCero) {
        return 'El monto debe ser mayor que cero.';
      }
      return null;
    },
  );
}

/// Íconos disponibles para las categorías, por el nombre que se guarda en la base.
const iconosCategoria = <String, IconData>{
  'local_gas_station': Icons.local_gas_station,
  'directions_bus': Icons.directions_bus,
  'restaurant': Icons.restaurant,
  'shopping_cart': Icons.shopping_cart,
  'home': Icons.home,
  'bolt': Icons.bolt,
  'wifi': Icons.wifi,
  'pets': Icons.pets,
  'directions_car': Icons.directions_car,
  'medical_services': Icons.medical_services,
  'spa': Icons.spa,
  'favorite': Icons.favorite,
  'movie': Icons.movie,
  'checkroom': Icons.checkroom,
  'school': Icons.school,
  'account_balance': Icons.account_balance,
  'credit_card': Icons.credit_card,
  'more_horiz': Icons.more_horiz,
  'payments': Icons.payments,
  'card_giftcard': Icons.card_giftcard,
  'add_circle_outline': Icons.add_circle_outline,
  'cleaning_services': Icons.cleaning_services,
  'inventory_2': Icons.inventory_2,
  'build': Icons.build,
  'chair': Icons.chair,
  'percent': Icons.percent,
  'gavel': Icons.gavel,
  'campaign': Icons.campaign,
  'hotel': Icons.hotel,
  'event_available': Icons.event_available,
  'local_cafe': Icons.local_cafe,
  'fitness_center': Icons.fitness_center,
  'flight': Icons.flight,
  'phone_iphone': Icons.phone_iphone,
  'local_pharmacy': Icons.local_pharmacy,
  'local_parking': Icons.local_parking,
  'water_drop': Icons.water_drop,
  'savings': Icons.savings,
  'volunteer_activism': Icons.volunteer_activism,
  'sports_esports': Icons.sports_esports,
};

IconData iconoDeCategoria(String? nombre) => iconosCategoria[nombre] ?? Icons.label_outline;

/// Nombre en español de cada ícono, para el lector de pantalla y la ayuda al pasar el ratón.
const nombresIconoCategoria = <String, String>{
  'local_gas_station': 'Gasolinera',
  'directions_bus': 'Bus',
  'restaurant': 'Restaurante',
  'shopping_cart': 'Carrito de compras',
  'home': 'Casa',
  'bolt': 'Electricidad',
  'wifi': 'Internet',
  'pets': 'Mascota',
  'directions_car': 'Carro',
  'medical_services': 'Salud',
  'spa': 'Cuidado personal',
  'favorite': 'Corazón',
  'movie': 'Película',
  'checkroom': 'Ropa',
  'school': 'Educación',
  'account_balance': 'Banco',
  'credit_card': 'Tarjeta',
  'more_horiz': 'Otros',
  'payments': 'Dinero',
  'card_giftcard': 'Regalo',
  'add_circle_outline': 'Más',
  'cleaning_services': 'Limpieza',
  'inventory_2': 'Insumos',
  'build': 'Herramientas',
  'chair': 'Mueble',
  'percent': 'Porcentaje',
  'gavel': 'Trámites',
  'campaign': 'Publicidad',
  'hotel': 'Hospedaje',
  'event_available': 'Reserva',
  'local_cafe': 'Café',
  'fitness_center': 'Gimnasio',
  'flight': 'Viaje',
  'phone_iphone': 'Teléfono',
  'local_pharmacy': 'Farmacia',
  'local_parking': 'Parqueadero',
  'water_drop': 'Agua',
  'savings': 'Ahorro',
  'volunteer_activism': 'Aporte',
  'sports_esports': 'Juegos',
};
