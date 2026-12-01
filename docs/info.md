## Cómo funciona

El candado almacena una clave de ocho bits y la compara con el valor presente en las entradas. Un flanco ascendente en `uio[0]` guarda la clave; un flanco ascendente en `uio[1]` realiza un intento. La clave debe programarse antes del primer intento. La señal `clk` de Tiny Tapeout no se usa: el circuito conserva las señales de reloj independientes del diseño original.

Un intento correcto abre el candado. Tres intentos incorrectos activan la alarma y bloquean la apertura hasta un reinicio. El display de siete segmentos muestra el número de intentos fallidos. `rst_n` reinicia el estado y la alarma, pero no cambia la clave guardada.

## Cómo probarlo

1. Con `rst_n` en bajo, reinicia el candado y después coloca `rst_n` en alto.
2. Coloca la clave en `ui[7:0]` y da un pulso ascendente en `uio[0]` para guardarla.
3. Coloca un valor en `ui[7:0]` y da un pulso ascendente en `uio[1]`. Comprueba `uio[2]` si la clave es correcta.
4. Reinicia e intenta una clave incorrecta tres veces. El display mostrará 1, 2 y 3, y se activará `uio[4]`. Reinicia para apagar la alarma.

## Hardware externo

Conecta interruptores a `ui[7:0]` y botones con antirrebote a `uio[0]` y `uio[1]`. Conecta un display de cátodo común a `uo[6:0]` (segmentos a a g), con resistencias limitadoras de corriente. `uo[7]` mantiene apagado el punto decimal. Las salidas `uio[2]`, `uio[3]` y `uio[4]` indican abierto, bloqueado y alarma, respectivamente.
