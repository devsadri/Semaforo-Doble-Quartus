# Semáforo Doble en Verilog HDL — FPGA DE10-Lite

Sistema de control vehicular para una intersección de dos vías (semáforos A y B) implementado en **Verilog HDL**, sintetizado en **Intel Quartus** y validado en la tarjeta de desarrollo **DE10-Lite** (FPGA Altera MAX 10 `10M50DAF484C7G`) acoplada a una tablilla de pruebas (protoboard)[cite: 15, 16, 22, 91].

---

## ¿Qué hace el sistema?

* **Divisor de frecuencia (`df.v`):** Recibe la señal de reloj de 50 MHz (`PIN_P11`) y el reset activo en bajo (`PIN_A7`), contando `124,999,999` ciclos para invertir `clk_o` (`clk_lento`) cada 2.5 segundos (periodo total de 5 segundos)[cite: 15, 16, 42].
* **Máquina de estados finitos (`Semaforo.v`):** Implementa una FSM de 5 estados (`S0` a `S4`) sincronizada por `posedge clk_lento` o `negedge rstn_i` y controlada por `sw_enable` (`PIN_C10`, `SW0`):
  * **`S0` (Modo preventivo / inactivo, `sw_enable = 0`):** `led_naranja` y `led_naranja2` conmutan con `clk_lento` mientras el resto de las luces permanecen apagadas.
  * **`S1`:** `led_verde` activo en semáforo A y `led_rojo2` activo en semáforo B.
  * **`S2`:** `led_naranja` activo en semáforo A y `led_rojo2` activo en semáforo B.
  * **`S3`:** `led_rojo` activo en semáforo A y `led_verde2` activo en semáforo B.
  * **`S4`:** `led_rojo` activo en semáforo A y `led_naranja2` activo en semáforo B, regresando a `S1` en el siguiente flanco si `sw_enable` sigue en `1`[cite: 16, 44].
* **Conexión física en `GPIO (JP1)` y protoboard:**
  * Entradas de control y reloj: `PIN_P11` (reloj 50 MHz), `PIN_A7` (`KEY1`, reset) y `PIN_C10` (`SW0`, habilitación)
  * Salidas de LEDs: 6 señales ruteadas desde `PIN_V10` hasta `PIN_W8` en el encabezado `JP1` (3.3-V LVTTL), conectadas en la protoboard a través de resistencias limitadoras y tierra común.
  * Alimentación hacia protoboard: toma de `GND` (pin 12 de `JP1`) y `5V` (pin 11 de `JP1`) hacia los rieles de la protoboard para alimentar el montaje externo.

---

## Estructura del proyecto

```text
semaforo-doble-de10-lite/
├── df.v                  # Divisor de frecuencia (50 MHz -> clk_o de 5 s de periodo)
├── Semaforo.v            # Módulo principal con FSM de 5 estados y lógica de salidas
├── *.sof                 # Bitstream sintetizado para la FPGA MAX 10
└── README.md             # Documentación técnica del proyecto
```[cite: 15, 16, 22, 35]

---

## Síntesis y ejecución en DE10-Lite

1. **Preparar el diseño en Quartus:**
   * Crea o abre el proyecto para el dispositivo `10M50DAF484C7G` e incluye `df.v` y `Semaforo.v` (con `Semaforo` como entidad principal).
2. **Asignar pines y cablear la protoboard:**
   * En **Pin Planner**, asigna `clk_50mhz` a `PIN_P11`, `rstn_i` a `PIN_A7`, `sw_enable` a `PIN_C10` y las 6 salidas de LEDs en el rango `PIN_V10` a `PIN_W8` del encabezado `JP1` (`3.3-V LVTTL`).
   * Conecta en la protoboard los LEDs con sus resistencias limitadoras, la referencia a `GND` (pin 12) y la línea de alimentación desde el pin 11 (`5V`) / pin 12 (`GND`) de `JP1`.
3. **Compilar y programar vía USB-Blaster:**
   * Compila el proyecto para generar el archivo `.sof`[cite: 35, 60].
   * Conecta la tarjeta DE10-Lite por USB (`J3`), abre **Tools > Programmer**, selecciona `USB-Blaster [USB-0]` en modo `JTAG`, carga el `.sof`, marca `Program/Configure` y presiona **Start**.
4. **Probar operación:**
   * Usa `KEY1` (`PIN_A7`) para reiniciar a `S0`, `SW0` (`PIN_C10`) en `0` para el modo intermitente y `SW0` en `1` para iniciar la secuencia `S1 -> S2 -> S3 -> S4 -> S1`.
   <img width="900" height="1600" alt="imagen" src="https://github.com/user-attachments/assets/f732d312-b6cc-4043-af7c-89ef3a07f026" />

