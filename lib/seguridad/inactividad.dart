/// Decide cuándo bloquear por falta de actividad. No tiene temporizador propio: quien lo usa
/// pregunta [vencido] de vez en cuando, y así se puede probar con un reloj simulado.
final class VigilanteInactividad {
  VigilanteInactividad({required this.limite, DateTime Function()? reloj})
    : _reloj = reloj ?? DateTime.now {
    _ultimaActividad = _reloj();
  }

  Duration limite;
  final DateTime Function() _reloj;
  late DateTime _ultimaActividad;

  void registrarActividad() => _ultimaActividad = _reloj();

  bool get vencido => _reloj().difference(_ultimaActividad) >= limite;
}
