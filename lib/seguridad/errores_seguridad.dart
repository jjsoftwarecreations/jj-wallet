import '../core/resultado.dart';

/// La contraseña no abre la llave. No dice nada más: ni cuántos caracteres acertó ni si existe.
final class ContrasenaIncorrecta extends ErrorDominio {
  const ContrasenaIncorrecta()
    : super('contrasena_incorrecta', 'La contraseña no es correcta. Vuelve a intentarlo.');
}

/// La clave de recuperación tiene el formato correcto pero no abre la llave.
final class ClaveRecuperacionIncorrecta extends ErrorDominio {
  const ClaveRecuperacionIncorrecta()
    : super(
        'clave_recuperacion_incorrecta',
        'Esa clave de recuperación no corresponde a estos datos. Revisa la hoja donde la anotaste.',
      );
}

/// `llaves.json` falta, está incompleto o fue modificado.
final class LlavesDanadas extends ErrorDominio {
  const LlavesDanadas()
    : super(
        'llaves_danadas',
        'El archivo de llaves (datos\\llaves.json) está dañado o incompleto. Sin él no se pueden '
            'abrir tus datos. Restaura un respaldo.',
      );
}

/// Existe `llaves.json` pero falta la base de datos.
final class BaseNoEncontrada extends ErrorDominio {
  const BaseNoEncontrada()
    : super(
        'base_no_encontrada',
        'No se encontró la base de datos (datos\\jj_wallet.db). No se creó una nueva para no '
            'ocultar el problema. Restaura un respaldo.',
      );
}

/// La contraseña nueva no cumple las reglas.
final class ContrasenaDebil extends ErrorDominio {
  const ContrasenaDebil(String mensaje) : super('contrasena_debil', mensaje);
}
