<p align="center">
  <img alt="Easy Mount EFI" src="https://i.ibb.co/S7Dyj4x4/Easy-Mount-EFI.png" width="250">
</p>
<h2 align="center">Easy Mount EFI</h2>

<p align="center">

<img src="https://img.shields.io/github/stars/Mirone/Easy-Mount-EFI?style=flat&label=Stars&color=64748b" />
<img src="https://img.shields.io/github/downloads/Mirone/Easy-Mount-EFI/total?style=flat&label=Downloads&color=64748b" />
<img src="https://img.shields.io/github/v/release/Mirone/Easy-Mount-EFI?style=flat&label=Version&color=64748b" />

</p>

**Easy Mount EFI**  is a lightweight and efficient App Agent developed with AppleScriptObjc to quickly and safely mount and unmount EFI partitions on macOS.

## Features

-   One-click quick mounting of EFI partitions
    
-   Simple and clean interface (App Agent)
    
-   Optional auto-start on system login
    
-   Low resource usage
    
-   Automatically detects all available EFI partitions
    
-   Mounts and unmounts partitions with administrative privileges
    
-   Detects installed bootloaders (OpenCore or Clover)
    
-   Displays detailed information about the selected EFI partition
    
-   "Launch at Login" support via LaunchAgent
    

## Security

The application does not make any permanent changes to the system. Unmounting is performed safely using native macOS commands. The system will prompt for authentication when required.

## Requirements

-   macOS 10.13 or later
    
-   Xcode 16.4
    

## Launch at Login

The "Launch at Login" option copies the  `LaunchAgent`  from the app bundle to:

`/Library/LaunchAgents/com.Mirone.EasyMountEFI.plist`

You can remove it manually or via the app's menu.
