DefinitionBlock ("", "SSDT", 2, "L480", "GPRW", 0x00000000)
{
    External (\XPRW, MethodObj)
    Method (\GPRW, 2, NotSerialized)
    {
        If (_OSI ("Darwin"))
        {
            If ((Arg0 == 0x6D)) { Return (Package (0x02) { 0x6D, Zero }) }
        }
        Return (\XPRW (Arg0, Arg1))
    }
}
