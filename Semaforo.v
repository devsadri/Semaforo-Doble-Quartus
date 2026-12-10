module Semaforo (


input clk_50mhz, //PIN_P11 (reloj base)

input rstn_i, //PIN_A7 (reset key1)

input sw_enable, //PIN c10 (switch sw0: 0 = aus, 1 = normal)


//semaforo a

output reg led_rojo,

output reg led_naranja,

output reg led_verde,


//semaforo b

output reg led_rojo2,

output reg led_naranja2,

output reg led_verde2



);


wire clk_lento;


//divisior de frecuancias

df mi_divisor (


.clk_i(clk_50mhz),

.rstn_i (rstn_i),

.clk_o(clk_lento)

);

//Definicion 5 estados de la intersección

parameter S0 = 3'b000; // A B idle

parameter S1 = 3'b001; // A verde, B rojo

parameter S2 = 3'b010; // A naranja, B rojo

parameter S3 = 3'b011; // A rojo, B verde

parameter S4 = 3'b100; // A rojo, B naranja

reg [2:0] estado_actual;

reg [2:0] estado_siguiente;

//always @(negedge clk_push or negedge rstn_i )

always @(posedge clk_lento or negedge rstn_i)

begin

if (!rstn_i)

estado_actual <= S0;

else

estado_actual <= estado_siguiente;

end

// Lógica de Transicion a la interseccion

always @(*)

begin

if (!sw_enable) begin

estado_siguiente = S0;

end

else begin

if (estado_actual == S0)

estado_siguiente = S1;

else if(estado_actual == S1)

estado_siguiente = S2;

else if(estado_actual == S2)

estado_siguiente = S3;

else if(estado_actual == S3)

estado_siguiente = S4;

else if(estado_actual == S4)

estado_siguiente = S1;

else

estado_siguiente = S0;

end

end

always @(*)

begin

//Semaforo A, apagar todos

led_rojo = 1'b0;

led_verde = 1'b0;

led_naranja = 1'b0;

//Semaforo B apagar todos

led_rojo2 = 1'b0;

led_verde2 = 1'b0;

led_naranja2 = 1'b0;

/*

if (estado_actual == S0)

led_naranja = clk_lento;

else if( estado_actual == S1)

led_rojo = 1'b1;

else if( estado_actual == S2)

led_verde = 1'b1;

else if( estado_actual == S3)

led_naranja = 1'b1;

end

*/

if (estado_actual == S0) begin

led_naranja = clk_lento;

led_naranja2 = clk_lento;

end

else if( estado_actual == S1) begin

led_verde = 1'b1;

led_rojo2 = 1'b1;

end

else if( estado_actual == S2) begin

led_naranja = 1'b1;

led_rojo2 = 1'b1;

end

else if( estado_actual == S3) begin

led_rojo = 1'b1;

led_verde2 = 1'b1;

end

else if( estado_actual == S4) begin

led_rojo = 1'b1;

led_naranja2 = 1'b1;

end


end

endmodule

