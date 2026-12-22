# JJ Wallet

[![Pruebas](https://github.com/jjsoftwarecreations/jj-wallet/actions/workflows/pruebas.yml/badge.svg)](https://github.com/jjsoftwarecreations/jj-wallet/actions/workflows/pruebas.yml)

App de escritorio para llevar las finanzas personales y las de un negocio pequeño. Es portable: una
carpeta con el programa y los datos cifrados, sin instalación, sin cuentas y sin internet.

**Portable, encrypted finance app for Windows: loans, credit cards, budgets and dashboards.** [More in English](#in-english)

### [⬇ Descargar la demostración · Download the demo](https://github.com/jjsoftwarecreations/jj-wallet/releases/latest) · [Ver todas las pantallas · All screens](docs/recorrido.md)

![Demostración: el saldo del mes, un registro con el teclado, los gráficos filtrados por categoría, el presupuesto y el préstamo](docs/demo.gif)

Los nombres y las cifras de este repositorio son inventados.

## Qué hace

- **Registro rápido con el teclado.** Un gasto normal son 7 teclas; con un atajo, 4.
- **Dos libros separados**, el personal y el del negocio, con aportes y retiros entre ellos.
- **Préstamos en tasa alemana.** Calcula la tabla o importa la del banco desde Excel o CSV, revisa
  fechas y sumas fila por fila y, si no coinciden, usa la del banco.
- **Tarjetas de crédito** con ciclos, fechas de corte y compras diferidas con o sin interés.
- **Presupuesto, pagos del mes y metas**, con avisos de lo que falta por hacer.
- **Tablero de análisis** con filtros, comparación contra el periodo anterior y gráficos que se
  filtran al tocarlos.
- **Respaldos cifrados** que se restauran con la contraseña o con una clave de recuperación.

El [manual de uso](docs/manual_usuario.md) explica cada pantalla.

## Seguridad

- La base completa está cifrada (SQLite3MultipleCiphers, formato SQLCipher 4).
- La llave de la base es aleatoria y se guarda envuelta con AES-256-GCM. La abre la contraseña o la
  clave de recuperación, derivadas con Argon2id.
- La app se bloquea sola por inactividad, cierra la base y borra la llave de la memoria.
- No contiene código de red. Un script lo comprueba en cada cambio, también dentro de las
  dependencias.

La [revisión de seguridad](docs/revision_seguridad.md) recorre los doce requisitos, con el código y
las pruebas de cada uno.

## Pruébala

En la [última versión](https://github.com/jjsoftwarecreations/jj-wallet/releases/latest) hay dos archivos para
Windows 10 u 11 de 64 bits. Se descomprimen en cualquier carpeta y se abre `jj_wallet.exe`:

- `JJ_Wallet_demo` trae dos años de datos inventados. La contraseña está en `LEEME_DEMO.txt`.
- `JJ_Wallet` viene vacía, para empezar de cero.

Como no está firmada, Windows puede mostrar «Windows protegió su PC»: elige «Más información» y luego
«Ejecutar de todas formas».

Para compilarla necesitas Windows 10 u 11, Flutter 3.47 o superior y Visual Studio con «Desarrollo
para el escritorio con C++»:

```powershell
flutter pub get
flutter run -d windows
```

En modo de desarrollo los datos van a `.datos_dev\`. Para generar el paquete portable:

```powershell
powershell -ExecutionPolicy Bypass -File tool\empaquetar_windows.ps1
```

## Cómo está organizada

```
lib/core/          dinero en centavos, tasas, fechas e identificadores
lib/motores/       cálculos: préstamo, tarjeta, presupuesto, reportes, saldos
lib/seguridad/     contraseña, llaves, sesión y bloqueo
lib/datos/         base cifrada, respaldos, Excel y CSV
lib/repositorios/  única entrada a los datos
lib/funciones/     una carpeta por pantalla
tool/              empaquetado, demostración y comprobación de red
```

`core` y `motores` son Dart puro: no conocen la interfaz ni la base, y una prueba lo vigila. Todo el
dinero son centavos enteros; ningún cálculo usa decimales de punto flotante.

La [especificación](docs/especificacion.md) reúne las reglas de cálculo, el modelo de datos y los
casos de referencia. Los números entre paréntesis en los comentarios del código, como (5.4), apuntan
a sus secciones. Las [decisiones técnicas](docs/decisiones.md) explican los porqués.

## Pruebas

```powershell
flutter analyze
flutter test
dart run tool/verificar_sin_red.dart
```

Cubren los cálculos con casos resueltos a mano, la base con consultas SQL escritas aparte, el
cifrado, los respaldos y el uso de las pantallas. Corren en GitHub Actions, en Windows, con cada
cambio. De cada versión publicada se abre además la demostración, tal como se descarga.

## In English

JJ Wallet is a portable, offline Windows app for personal and small-business finances, built with
Flutter. The whole database is encrypted (SQLCipher format, Argon2id-derived keys) and the app ships
no networking code. It covers keyboard-first entry, German-amortization loans with bank-table import,
credit-card cycles, budgets, goals and an analysis dashboard. All names and figures here are made up.

---

© 2026 JJ Software Creations. Código publicado como muestra de trabajo. Todos los derechos reservados.
