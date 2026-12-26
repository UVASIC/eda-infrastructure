
import random

import cocotb
from cocotb.triggers import Timer

@cocotb.test()
async def test_alu(dut):
    dut.input1.value = 1
    dut.input2.value = 1
    dut.sel.value = 0

    await Timer(10, unit="ns")

    expected = 2
    actual = dut.result.value
    assert actual == expected, (
        f"a=0, b=0, "
        f"expected={expected}, actual={actual}"
    )
