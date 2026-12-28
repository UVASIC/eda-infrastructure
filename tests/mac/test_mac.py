
import random

import cocotb
from cocotb.triggers import Timer


async def tick(dut):
    dut.clk_i.value = 0
    await Timer(5, unit="ns")
    dut.clk_i.value = 1
    await Timer(5, unit="ns")


@cocotb.test()
async def test_mac(dut):
    dut.clk_i.value = 0
    dut.rst_ni.value = 0
    dut.en_i.value = 0
    dut.a_i.value = 0
    dut.b_i.value = 0

    await tick(dut)
    assert int(dut.acc_o.value) == 0

    dut.rst_ni.value = 1
    expected = 0

    # Directed tests
    cases = [
        (3, 4, 1),
        (2, 5, 1),
        (-4, 3, 1),
        (-8, -2, 1),
        (127, 127, 1),
        (-128, 127, 1),
        (-128, -128, 1),
        (0, 100, 1),
        (100, 100, 0),
    ]

    # Reproducible randomized tests
    rng = random.Random(42)

    for _ in range(1000):
        cases.append((
            rng.randint(-128, 127),
            rng.randint(-128, 127),
            rng.randint(0, 1),
        ))

    for a, b, enable in cases:
        dut.a_i.value = a & 0xFF
        dut.b_i.value = b & 0xFF
        dut.en_i.value = enable

        await tick(dut)

        if enable:
            expected = (expected + a * b) & 0xFFFFFFFF

        actual = int(dut.acc_o.value) & 0xFFFFFFFF

        assert actual == expected, (
            f"a={a}, b={b}, enable={enable}, "
            f"expected={expected}, actual={actual}"
        )

    # Reset after accumulation
    dut.rst_ni.value = 0
    await Timer(5, unit="ns")

    assert int(dut.acc_o.value) == 0
