// ThinkPad L480 (Sunrise Point) backlight, for use with -igfxblt.
// WhateverGreen's -igfxblt re-uses the PWM values it finds at startup instead of Apple's 0xC0000000,
// which turns this panel's backlight off. With an external monitor connected the firmware may leave them empty,
// so put known good ones there first (same as Linux uses: 200 Hz, normal control value, 80% brightness).
DefinitionBlock ("", "SSDT", 2, "L480", "PNLF", 0x00000001)
{
    External (_SB_.PCI0.GFX0, DeviceObj)
    If (_OSI ("Darwin"))
    {
        Scope (\_SB.PCI0.GFX0)
        {
            OperationRegion (RMP3, PCI_Config, Zero, 0x14)
            Device (PNLF)
            {
                Name (_HID, EisaId ("APP0002"))
                Name (_CID, "backlight")
                Name (_UID, 0x10)
                Name (_STA, 0x0B)
                Field (^RMP3, AnyAcc, NoLock, Preserve) { Offset (0x10), BAR1, 32 }
                OperationRegion (RMB1, SystemMemory, (BAR1 & 0xFFFFFFF0) + 0xC8250, 0x08)
                Field (RMB1, DWordAcc, Lock, Preserve) { CTL1, 32, CTL2, 32 }
                Method (_INI, 0, NotSerialized)
                {
                    CTL2 = 0x1D4C1770
                    CTL1 = 0x80000000
                }
            }
        }
    }
}
