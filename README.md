# ThinkPad L480 Hackintosh (OpenCore)

OpenCore EFI folder for the **Lenovo ThinkPad L480** (i5-8250U, UHD 620), by [Numan Hayder](https://github.com/numancli).

| | Version |
|---|---|
| **macOS** | **Sequoia 15.8.5** (24H350) |
| **OpenCore** | **1.0.8** (debug build) |
| **Mac model (SMBIOS)** | MacBookPro15,2 |
| **Laptop BIOS** | R0QET69W (1.46) |

I have only run this on Sequoia. Other macOS versions are untested.

> [!IMPORTANT]
> The serial numbers, UUID and ROM in `config.plist` are **placeholders**. [Generate your own](#2-add-your-own-serials) before you boot, and never share them.

## Hardware

| Part | Model |
|---|---|
| Laptop | ThinkPad L480, type 20LS |
| CPU | Intel Core i5-8250U (Kaby Lake-R) |
| Graphics | Intel UHD Graphics 620 |
| Built-in screen | 1600x900 |
| Audio | Realtek ALC257 |
| Ethernet | Intel I219-V |
| Wi-Fi and Bluetooth | Intel Wireless 8265 |
| SSD | Toshiba XG5 NVMe |
| Touchpad and TrackPoint | Elan |

## What works

| Feature | Status |
|---|---|
| Installing and starting macOS | ✅ Works |
| External monitor | ✅ Works |
| Built-in screen | ❌ **Not usable yet.** The backlight now comes on, but the picture is black; see [Backlight](#backlight). Use an external monitor for now |
| Sound, touchpad, battery | ✅ Work |
| Wi-Fi | ✅ Works with the [HeliPort](https://github.com/OpenIntelWireless/HeliPort) app. Networks don't appear in the normal macOS Wi-Fi menu |
| Bluetooth | ❌ Drivers are included but turned off in `config.plist` |
| Closing the lid | ❌ Doesn't sleep the laptop, because `SSDT-LIDOPEN` always reports the lid as open |
| Fingerprint reader | ❌ No macOS driver |
| Microphone, Ethernet, brightness keys, sleep, camera | ❔ Set up where a driver is needed, but not fully tested |

If you test something on your L480, please open an issue with the result.

## How to use it

### 1. Download

```sh
git clone https://github.com/numancli/thinkpad-l480-hackintosh.git
```

### 2. Add your own serials

Use [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) to generate values for `MacBookPro15,2`. Put them in `EFI/OC/config.plist` under `PlatformInfo > Generic`:

| Key | Placeholder to replace |
|---|---|
| `SystemSerialNumber` | `W00000000001` |
| `MLB` (board serial) | `M0000000000000001` |
| `SystemUUID` | `00000000-0000-0000-0000-000000000000` |
| `ROM` | `112233445566` (use your Ethernet MAC address without the colons) |

Edit the file with [ProperTree](https://github.com/corpnewt/ProperTree) or another plain plist editor.

### 3. Turn off Secure Boot

Turn off Secure Boot in the BIOS. OpenCore isn't signed for it here.

### 4. Installing from USB? Change these first

This is the config for a Mac that is already installed on the internal SSD. For a USB installer, change:

| Setting | Here | For a USB installer | Why |
|---|---|---|---|
| `Misc > Security > ScanPolicy` | `17760515` | `0` | The value here shows only internal APFS drives, so **USB installers stay hidden** |
| `Misc > Boot > HideAuxiliary` | `true` | `false` | Shows recovery entries in the menu. You can also press Space there |
| `boot-args` | `-igfxblt` | `-igfxvesa` | I installed with basic graphics, which use one screen and are slow. Change it back afterwards |

Then follow the [Dortania guide](https://dortania.github.io/OpenCore-Install-Guide/) to make the USB, and use Ethernet for the install.

### 5. Copy the EFI

Copy `EFI/OC` and `EFI/BOOT` to your EFI partition. **Back that partition up first.** If you dual boot, `EFI/BOOT` may already hold another system's bootloader, so don't overwrite it without checking.

Keep a bootable USB nearby in case the new config doesn't start.

### Dual boot with Linux

I start OpenCore from GRUB. Add this to `/boot/grub/custom.cfg` and put in your EFI partition's UUID:

```
menuentry "macOS Sequoia" {
    insmod part_gpt
    insmod fat
    insmod chain
    search --no-floppy --fs-uuid --set=root YOUR-EFI-UUID
    chainloader /EFI/OC/OpenCore.efi
}
```

## What's inside

### Drivers (kexts)

| Kext | Version | For |
|---|---|---|
| Lilu | 1.7.2 | Base for other kexts |
| VirtualSMC, SMCProcessor, SMCBatteryManager | 1.3.8 | Mac hardware emulation, CPU sensors, battery |
| ECEnabler | 1.0.6 | Battery readings |
| WhateverGreen | 1.7.1 | Graphics |
| AppleALC | 1.9.8 | Sound (layout 86) |
| RestrictEvents | 1.1.6 | macOS updates on this Mac model (`revpatch=sbvmm`) |
| BrightnessKeys | 1.0.3 | Brightness keys |
| NVMeFix | 1.1.3 | NVMe SSD |
| IntelMausi | 1.0.8 | Ethernet |
| itlwm | 2.3.0 | Wi-Fi |
| USBToolBox, UTBMap | 1.2.0, custom | USB ports, mapped for this laptop |
| VoodooPS2Controller | 2.3.7 | Keyboard, touchpad, TrackPoint |
| IntelBluetoothFirmware, IntelBTPatcher | 2.4.0 | Bluetooth (turned off) |
| BlueToolFixup | 2.7.2 | Bluetooth (turned off) |

### ACPI patches

The readable sources are in [`ACPI-source`](ACPI-source).

| File | What it does |
|---|---|
| `SSDT-PLUG` | CPU power management |
| `SSDT-USBX` | USB power limits |
| `SSDT-GPRW` | Stops USB from waking the laptop straight after it sleeps |
| `SSDT-PNLF` | Prepares the built-in screen's backlight; made for the L480 |
| `SSDT-LIDOPEN` | Always reports the lid as open, because macOS read the open lid as closed |

### Backlight

When Apple's graphics driver starts, it writes a value that seems to turn this laptop's backlight off. The picture is still there, and you can see it faintly with a torch.

- `-igfxblt` makes WhateverGreen reuse the backlight values it finds at startup instead of Apple's.
- `SSDT-PNLF` puts good values there first.

**Use the two together**, and don't swap in the standard `SSDT-PNLF`, which writes the same bad value. With this fix the backlight comes on, but the built-in screen still shows only black, so there is a second problem that isn't solved yet. Expect the brightness to stay at about 80%.

## Credits

- [Acidanthera](https://github.com/acidanthera): OpenCore, Lilu, WhateverGreen, AppleALC, VirtualSMC and more
- [OpenIntelWireless](https://github.com/OpenIntelWireless): itlwm, HeliPort, IntelBluetoothFirmware
- [USBToolBox](https://github.com/USBToolBox), [ECEnabler](https://github.com/1Revenger1/ECEnabler)
- [Dortania](https://dortania.github.io): the OpenCore guides

Third-party files are unmodified and keep their own licences. macOS is not included.

This is a personal project, not affiliated with Apple or Lenovo. Use it at your own risk.
