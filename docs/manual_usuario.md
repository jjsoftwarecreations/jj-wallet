# JJ Wallet · Manual de uso

JJ Wallet lleva tus finanzas personales y las de tu negocio en una sola app para Windows. En los datos
de ejemplo, el negocio es un alojamiento llamado Casa Mirador.
No necesita instalación ni internet, y todo queda cifrado en la carpeta `datos\`, junto a
`jj_wallet.exe`. Tiene aspecto de terminal, siempre oscuro: letra de consola, azul y
cian sobre fondo negro (cian = bien, ámbar = atención, rojo = problema), el prompt
`┌──(jj㉿wallet)` sobre cada pantalla y, abajo, una cinta con tus últimos movimientos.

## Primeros pasos

1. **Descomprime** el `.zip` en una carpeta donde puedas escribir (Documentos o una memoria USB) y
   abre `jj_wallet.exe`. Si Windows muestra «Windows protegió su PC», elige «Más información» y
   luego «Ejecutar de todas formas».
2. **Crea tu contraseña maestra**, de al menos 12 caracteres. El indicador te dice qué tan fuerte es.
3. **Guarda la clave de recuperación.** Se muestra una sola vez. Imprímela o guárdala en papel,
   fuera de la PC, y escribe los dos grupos que te pide para confirmar que la anotaste. Sin la
   contraseña ni esta clave, nadie (tampoco tú) puede abrir los datos.
4. El **asistente** te pide el mes desde el que empiezas y tus cuentas con su saldo inicial.

La app se **bloquea sola** tras 5 minutos sin uso (se cambia en Ajustes, de 1 a 30) y con el
candado de arriba. Para volver a entrar, escribe tu contraseña.

## El día a día

- **Inicio** es la primera pantalla, con letra grande: cuánto **tienes** en tus bancos, ahorros y
  efectivo (y cuánto debes en tarjetas), cuánto **gastaste** este mes y cuánto te **queda del
  presupuesto**. Los botones grandes registran un gasto o un ingreso y abren los pagos del mes.
- Debajo, **lo que falta hacer**, en orden de urgencia (confirmar la cuota que el banco debitó,
  aportar para la cuota del préstamo, pagar la tarjeta, registrar el sueldo, pagos del mes,
  respaldo). Cada aviso desaparece cuando lo resuelves. El número junto a «Inicio» en el menú dice
  cuántos hay.
- Más abajo, **tus últimos seis meses** en dos gráficos: ingresos y gastos por mes y en qué se fue
  el dinero. El detalle, con filtros, está en Análisis.
- **Registrar (Ctrl+N)** desde cualquier pantalla: gastos, ingresos y transferencias, uno tras
  otro, solo con el teclado.
  - **Tab** pasa al siguiente campo y **Enter** guarda.
  - **↑/↓** cambia el día; **Ctrl+↑/↓**, la semana.
  - **Ctrl+G / Ctrl+I / Ctrl+T** eligen gasto, ingreso o transferencia; **Ctrl+L** cambia de libro.
  - Los **atajos** (menú Atajos) llenan categoría, cuenta y monto con un número o un nombre.
- **Movimientos**: lista filtrable. Toca uno para corregirlo; lo que borres se puede deshacer
  enseguida. Si el saldo de una cuenta no coincide con el del banco, usa «Ajustar al saldo real»
  (en Cuentas, o en Movimientos con esa cuenta filtrada).
- Arriba eliges el **libro**: Personal o Casa Mirador.

## Tu mes (libro Personal)

- **Rol de pagos**: carga tu rol del año (haber, SBU, descuentos). La app calcula el sueldo del mes
  y el Inicio te propone registrarlo.
- **Pagos del mes**: tus pagos que se repiten. Cada mes aparecen solos; «Pagar» registra el
  movimiento, que puedes corregir antes de guardar. «Omitir» si ese mes no se paga.
- **Presupuesto**: un tope por categoría. Azul hasta el 80 %, amarillo hasta el 100 %, rojo si te
  pasas. Al registrar un gasto te avisa si una categoría está cerca del tope o lo pasó.
- **Metas**: cada meta mira el saldo de su cuenta y muestra cuánto falta.
- **Perfiles**: cuánto cuesta cada mascota o vehículo por mes y por año.
- **Tarjeta**: estado de cuenta de cada ciclo y cuánto pagar. Al registrar un gasto con tarjeta
  puedes marcar **«Diferir»**. El gasto cuenta completo en ese mes y las cuotas (con su interés,
  si lo lleva) se cobran ciclo a ciclo. «Registrar pago de tarjeta» es una transferencia desde tu
  banco.
- **Resumen**: el mes de un vistazo. Disponible del presupuesto, gasto por categoría y por medio
  de pago, pagos del mes, metas y perfiles.

## Casa Mirador

- **Préstamo**: créalo con sus datos (se calcula la tabla alemana) o con la tabla del banco. Si no
  coinciden, manda la del banco. Las cuotas que ya pagaste antes de usar la app se marcan con
  «Cuotas ya pagadas». «Pagar» registra el interés y los seguros como gasto y el capital como pago
  de capital; «Deshacer» los quita.
- **La plantilla de Excel** es la forma fácil de cargar la tabla del banco:
  1. Toca **«Descargar plantilla»** (en «Nuevo préstamo» o en el menú ⋮ del préstamo) y elige dónde
     guardarla.
  2. Ábrela en Excel. En la hoja **Préstamo** pon el nombre, el banco, el monto, la tasa, el número
     de cuotas, el desembolso y, si el banco la debita de tu cuenta, el día y el nombre de esa
     cuenta. En la hoja **Tabla**, una fila por cuota: puedes pegar la tabla del banco tal cual.
  3. Guárdala y **arrástrala a la pantalla Préstamo** (o usa «Importar desde Excel o CSV»).
  La app limpia los datos (símbolos de dólar, miles con punto o coma, filas de título o de totales,
  la cuota 0 del desembolso), revisa las fechas y las sumas, llena el formulario y te muestra la
  tabla con los avisos antes de guardar. Si la tabla del banco no coincide con la que calcula la
  app (algunos dan una cuota de gracia o cobran por días reales), lo marca en ámbar y guarda la del
  banco. También acepta otro Excel (.xlsx) o un CSV del banco; un Excel antiguo (.xls)
  hay que guardarlo antes como .xlsx. Si sueltas el archivo con un préstamo a
  la vista, te ofrece **reemplazar su tabla** (las cuotas pagadas se conservan).
- **Débito y fecha tope** (el enlace «Cambiar» en el préstamo): si el banco cobra la cuota de tu
  cuenta personal, elige esa cuenta y el día del mes en que la debita. Tres días antes, el Inicio
  te avisa si esa cuenta no alcanza. Desde ese día, el Inicio pregunta **«¿Ya te debitaron la
  cuota?»**: toca **«Sí, ya se pagó»** y se registran tu aporte (de tu cuenta al negocio), el
  interés y los seguros como gasto del negocio y el capital. Si te equivocaste, «Deshacer».
- **Aportes**: lo que tú o tu pareja ponen en el negocio y los retiros de utilidades. No son gasto
  ni ingreso: solo mueven dinero entre cuentas. Si faltan 3 días o menos para una cuota y la cuenta
  del negocio no alcanza, el Inicio te dice cuánto aportar (con débito, cuánto depositar en tu
  cuenta). Las cuotas debitadas de tu cuenta ya cuentan como aporte tuyo.
- **Resumen** (con el libro Casa Mirador elegido): **flujo de caja** (ingresos − gastos − capital)
  y **resultado real** (ingresos − gastos), el préstamo, los aportes y los últimos 12 meses.

## Análisis: el detalle en gráficos

- **Análisis** (o «Ver análisis detallado» en el Inicio) es un tablero con gráficos. Arriba eliges
  el **libro** (Personal, Casa Mirador o Ambos) y las **fechas**: este mes, mes anterior, un mes,
  últimos 3 o 12 meses, este año, un año o un rango de fechas. Esa barra queda fija arriba.
- Un periodo que **aún no termina** (este mes, este año, los últimos 12 meses) llega **hasta hoy**
  y se compara con el mismo tramo antes: este mes con los mismos días del mes anterior, y este año
  con el mismo tramo del año pasado (no con el año completo). La barra lo dice: «(hasta hoy) · se
  compara con…».
- Las **cifras clave**: ingresos, gastos, balance, tasa de ahorro y gasto por día; con el negocio,
  también el capital del préstamo y el flujo de caja (en Casa Mirador sola, la tasa se llama
  **margen**). La flecha y el porcentaje dicen si subió o bajó, en cian si es bueno y en rojo si es
  malo. Pasa el mouse sobre una cifra para ver qué significa.
- **¿En qué se fue el dinero?**: dona de gasto por categoría con su tabla de montos y
  porcentajes. **Toca una categoría** (en la dona o en la tabla), o una cuenta en «Gasto por medio
  de pago», y todo el tablero muestra solo eso. El filtro aparece arriba; quítalo con la ✕. Con una
  categoría elegida solo se ven cifras de gasto (sin ingresos ni balance, que ahí no dicen nada).
- **Ingresos y gastos** por día (hasta dos meses) o por mes, y el **balance acumulado**. Pasa el
  mouse sobre el gráfico para ver las cifras, o toca el botón de tabla para verlas todas.
- También: **gasto por perfil** y **los gastos más grandes** del periodo.

## Animaciones y efectos

Las cifras se «descifran» al aparecer, el cursor parpadea, un escáner recorre los gráficos y la
cinta de abajo corre. Si distraen o la PC va lenta, apágalos en **Ajustes → Apariencia →
«Animaciones y efectos»**: la app queda igual, pero quieta. Si Windows tiene activado «reducir
movimiento» (Configuración → Accesibilidad → Efectos visuales → Efectos de animación), tampoco
se anima nada.

## Respaldos y seguridad

- **Crea un respaldo** al menos una vez por semana: Ajustes → «Crear respaldo». Es un archivo
  `.jjwallet` cifrado; guarda una copia fuera de esta PC. El Inicio te lo recuerda a los 7 días.
- **Restaurar**: en la pantalla de entrada, «Restaurar un respaldo», con la contraseña que tenía el
  respaldo o su clave de recuperación. Lo que había no se borra: queda en
  `datos\antes_de_restaurar_<fecha>\`.
- **¿Olvidaste la contraseña?** En la pantalla de entrada, «Olvidé mi contraseña»: con la clave
  de recuperación eliges una contraseña nueva.
- **Exportar a CSV** (Ajustes) crea un archivo para Excel que **no está cifrado**.
- Usa la carpeta `datos\` en **un solo equipo a la vez**. No la pongas en OneDrive o Google Drive
  si la abres en dos PCs.
- Para **actualizar** a una versión nueva: haz un respaldo, descomprime la versión nueva en otra
  carpeta y copia dentro tu carpeta `datos\`. Nunca la reemplaces por una vacía.
