import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


async def pulso_boton(dut, bit_idx):
    dut.uio_in.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.uio_in.value = 1 << bit_idx
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.uio_in.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)


@cocotb.test()
async def test_cerradura(dut):
    clock = Clock(dut.clk, 100, units="ns")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.rst_n.value = 0
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    await Timer(300, units="ns")
    dut.rst_n.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # 1. Almacenar contraseña de referencia 4'b1011 (SW7..SW4)
    dut.ui_in.value = 0xB0
    await pulso_boton(dut, 0)
    assert (int(dut.uo_out.value) & 0x07) == 0b100, (
        f"Esperado LED2=1 (0b100) tras guardar, obtenido {int(dut.uo_out.value) & 0x07:03b}"
    )

    # Cambiar switches no debe borrar contraseña ni encender LED0/LED1 antes de validar
    dut.ui_in.value = 0x00
    await RisingEdge(dut.clk)
    assert (int(dut.uo_out.value) & 0x07) == 0b100

    # 2. Validar contraseña incorrecta 4'b1010 (SW3..SW0)
    dut.ui_in.value = 0x0A
    await pulso_boton(dut, 1)
    assert (int(dut.uo_out.value) & 0x07) == 0b110, (
        f"Esperado acceso denegado LED2=1, LED1=1 (0b110), obtenido {int(dut.uo_out.value) & 0x07:03b}"
    )

    # 3. Validar contraseña correcta 4'b1011 (SW3..SW0)
    dut.ui_in.value = 0x0B
    await pulso_boton(dut, 1)
    assert (int(dut.uo_out.value) & 0x07) == 0b101, (
        f"Esperado acceso autorizado LED2=1, LED0=1 (0b101), obtenido {int(dut.uo_out.value) & 0x07:03b}"
    )

    # 4. Reiniciar con BTN2: limpia contraseña y apaga LED0 y LED1
    await pulso_boton(dut, 2)
    assert (int(dut.uo_out.value) & 0x07) == 0b000, (
        f"Esperado todo apagado tras reinicio (0b000), obtenido {int(dut.uo_out.value) & 0x07:03b}"
    )

    # Intentar validar tras reinicio sin configurar contraseña debe mantener LED0 y LED1 apagados
    dut.ui_in.value = 0x0B
    await pulso_boton(dut, 1)
    assert (int(dut.uo_out.value) & 0x07) == 0b000
