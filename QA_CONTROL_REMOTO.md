# QA — Navegación con control remoto (Android TV)

Ronda de pruebas manuales en el emulador **SmartDrip_TV** (Google TV, API 34,
arm64), simulando eventos reales de control remoto vía ADB
(`KEYCODE_DPAD_UP/DOWN/LEFT/RIGHT/CENTER`) — sin usar mouse ni touch — para
validar que la app es completamente operable solo con las flechas y Enter.

## Metodología

Por cada pantalla:
1. Navegar desde el sidebar hacia el contenido con flecha derecha.
2. Recorrer todos los controles interactivos con las flechas.
3. Activar cada control con Enter (`DPAD_CENTER`) y verificar el resultado.
4. Volver al sidebar y repetir con la siguiente pantalla.

## Resultados

| # | Prueba | Resultado |
|---|--------|-----------|
| 1 | Foco inicial al abrir la app (autofocus en "Inicio") | Exitosa |
| 2 | Flechas arriba/abajo mueven el foco entre las 5 secciones del sidebar | Exitosa |
| 3 | Enter en el sidebar activa la sección y cambia el contenido | Exitosa |
| 4 | Inicio → flecha derecha alcanza los 3 accesos rápidos en orden | Exitosa |
| 5 | Accesos rápidos de Inicio navegan a su sección con Enter | Exitosa |
| 6 | Monitoreo → flecha derecha alcanza directo el botón "Actualizar ahora" | Exitosa |
| 7 | "Actualizar ahora" con Enter dispara la solicitud real a Firebase | Exitosa |
| 8 | Control → flecha derecha alcanza el selector Automático/Manual | Exitosa |
| 9 | Cambiar a Manual con Enter habilita el botón de encendido | Exitosa |
| 10 | Botón de encender/apagar bomba alcanzable y activable con Enter | Exitosa |
| 11 | Configuración → steppers (+/-) de Altura e Intervalo alcanzables y funcionales con Enter | Exitosa |
| 12 | Configuración → switches "Notificaciones"/"Base de datos" alcanzables con D-pad | **Falló → corregido** |
| 13 | Historial: pantalla de solo lectura, D-pad no se "pierde" (se queda en el sidebar) | Exitosa |
| 14 | Inicio: flecha arriba desde el último acceso rápido | Funciona, pero salta a un ítem del sidebar sin relación aparente (ver limitación conocida) |

## Bug encontrado y corregido

**`SettingSwitch` (pantalla Configuración) no era alcanzable con el control
remoto.** Usaba un `GestureDetector` simple en vez de `Material`+`InkWell`,
por lo que nunca entraba al árbol de foco: no había forma de llegar a él ni
de activarlo con Enter, solo respondía al toque directo (mouse/touch), algo
inutilizable en una TV real sin touch. Se corrigió replicando el mismo
patrón de foco (con anillo visual) que usan el resto de los controles de la
app. Verificado de nuevo tras el fix: el switch ya se alcanza con la flecha
y se activa con Enter.

## Limitación conocida (no corregida en esta ronda)

En la pantalla **Inicio**, presionar flecha **arriba** desde el último
acceso rápido ("Consumo del mes") salta al último ítem del sidebar
("Configuración") en vez de quedarse quieto o subir a una tarjeta cercana.
Esto ocurre porque las tarjetas de estado (Nivel, Distancia, Agua
disponible, Bomba) son de solo lectura y no son "enfocables", así que el
algoritmo de navegación direccional de Flutter busca el elemento enfocable
más cercano en esa dirección y termina en el sidebar. Se intentó resolver
con `FocusTraversalGroup`/`FocusScope` alrededor del sidebar y el
contenido, pero `FocusScope` corrige el salto a costa de **romper el acceso
completo** al contenido desde el sidebar (regresión peor que el problema
original), así que se revirtió. Queda documentado como mejora pendiente
para una futura iteración (por ejemplo, haciendo focusable-pero-inerte cada
tarjeta de estado).

## Validación con hardware real

Además de las pruebas de navegación, se confirmó que:
- La app lee datos reales del prototipo IoT (ESP8266) vía Firebase
  Realtime Database (nivel, distancia, modo, estado de la bomba).
- La escritura de "solicitar actualización" llega correctamente a Firebase
  (confirmado con `curl` contra la base de datos real).
- El estado de carga del botón "Actualizar ahora" se libera solo con un
  timeout de seguridad de 15s cuando el ESP no responde a tiempo.
