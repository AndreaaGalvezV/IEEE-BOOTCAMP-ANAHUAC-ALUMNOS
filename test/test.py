import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def probar_candado(dut):
    async def esperar():
        await Timer(10, units="ns")

    async def pulso(bit):
        dut.uio_in.value = 1 << bit
        await esperar()
        dut.uio_in.value = 0
        await esperar()

    async def comprobar(segmentos, estado):
        await esperar()
        assert int(dut.uo_out.value) == segmentos
        assert int(dut.uio_out.value) == estado << 2
        assert int(dut.uio_oe.value) == 0x1c

    dut.clk.value = 0
    dut.ena.value = 1
    dut.uio_in.value = 0
    dut.ui_in.value = 0x5a
    dut.rst_n.value = 0
    await esperar()
    dut.rst_n.value = 1
    await pulso(0)
    await comprobar(0x3f, 0b010)

    dut.ui_in.value = 0xa5
    for segmentos in (0x06, 0x5b, 0x4f):
        await pulso(1)
        await comprobar(segmentos, 0b110 if segmentos == 0x4f else 0b010)

    dut.ui_in.value = 0x5a
    await pulso(1)  # La alarma bloquea incluso la clave correcta.
    await comprobar(0x4f, 0b110)

    dut.rst_n.value = 0
    await esperar()
    dut.rst_n.value = 1
    await comprobar(0x3f, 0b010)
    await pulso(1)  # La clave se conserva tras el reinicio.
    await comprobar(0x3f, 0b001)
