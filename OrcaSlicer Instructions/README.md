# OrcaSlicer on an older Chromebook

How to install, fix and update OrcaSlicer using ChromeOS's built-in Linux environment.

This setup worked on an Intel/AMD Chromebook running Debian 12 with about 6.4 GB of RAM available to Linux. It was used with OrcaSlicer 2.5.4 and 2.5.5 and a Bambu Lab A1 profile.

**The short version:** use the Flatpak, not the AppImage, and force OrcaSlicer to run through X11. The X11 setting is what got it working.

## Install

### 1. Turn on Linux

Go to **Settings → About ChromeOS → Developers → Linux development environment → Set up**. Give it at least 15 GB of disk if you can.

If the option is missing, the Chromebook is either too old or managed by a school or employer that blocks it.

### 2. Install Flatpak

Open the **Terminal** app, choose **Penguin**, and run:

```bash
sudo apt update && sudo apt install -y flatpak
```

### 3. Add Flathub

OrcaSlicer gets its supporting files from here.

```bash
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

### 4. Download OrcaSlicer

Check the [releases page](https://github.com/OrcaSlicer/OrcaSlicer/releases) for the latest version number. Change `2.5.5` below if there's a newer one, then run both lines together:

```bash
VERSION=2.5.5
wget -P ~ "https://github.com/OrcaSlicer/OrcaSlicer/releases/download/v${VERSION}/OrcaSlicer-Linux-flatpak_V${VERSION}_$(uname -m).flatpak"
```

`$(uname -m)` picks the right file for your processor: `x86_64` for Intel/AMD, `aarch64` for ARM.

### 5. Install it

```bash
flatpak install --user ~/OrcaSlicer-Linux-flatpak_V*.flatpak
```

### 6. Force X11

Without this, OrcaSlicer didn't work properly on this Chromebook. You only need to run it once.

```bash
flatpak override --user --nosocket=wayland --socket=x11 --env=GDK_BACKEND=x11 com.orcaslicer.OrcaSlicer
```

### 7. Run it

```bash
flatpak run com.orcaslicer.OrcaSlicer
```

You may see these messages. They're warnings, not a crash. They mean the 3D view isn't using the graphics chip, so big models may be slow to rotate.

```text
MESA-EGL: warning: DRI3 error: Could not get DRI3 device
MESA-EGL: warning: Ensure your X server supports DRI3 to get accelerated rendering
```

To add OrcaSlicer to the launcher, right-click **Terminal**, choose **Shut down Linux**, then open Terminal again.

### 8. Delete the installer

```bash
rm ~/OrcaSlicer-Linux-flatpak_V*.flatpak
```

## Update

Your profiles, settings and the X11 fix carry over. Save your project and close OrcaSlicer first.

**1. Download the new version.** Change the version number to the one on the [releases page](https://github.com/OrcaSlicer/OrcaSlicer/releases), then run both lines together:

```bash
VERSION=2.5.5
wget -P ~ "https://github.com/OrcaSlicer/OrcaSlicer/releases/download/v${VERSION}/OrcaSlicer-Linux-flatpak_V${VERSION}_$(uname -m).flatpak"
```

If you get a 404 error, check the version number. If it's right, the file name may have changed, so download the Linux Flatpak from the releases page instead.

**2. Install it over the old version:**

```bash
flatpak install --user --reinstall ~/OrcaSlicer-Linux-flatpak_V*.flatpak
```

**3. Check the version:**

```bash
flatpak info com.orcaslicer.OrcaSlicer
```

**4. Open it:**

```bash
flatpak run com.orcaslicer.OrcaSlicer
```

**5. Once it works, delete the installer:**

```bash
rm ~/OrcaSlicer-Linux-flatpak_V*.flatpak
```

Slice your project again after updating, and check the printer, filament, plate type and supports before you print.

## Troubleshooting

**It won't open, or the 3D view is blank.** Run the X11 command from step 6 again. If that doesn't help, try software rendering:

```bash
flatpak run --env=LIBGL_ALWAYS_SOFTWARE=1 com.orcaslicer.OrcaSlicer
```

If that works, make it permanent:

```bash
flatpak override --user --env=LIBGL_ALWAYS_SOFTWARE=1 com.orcaslicer.OrcaSlicer
```

**It still fails.** Save the output to a file so you can look up the error or share it:

```bash
flatpak run com.orcaslicer.OrcaSlicer 2>&1 | tee ~/orca.log
```

**It can't find your STL files.** In the Files app, move them into **Linux files**. If OrcaSlicer still can't see them, run:

```bash
flatpak override --user --filesystem=home com.orcaslicer.OrcaSlicer
```

**`flatpack: command not found`.** It's spelled `flatpak`, with no "c".

**Why not the AppImage?** It's built on Ubuntu 24.04 and will probably fail with a `GLIBC` error on Debian 12 or older. To see your version, run:

```bash
cat /etc/debian_version
```

## Get a print to a Bambu Lab A1

A microSD card is the simplest route from a Chromebook.

1. In **Prepare**, make sure the plate type matches the plate on the printer. A gold, rough plate is **Textured PEI**.
2. Slice the plate.
3. Click the arrow next to **Print plate** and choose **Export plate sliced file**.
4. In the Files app, find the file under **Linux files** and copy it to the microSD card.
5. Put the card in the printer and start the print from its screen.

## Uninstall

This deletes OrcaSlicer and your saved profiles. To keep the profiles, leave out `--delete-data`.

```bash
flatpak uninstall --user --delete-data com.orcaslicer.OrcaSlicer
```

Then remove the supporting files nothing else uses:

```bash
flatpak uninstall --user --unused
```
