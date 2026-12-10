<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the name of the image must contain ONLY letters, numbers, underscores, and periods.

-->

## How it works

El diseño implementa una cerradura digital de 4 bits con almacenamiento y validación secuencial:

- **Almacenar contraseña (`uio_in[0]`, BTN0):** Guarda `ui_in[7:4]` como contraseña de referencia, activa `uo_out[2]` (`LED2`) y apaga `uo_out[1:0]`.
- **Validar contraseña (`uio_in[1]`, BTN1):** Compara `ui_in[3:0]` con la contraseña almacenada (si ya fue configurada): enciende `uo_out[0]` (`LED0`) si coinciden o `uo_out[1]` (`LED1`) si son distintas, manteniendo el resultado hasta una nueva acción.
- **Reiniciar (`uio_in[2]`, BTN2):** Borra la contraseña almacenada y apaga `uo_out[2:0]`, exigiendo configurar nuevamente la contraseña antes de autorizar acceso.

## How to test

El testbench en `test/test.py` simula pulsos en `BTN0`, `BTN1` y `BTN2` con reloj activo, probando el guardado de contraseña, validación fallida, validación exitosa, persistencia al cambiar entradas y reinicio completo.

## External hardware

Switches de contraseña de referencia y usuario, pulsadores de almacenar, validar y reiniciar, y LEDs indicadores de estado.
