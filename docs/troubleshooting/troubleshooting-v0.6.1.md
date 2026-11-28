# Troubleshooting — v0.6.1

[Português](troubleshooting-v0.6.1.pt.md)

This document records Android game execution and XFCE integration issues encountered in LinuDex v0.6.1 on the Galaxy S10+ SM-G975F (Exynos 9820/Mali-G76), Android 12 and Samsung DeX. Results apply to the specific device and software builds tested. See [Software Setup](../software.md) and [Benchmarks](../benchmarks.md) for configurations and measurements.

## Issue index

- [Android launchers could not resolve intents from package names alone](#android-launchers-could-not-resolve-intents-from-package-names-alone)
- [Lovers could not be launched directly through the game Activity](#lovers-could-not-be-launched-directly-through-the-game-activity)
- [Lovers performed poorly with Gladio](#lovers-performed-poorly-with-gladio)
- [Lovers showed severe rendering corruption with DXVK](#lovers-showed-severe-rendering-corruption-with-dxvk)
- [Breath of the Wild remained too slow for comfortable play](#breath-of-the-wild-remained-too-slow-for-comfortable-play)
- [Link's Awakening LASRecomp Beta 6.1 failed on Android 12](#links-awakening-lasrecomp-beta-61-failed-on-android-12)
- [Game Booster could not be accessed for testing](#game-booster-could-not-be-accessed-for-testing)

---

## Android launchers could not resolve intents from package names alone

### Symptoms

Launching Android game applications from Debian/XFCE using only the Android package name produced `unable to resolve Intent`. An XFCE menu icon alone did not guarantee that the correct Android Activity could be started.

### Diagnosis

The APK's externally launchable Activity needed to be identified, commonly by its `android.intent.action.MAIN` and `android.intent.category.LAUNCHER` attributes. Debian uses the TermuxAm bridge at `/data/data/com.termux/files/usr/bin/am`; the games themselves do not run in Debian's X11 session.

### Validated fix

Use an explicit `package/Activity` component in each helper. Locally validated launchers include:

```bash
/data/data/com.termux/files/usr/bin/am start --user 0 -n com.dalmac.untitledgooseport/.UnityPlayerActivity
/data/data/com.termux/files/usr/bin/am start --user 0 -n com.botwrecomp.android/com.botwrecompandroid.BOTWRecompAndroidActivity
```

These commands apply to the APK versions tested; confirm the component after updates. `--user 0` selects Android's primary user and does not grant root.

### Validation

Whisker Menu entries opened the corresponding Android/DeX apps. The existing Stardew Valley Cinderbox launcher was preserved rather than duplicated. Games continue to run outside Debian/X11.

### Status

**Resolved for tested applications.** Future APK Activity changes may require launcher updates.

---

## Lovers could not be launched directly through the game Activity

### Symptoms

The XFCE icon could not directly launch the Windows executable for **Lovers in a Dangerous Spacetime** through Winlator. Treating the game-display screen as an externally callable Activity did not result in a working direct launcher.

### Diagnosis

In Winlator 11.2, the game's display Activity was not exported for launching by other Android applications. Winlator's main frontend could be started externally, but doing so was not equivalent to launching the Windows game directly.

### Validated workaround

The `linudex-lovers` helper starts `com.winlator/.MainActivity` using TermuxAm. In Winlator, select **Lovers** under **Shortcuts**; this launches the game without navigating through the Windows container desktop.

### Validation

The XFCE → Winlator → Shortcuts → Lovers flow worked repeatedly in the tested environment.

### Status

**Workaround validated.** Fully direct launching from XFCE was not implemented.

---

## Lovers performed poorly with Gladio

### Symptoms

The experimental **WineD3D + Gladio** configuration in Winlator produced approximately **9 FPS**, with corrupted text rendering on the tested device.

### Diagnosis

This combination did not provide acceptable speed or rendering for the game. The test did not isolate a single cause for low FPS or visual defects.

### Validated workaround

Reject Gladio for this title and keep the working configuration: **Vortek** graphics, **WineD3D** Direct3D, **VirGL** OpenGL, **Box64 Performance**, **1280×720**, VSync disabled, and a **30 FPS cap**.

### Validation

The selected configuration remained playable at approximately **26–30 FPS** in observed scenes, with working controller/co-op support and no noticeable freezes.

### Status

**Gladio alternative rejected; WineD3D/Vortek profile retained.** No Gladio-specific fix was validated.

---

## Lovers showed severe rendering corruption with DXVK

### Symptoms

Switching Direct3D from WineD3D to **DXVK** while retaining the experimental Winlator profile let the game launch, but colors, textures and objects flashed and overlapped aggressively. Gameplay was impractical despite roughly **30–35 FPS** being reported.

### Diagnosis

The incompatibility was observed in the device's **DXVK + VirGL** graphics path. The precise underlying cause was not isolated. Higher FPS did not represent an improvement because severe corruption made the game unusable.

### Validated workaround

Revert the Direct3D selection to **WineD3D**, keeping Vortek graphics, VirGL OpenGL, Box64 Performance, 1280×720, VSync disabled and the 30 FPS cap. Do not recommend DXVK for this game on the tested profile.

### Validation

The DXVK run was aborted after approximately one minute because of the rendering defects. With WineD3D restored, Lovers rendered correctly and ran stably in the reported tests.

### Status

**DXVK corruption unresolved; reverting to WineD3D validated.**

---

## Breath of the Wild remained too slow for comfortable play

### Symptoms

The Android build of **The Legend of Zelda: Breath of the Wild** through BOTWRecompAndroid launched but remained slow. The tested v0.5.3-beta build delivered roughly **8–13 FPS** in the open world (about 11 FPS typical) and approximately **16 FPS** inside shrines. An earlier build ran at around 5–10 FPS in the open world.

### Diagnosis

Logs showed Mali Vulkan 1.1.177, texture decompression on the CPU, shader work during gameplay and data copies along the graphics-memory path. These observations did not prove a single root cause. Temperature and available-memory readings did not establish overheating or insufficient RAM as the main bottleneck.

### Adopted approach

Test lower internal resolution, thread-switching and file-backed shared-memory settings. No sufficient improvement resulted: switching thread behavior yielded approximately 10 versus 11 FPS, and disabling file-backed shared memory brought no meaningful benefit. Keep the XFCE game entry marked **experimental**, without claiming comfortable playability.

### Validation

The game loaded and ran open-world and shrine scenes, but FPS remained below the target for comfortable gameplay.

### Status

**Unresolved; experimental game.** Global Android tuning did not fix its performance.

---

## Link's Awakening LASRecomp Beta 6.1 failed on Android 12

### Symptoms

The official **LASRecomp Beta 6.1** for *The Legend of Zelda: Link's Awakening* exited during Android 12 application initialization:

```text
java.lang.NoSuchMethodError: InputStream.readAllBytes()
LASRecompActivity.unpackBuilder
```

### Diagnosis

The Java call to `InputStream.readAllBytes()` was unavailable in the tested Android 12 runtime. The failure happened during application startup and was not evidence of a graphics-driver defect. An earlier Beta 4 ran with soulexit PanVK, but that result cannot validate Beta 6.1.

### Adopted approach

Do not include Beta 6.1 as a working v0.6.1 game, and do not attribute this Java exception to Vulkan. No compatible replacement APK was validated for the final four-game selection.

### Validation

The startup exception was identified; the Beta 6.1 build did not reach gameplay testing on this device.

### Status

**Incompatibility unresolved in tested Beta 6.1; excluded from the final selection.**

---

## Game Booster could not be accessed for testing

### Symptoms

Game Booster was enabled in the Game Hub/Game Plugins context, but its interface could not be opened to perform the intended optimization tests.

### Diagnosis

No controlled before/after benchmarks were collected with Game Booster running. Therefore, no FPS improvement could be attributed to it.

### Adopted approach

Do not change global power policies, clock rates, thermal limits or memory management without supporting evidence. Preserve the specific working game profiles instead.

### Validation

The approved games were tested without evidence of any Game Booster-induced uplift; observed outcomes are in [Benchmarks](../benchmarks.md).

### Status

**Feature not validated.** No measured performance benefit was attributed to it.
