# HaikuDVR 1.0.54

## New
- **A newer version is offered in a window.** A few seconds after HaikuDVR opens, when the VERSION file on GitHub is newer, a window shows what changed (the newest section of the release's notes on GitHub) in a box, with a Show on GitHub button, and asks whether to download. It downloads the package for this system with its progress, shows its SHA-256 next to the one GitHub gives, and installs it with pkgman only when you tell it to. Afterwards it offers to restart HaikuDVR; `dvr_server` keeps running, so a recording is not cut (it runs the old version until it is next started). The notification stays as the fallback. This works for updates from this version on: an installed 1.0.53 still announces a newer version with a notification.

## Fixed
- **The update check compares versions with three digits in each place.** A last number of 100 or more is no longer mistaken for the next middle number.

## Packages
- `HaikuDVR-1.0.54-1-x86_64.hpkg` for 64-bit Haiku and RenkuOS. Built on Haiku hrev60531; every symbol that HaikuDVR, dvr_server and HaikuDVRUpdateHelper ask for (apart from SQLite, which comes from its own package) is also found in the libraries of RenkuOS (hrev60072). Built and checked, not run.
- `HaikuDVR-1.0.54-1-x86_gcc2.hpkg` for 32-bit Haiku (gcc 2 / hybrid). Built and checked, not run.

## Install
Install `HaikuDVR-1.0.54-1-x86_64.hpkg` on 64-bit Haiku, or `HaikuDVR-1.0.54-1-x86_gcc2.hpkg` on 32-bit Haiku, for the whole system.
