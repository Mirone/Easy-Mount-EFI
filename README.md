<p align="center">
  <img alt="Easy Mount EFI" src="https://i.ibb.co/S7Dyj4x4/Easy-Mount-EFI.png" width="250">
</p>
<h2 align="center">Easy Mount EFI</h2>

<p align="center">

<img src="https://img.shields.io/github/stars/Mirone/Easy-Mount-EFI?style=flat&label=Stars&color=64748b" />
<img src="https://img.shields.io/github/downloads/Mirone/Easy-Mount-EFI/total?style=flat&label=Downloads&color=64748b" />
<img src="https://img.shields.io/github/v/release/Mirone/Easy-Mount-EFI?style=flat&label=Version&color=64748b" />

</p>

**English** | [Português (Brasil)](README.pt-BR.md)

**A small menu bar app to mount, unmount, back up and eject EFI partitions on macOS.**

Easy Mount EFI lives in your menu bar and lists the EFI partition of every physical disk connected to your Mac. One click mounts it so you can edit your OpenCore or Clover configuration; another click unmounts it. It was made with Hackintosh users in mind, but it also works on real Macs, including Apple Silicon.


## Highlights

- Mount and unmount the EFI partition of any internal or external disk with one switch.
- See which disk you booted from and which bootloader it uses (OpenCore with its version, Clover or Apple iBoot).
- Back up the whole `EFI` folder to a ZIP in one click, before you change anything.
- Eject external disks safely. The disk you booted from and internal disks can never be ejected.
- Right-click a disk in Finder to mount or unmount its EFI partition.
- Optional privileged helper: no administrator password prompt on every operation.
- Flags partitions that end up mounted read-only, and keeps the list in sync when disks are connected, removed or mounted from outside the app.
- Automatic updates, signed and delivered through GitHub Releases.
- Available in English, Portuguese (Brazil), Spanish, Russian and Simplified Chinese, with an in-app language picker.

## Requirements

- macOS 14 Sonoma or later.
- Intel (Hackintosh or real Mac) or Apple Silicon.
- An administrator account. Mounting and ejecting need administrator rights; see [How the app gets administrator rights](#how-the-app-gets-administrator-rights).

## Installation

1. Download the latest version from the [Releases page](https://github.com/Mirone/Easy-Mount-EFI/releases/latest).
2. Move **Easy Mount EFI** to the **Applications** folder. This matters if you want to use the privileged helper.
3. Open it. A new icon appears in the menu bar.
4. Optional: enable the Finder extension (see [Finder menu](#5-finder-menu)).
5. Optional: pick your language in **Settings > Preferences > Language**, and turn on the privileged helper in **Settings > Security**.

The app updates itself. You can choose when it checks in **Settings > Preferences > Updates**.

## The screens, one by one

### 1. Menu bar icon

Easy Mount EFI lives in the menu bar. Click the icon to open the main window and click it again, or click anywhere else, to close it. When an update is available, a small colored mark appears on the icon.

### 2. Main window

|<img alt="Main Window" src="PrtSc/Main.png" width=283>|
|:----------|
| **Fig. 1**. *Main Window* |

The main window has a header, the list of EFI partitions and a footer with three buttons.

The list updates by itself. Connect or remove a disk, or mount a partition from Terminal or Disk Utility, and the list follows. Disk images are ignored. Partitions are sorted with the boot disk first, then internal disks, then external ones.

**Each partition is a card:**

| Element | What it shows |
|---|---|
| Disk name | The name of the disk that holds the EFI partition. |
| **Boot Disk** and bootloader | Appears on the partition you booted from, together with the bootloader in use: OpenCore (with its version), Clover or Apple iBoot. |
| **Read-only** | An orange tag, shown while the partition is mounted read-only. See [Read-only mounts](#read-only-mounts). |
| Second line | The partition identifier (for example `disk4s1`), whether the disk is internal or external, the file system and the size. |
|  Backup button | Visible while the partition is mounted. Backs up the `EFI` folder to a ZIP. |
| Folder button | Visible while the partition is mounted. Opens the volume in Finder. |
| Eject button | Visible only for external disks that you did not boot from. Ejects the whole physical disk. |
| Switch | Mounts or unmounts the partition. A spinner replaces it while the operation runs, and the label says **Mount** or **Unmount**. |
| **SYSTEM** | Replaces the switch on partitions that cannot be mounted, such as the system partition of an Apple Silicon Mac. |

**When there is no EFI partition** the window shows **No EFI partitions** and asks you to connect a physical disk with an EFI partition.

**Footer buttons**, from left to right: **App Info** (the i button), **Settings** (the gear) and **Quit**.

### What happens when you flip the switch

**Mount**

1. The app asks macOS for administrator rights (or uses the helper, if you enabled it).
2. It mounts the partition read-write. If that fails, it tries read-only and shows the **Read-only** tag.
3. If **Open mounted EFI in Finder** is on, the volume opens in Finder.
4. If notifications are on, you get a message when it finishes.

**Unmount**

Right after a partition is mounted, Spotlight starts indexing it and can refuse the unmount for a few seconds. The app waits and retries by itself for about 8 seconds, and only gives up with a clear message if Spotlight is still holding the volume. If another app is using a file on the partition, the app reports it instead of waiting.

### Backup

The archive button creates a ZIP of the `EFI` folder named like `EFI_09122026_21-14-05.zip` (day, month, year, then time). If you set a **default backup folder**, the file goes there, and a name that already exists gets `_2`, `_3` and so on instead of being overwritten. Otherwise a save dialog asks where to put it. The ZIP is built in a temporary location and only replaces the destination when it is complete, so a failed backup never destroys an older one. When it finishes, the file is revealed in Finder.

### Eject

The eject button ejects the **entire physical disk** and every volume on it, so the app asks for confirmation first (you can turn that off in Preferences). It is only offered for external disks. The disk you booted from and internal disks cannot be ejected. After the command, the app checks that the disk really went away and tells you if it is still connected, for example because another app is using it.

### 3. App Info

|<img alt="Information Window" src="PrtSc/Information.png" width=283>|
|:----------|
| **Fig. 2**. *Information Window* |

Opened with the **i** button. It has three tabs.

- **My Mac:** an animated Mac icon, the model name with the macOS version and build, and a table with Model, Processor, GPU, Memory, Startup Disk and Bootloader. Handy when you ask for help on a forum.
- **Update:** the installed and the latest version, the update status, a **What’s New** list with the release date, and the buttons for the current step (**Check Now**, **Update Now**, **Remind Me Later**, **View Release Notes**, **Restart and Install**, **Retry**). While downloading, it shows the progress. Updates are verified with a cryptographic signature before they are installed.
- **Donate:** a PayPal QR code if you want to support the project, plus the GitHub link and the copyright.

### 4. Settings

Opened with the gear button. It has two tabs, **Preferences** and **Security**, and a back arrow to return to the main window.

### Preferences

|<img alt="Preferences Window" src="PrtSc/Settings_01.png" width=283>|
|:----------|
| **Fig. 3**. *Preferences Window* |


| Section | Option | What it does |
|---|---|---|
| General | **Launch at Login** | Opens the app when you log in. macOS may ask you to approve it in System Settings; the app offers a button that opens the right page. |
| General | **Show operation notifications** | Notifies you when a mount, unmount or backup finishes. Off by default. Errors are always shown in the window. |
| Language | **Language** | System default, English, Português (Brasil), Español, Русский or 简体中文. The app offers to restart to apply the change. |
| EFI Behavior | **Open mounted EFI in Finder** | Opens the volume right after mounting. On by default. |
| EFI Behavior | **Unmount EFI when quitting** | Unmounts the partitions this app mounted before it quits. Partitions you mounted by other means are left alone. Off by default. |
| EFI Behavior | **Confirm before quitting with mounted EFI** | Warns you when EFI partitions are still mounted. On by default. |
| EFI Behavior | **Confirm before ejecting a disk** | Asks before ejecting the entire physical disk. On by default. |
| Updates | **Check for updates** | Manually, At launch or Every 24 hours (the default). |
| Updates | **Check when opening the Update screen** | Looks for a new version as soon as the Update tab opens. On by default. |
| Backup | **Default backup folder** | Choose a folder (the app remembers it) or clear it to be asked every time. |

### Security

|<img alt="Security Window" src="PrtSc/Settings_02.png" width=283>|
|:----------|
| **Fig. 4**. *Security Window* |

This tab explains and controls how the app gets administrator rights. Details are in the next section.

- **Privileged helper:** a switch to enable the helper, a status line (active, waiting for approval, not installed) and a button that opens System Settings. If the last attempt to use the helper failed, the reason is shown and the app falls back to the macOS password dialog. If the app is not in the Applications folder, a warning tells you to move it.
- **Saved administrator credential:** a switch to remember your administrator password in the login Keychain. It opens a form where you enter the user name and password, tick that you understand the trade-off, and press **Validate and Save**. The password is checked with macOS before it is stored.
- **How administrator access works:** four short cards that summarize the rules below.

### 5. Finder menu

Easy Mount EFI includes a Finder extension. Right-click a volume, a folder, or a disk in the Finder sidebar, and if that disk has an EFI partition you will see **Mount EFI Partition** or **Unmount EFI Partition**, depending on its current state. The action is carried out by the app.

The extension must be enabled in System Settings (look for Finder under Extensions; the exact path depends on your macOS version). Requests that reach the app from anything other than its own extension, for example a link using the `easymountefi://` scheme, always ask for your confirmation first.

## How the app gets administrator rights

Mounting, unmounting and ejecting need administrator rights. Browsing disks and making backups do not. There are three ways to provide them, and you choose.

| Method | How it works | Trade-off |
|---|---|---|
| **macOS password dialog** (default) | macOS shows its own authentication dialog. The grant is reused for the next operations, and macOS expires it after about 5 minutes. | Nothing is stored. You type the password again after the grant expires. |
| **Privileged helper** (optional) | A small background service registered through macOS. It is approved once in System Settings > General > Login Items, and from then on no password is needed. | It runs with elevated rights, so it is deliberately tiny. See the limits below. |
| **Saved password** (optional) | Your administrator password is kept in your login Keychain and used only for protected disk operations. Ignored while the helper is active. | Convenient but less secure than the other two. Turning it off deletes the saved password. |

**What the helper can do, and nothing else:**

- Mount an EFI partition (read-write or read-only) and unmount it.
- Eject an external disk that is not the one you booted from.
- It does not run arbitrary commands. The app sends only an operation and a disk identifier, and the helper checks the target again by itself: partitions must be EFI partitions, and disks must be whole, external and not the startup disk.
- It accepts connections only from this app (its code signature is verified on both sides) and exits on its own after about 45 seconds of inactivity.

## Built-in safety rules

- The disk you booted from and internal disks cannot be ejected.
- Eject always applies to the whole disk, so it asks for confirmation by default.
- Unmount on quit only touches partitions this app mounted.
- Backups are written to a temporary file first and never overwrite an older backup if something fails.
- The only network use is the update check, from GitHub Releases, and updates are signed.

## Read-only mounts

If a partition cannot be mounted read-write, the app mounts it read-only so you can still read and back it up. It shows the orange **Read-only** tag on the card and, if notifications are on, a message. You will not be able to save changes to the `config.plist` while it stays like this. A read-only mount can mean the file system needs repair; running First Aid in Disk Utility on the partition is a reasonable first step.

## Languages

English, Portuguese (Brazil), Spanish, Russian and Simplified Chinese. Choose one in **Settings > Preferences > Language**, or leave **System default**. The app restarts to apply the change. The Finder menu follows the language of macOS and not this setting.

## Troubleshooting

- **“Spotlight is still indexing this volume”:** wait a few seconds and try again.
- **The unmount fails and names another app:** close the apps or Finder windows that are using files on the EFI partition.
- **The Finder menu does not appear:** enable the Finder extension in System Settings. It only shows for disks that have an EFI partition.
- **A partition is missing from the list:** only physical disks with an EFI partition are listed. Disk images are ignored, and system partitions that cannot be mounted show **SYSTEM**.
- **The password is asked again after a few minutes:** macOS expires the authorization after about 5 minutes. Use the privileged helper to avoid this.
- **The helper stops working after moving or updating the app:** turn it off and on again in **Settings > Security**, and keep the app in the Applications folder.
- **Wrong language:** change it in **Settings > Preferences > Language**.

## Support the project

If the app saves you time, there is a PayPal QR code in **App Info > Donate**. Thank you!

Copyright © 2026 Mirone. All rights reserved.


