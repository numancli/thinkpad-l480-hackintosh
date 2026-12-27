// ThinkPad L480: macOS can read the lid as closed while it is open, and then keeps the built-in screen off.
// \ILNF is the firmware's own "ignore lid" switch (same as HKEY.SILN): _LID then always reports open.
// Side effect in macOS: closing the lid no longer sleeps the machine or turns off the screen.
DefinitionBlock ("", "SSDT", 2, "L480", "LIDOPEN", 0)
{
    External (\ILNF, FieldUnitObj)
    If (_OSI ("Darwin"))
    {
        Scope (\_SB)
        {
            Device (LIDF)
            {
                Name (_HID, "LIDF0001")
                Method (_STA, 0, NotSerialized) { Return (0x0F) }
                Method (_INI, 0, NotSerialized) { \ILNF = One }
            }
        }
    }
}
