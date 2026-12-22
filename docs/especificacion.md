# Especificación

Las reglas que sigue JJ Wallet. Los comentarios del código citan estas secciones: (5.4) es el
préstamo, (10.2) su caso de referencia. «Hito» es la etapa en la que se construyó cada parte; la
lista está en la sección 9.

## 1. Objetivo

Una app de escritorio portable para Windows que reemplaza una hoja de cálculo de finanzas. Se copia
la carpeta y se abre el programa: no necesita instalación, internet, cuentas ni servidores. Maneja
dos libros separados:

- **Personal:** sueldo, gastos diarios, pagos del mes, presupuesto, metas y costo de cada perfil
  (una mascota, un vehículo).
- **Negocio:** en los datos de ejemplo, un alojamiento llamado Casa Mirador, con sus ingresos,
  gastos y el préstamo con el que se compró. Si su cuenta no alcanza para una cuota, el titular o su
  pareja aportan dinero, y eso se registra como aporte, no como gasto personal.

## 2. Decisiones de producto

| Tema | Decisión |
|---|---|
| Distribución | Carpeta portable `.zip`, sin instalador |
| Datos | Subcarpeta `datos/` junto al programa |
| Acceso | Contraseña de 12 caracteres o más y una clave de recuperación impresa |
| Red | No contiene código de red |
| Tarjeta de crédito | Corte, pago y compras diferidas, con interés opcional |
| Respaldo | Manual y cifrado; exportar a CSV es opcional y avisa que no va cifrado |
| Efectivo | Se registran los gastos, sin controlar el saldo |

## 3. Herramientas

Flutter y Dart, `flutter_riverpod` para el estado, `go_router` para la navegación, `drift` sobre
SQLite3MultipleCiphers para la base, `cryptography` para Argon2id y AES-GCM, `fl_chart` para los
gráficos y `archive` con `xml` para leer y escribir Excel. Están prohibidos los paquetes de red,
analítica, publicidad y nube: `tool/verificar_sin_red.dart` falla si aparece alguno.

## 4. Capas

`core` y `motores` no importan Flutter ni Drift. `funciones` (las pantallas) solo habla con
`repositorios`; nunca consulta la base directamente.

## 5. Reglas de dominio

### 5.1 Dinero y tasas

- Todo monto es un entero en centavos: `$12,50` es `1250`. No se usa `double` en ninguna capa.
- `Dinero` suma, resta, multiplica por enteros y reparte sin perder centavos: el residuo va a la
  última parte.
- Las tasas se guardan en partes por millón: 23 % es `230000`; 8,33 % es `83300`.
- Se redondea medio hacia arriba, al centavo, en un solo lugar.
- Se aceptan `12.50`, `12,50`, `1,234.56` y `$ 12`. Se muestra `$1,234.56`.

### 5.2 Libros y movimientos

- Tipos: gasto, ingreso, transferencia (dentro de un libro), aporte (del personal al negocio),
  retiro (del negocio al personal), pago de capital (baja la deuda del préstamo) y ajuste (corrige
  un saldo).
- Solo el aporte y el retiro cruzan libros. El aporte de la pareja no tiene cuenta de origen: el
  dinero viene de fuera.
- Transferencias, aportes, retiros y ajustes no cuentan como gasto ni como ingreso.
- El medio de pago de un gasto es su cuenta de origen. Efectivo no lleva saldo.

### 5.3 Rol de pagos anual

- Un rol por año: haber mensual, salario básico unificado (SBU) y conceptos.
- Cada concepto es un ingreso o un descuento, con un valor fijo, un porcentaje del haber, el haber
  entre 12 o el SBU entre 12, y puede aplicarse en el rol o por fuera.
- Sueldo sugerido = haber + ingresos − descuentos que van en el rol. Se confirma o se escribe el
  monto real; la diferencia queda en la nota.

### 5.4 Préstamo en tasa alemana

- Capital constante: monto entre plazo, con el residuo en la última cuota.
- Interés sobre el saldo pendiente, según la convención: 30/360 (tasa entre 12), días reales/360 o
  días reales/365.
- Cada cuota puede llevar seguros, que no alteran el capital ni el interés.
- La tabla se calcula o se importa del banco. Si no coinciden, manda la del banco.
- Pagar una cuota crea dos movimientos enlazados: un gasto por el interés y los seguros, y un pago
  de capital.
- Flujo de caja = ingresos − gastos − capital. Resultado real = ingresos − gastos, porque el capital
  no es un costo.

### 5.5 Cobertura de la cuota

- Con 3 días o menos para una cuota pendiente: faltante = máximo entre cero y la cuota menos el
  saldo de la cuenta de pago. Si falta, el Inicio dice cuánto aportar y abre el aporte ya lleno.

### 5.6 Presupuesto

- Un tope mensual por categoría, vigente hasta que se cambie.
- Verde por debajo del 80 %, amarillo del 80 al 100 %, rojo por encima.
- Al guardar un gasto que deja su categoría en amarillo o rojo, se avisa.

### 5.7 Tarjeta de crédito

- Una compra hasta el día de corte entra al ciclo que cierra ese mes; después, al siguiente. Si el
  mes no tiene ese día, se usa el último.
- El gasto cuenta completo en la fecha de compra. Diferir solo cambia cuándo se paga.
- Con tasa, el interés de cada cuota se registra como gasto en su ciclo.
- Total de un ciclo = consumos + cuotas diferidas + sus intereses − pagos hechos.

### 5.8 Perfiles

- Una etiqueta opcional en un gasto. Muestra cuánto cuesta cada perfil al mes, al año y en promedio.

## 6. Modelo de datos

Todas las tablas del negocio comparten `id` (UUID v7), `creado_en`, `actualizado_en`, `eliminado_en`
y `dispositivo_id`, para poder sincronizar más adelante. Borrar es marcar `eliminado_en`. Los montos
son centavos, las tasas son ppm, los días `AAAA-MM-DD` y los meses `AAAA-MM`.

| Grupo | Tablas |
|---|---|
| Catálogos | `libros`, `personas`, `cuentas`, `categorias`, `perfiles`, `atajos` |
| Movimientos | `movimientos` |
| Sueldo | `roles_anuales`, `rol_conceptos` |
| Pagos y metas | `pagos_recurrentes`, `ocurrencias_checklist`, `presupuestos`, `metas_ahorro` |
| Préstamo | `prestamos`, `cuotas_prestamo` |
| Tarjeta | `compras_diferidas`, `cuotas_diferidas` |
| Internas | `ajustes`, `registro_cambios` (la llenan disparadores en cada cambio) |

## 7. Requisitos de seguridad

1. Llaves en dos niveles: una llave aleatoria de 32 bytes cifra la base y se guarda envuelta dos
   veces, con la contraseña y con la clave de recuperación.
2. Argon2id con sal de 16 bytes, calibrado para tardar entre 0,5 y 1,5 segundos.
3. Contraseña de 12 caracteres o más, con indicador de fortaleza. Clave de recuperación de 128 bits
   que se muestra una vez y hay que confirmar.
4. La base es ilegible sin la llave, y eso se verifica.
5. Nunca se escriben en disco ni en registros la contraseña, la clave, la llave ni los montos.
6. Bloqueo tras 5 minutos sin actividad, configurable de 1 a 30.
7. Un archivo `.en_uso` evita abrir la misma carpeta desde dos equipos.
8. Copia automática antes de cada cambio de esquema; se conservan las 5 últimas.
9. Respaldo manual `.jjwallet`, cifrado, que se restaura con la contraseña o con la clave.
10. Exportar a CSV avisa que el archivo no está cifrado.
11. Sin código de red ni telemetría.
12. Los errores llegan a la pantalla en español y sin trazas; el registro técnico no guarda datos
    sensibles.

## 8. Convenciones

Los nombres del dominio van en español, sin tildes ni eñes. Los motores y repositorios devuelven
`Resultado<T>`, con un código estable y un mensaje para la persona. Los motores se prueban con los
casos de la sección 10 y los repositorios contra una base en memoria.

## 9. Hitos

| N.º | Qué agregó |
|---|---|
| 0 a 3 | Proyecto y cifrado, dinero y fechas, contraseña y sesión, modelo de datos |
| 4 a 7 | Cuentas y categorías, registro con teclado, movimientos y saldos, respaldos y CSV |
| 8 a 11 | Rol de pagos, presupuesto, pagos del mes y metas, resumen y pendientes |
| 12 a 15 | Tabla alemana, pago de cuotas, aportes y cobertura, resultado del negocio |
| 16 y 17 | Tarjeta de crédito, revisión de seguridad y versión 1.0 |
| 18 | Inicio simple y tablero de análisis |
| 19 | Tema oscuro, plantilla de Excel del préstamo y débito desde una cuenta personal |
| 20 | Aspecto de terminal, con animaciones que se pueden apagar |

## 10. Casos de referencia

### 10.1 Tabla alemana

- A) $12.000 al 12 % anual en 12 meses, 30/360: capital de $1.000 en cada cuota; interés de $120 en
  la primera, $110 en la segunda y $10 en la última; interés total de $780.
- B) $10.000 en 3 meses al 0 %: $3.333,33, $3.333,33 y $3.333,34.
- C) El caso A con $5 de seguro por cuota: la primera suma $1.125.
- D) Días reales/360 con periodos de 30, 31 y 28 días: el interés cambia con los días.

### 10.2 Rol anual

- Haber de $1.350 y SBU de $460: seguridad social del 9,45 % = $127,58; décimo tercero = $112,50;
  fondos de reserva del 8,33 % = $112,46; décimo cuarto = $38,33.
- Con un haber de $1.600: $151,20, $133,33 y $133,28.

### 10.3 Tarjeta

- Corte el 20 y pago el 5. Una compra del 20/09 se paga el 05/10; una del 21/09, el 05/11.
- Corte el 31 en febrero: corta el último día.
- $600 diferidos a 6 meses sin interés: 6 cuotas de $100, y el gasto cuenta completo en su mes.
- $600 a 3 meses al 12 %: capital de $200 e intereses de $6, $4 y $2.

### 10.4 Cobertura

- Saldo de $800 y cuota de $950: faltan $150. Con $1.000 no falta nada. A 4 días no se avisa.

### 10.5 Resultado del negocio

- Ingresos de $1.200, gastos de $300, interés y seguros de $400 y capital de $500: flujo de caja de
  $0 y resultado real de $500.
