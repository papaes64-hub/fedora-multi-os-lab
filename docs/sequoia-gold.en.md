# Golden Zoo · Freedom of choice

[Русский](sequoia-gold.ru.md) · [Project](../README.md) · December 25, 2026

One Intel N95 served several roles. Fedora 45 with Xfce handled daily work, ChromeOS Brunch R154 provided Android apps, and Sequoia handled documents. Windows 11 lived on an external SSD. Brunch booted separately. We did not run all systems concurrently.

## Choosing the display mode

With the Xfce/X11 compositor temporarily off, the operator opened Word from OneDrive, kept a 720p YouTube video playing and continued chatting. The wallpaper survived entering and leaving full screen at **1280 × 800, 60 Hz**. For daily use we chose **1280 × 720, 60 Hz** to fill a 16:9 display. The operator reported good responsiveness. We did not complete an extended workload test at 720p.

Host hardware included four physical cores, 32 GiB RAM and a 2 TB SSD. QEMU 11.1.3 with KVM assigned **3 vCPUs** and 24 GiB to the guest. The Linux scheduler could run QEMU threads on all four cores via `taskset -c 0-3` on this machine. Check `lscpu -e` and your allowed CPU mask before using those IDs elsewhere.

Selected QEMU arguments for comparison with an existing setup. Replace matching arguments to avoid duplicate devices.

```bash
-m 24576 -smp 3,cores=3,sockets=1 \
-vga std -global VGA.xres=1280 -global VGA.yres=720 \
-global VGA.refresh_rate=60000 -display gtk,zoom-to-fit=on \
-audiodev pipewire,id=sound -device virtio-sound-pci,audiodev=sound
```

For 1280 × 800 change only `VGA.yres=720` to `VGA.yres=800`. Check the negotiated mode inside the guest with `system_profiler SPDisplaysDataType`. Display refresh rate does not measure application frame rate.

## Field observations

| Trial | Outcome |
| --- | --- |
| KDE/Wayland to Xfce/X11 | Two 10-second samples with chat open showed median system memory use of 3.82 and 2.90 GiB respectively. Both desktop and session type changed. |
| 18 GiB, 3 vCPUs | Video full-screen transitions sometimes stalled for about 30 seconds. Guest swap and compression were zero after the stall. Memory exhaustion remains unproven. |
| 18 GiB, 4 vCPUs | The Dock failed to appear on one boot. |
| GTK OpenGL and VMware SVGA, tested separately | Black wallpaper recurred. With SVGA, opening Safari with YouTube was enough. |
| Realtek RTL8821CE Wi-Fi | On Fedora without a VPN, Gambler reported 103 ms and then 40 ms with Wi-Fi power saving temporarily disabled. This separate observation did not control for network routing. |

## Repeat the comparison

1. Back up the powered-off VM and boot settings locally. Use an isolated copy and disposable documents. Cloud changes may persist even with temporary disks.
2. Try your normal Xfce session first. If compositing was enabled, repeat with the [wrapper](../scripts/xfce-session.sh). From the repository root run `bash scripts/xfce-session.sh xfconf-query -c xfwm4 -p /general/use_compositing` and expect `false`. Replace the command after the script name with your own foreground launcher. Run only one instance at a time.
3. Use the same video and document. Compare pointer lag, audio interruptions and wallpaper recovery. After exit check the original value with `xfconf-query -c xfwm4 -p /general/use_compositing`. After a forced termination, restore a previously enabled compositor with `xfconf-query -c xfwm4 -p /general/use_compositing -s true`.

WindowServer logged `Unsupported sw composite destination` and QEMU logged `overrun write`. We could not establish causation. Metal acceleration was unconfirmed. Selecting the boot volume sometimes required manual intervention.

[Apple’s Sequoia license](https://www.apple.com/legal/sla/docs/macOSSequoia.pdf) restricts use to Apple-branded computers. This is a field report from an N95. Observe applicable license terms in your own tests. [Publication safety](../SECURITY.md).
