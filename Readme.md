
# HaikuDVR

HaikuDVR is a native GUI digital video recorder application and background scheduling service designed explicitly for Haiku.

⚠️ **Hardware Requirement:** This software strictly requires an active **SiliconDust HDHomeRun Network Tuner** connected to your local network to scan channels and record video streams.

The project is split into a lightweight, headless background recorder daemon and an intuitive graphical desktop frontend packed with advanced diagnostic instrumentation.

## Key Architecture Highlights

* **Dual-Layer Guide Parsing Engine** – Leverages a unified local hardware parser (`lineup.json`) for absolute 100% accurate HD/SD stream filtering, seamlessly combined with SiliconDust's cloud EPG API for deep, look-ahead program scheduling lineups.
* **Asynchronous Vector Icon Cache** – Automatically downloads station logos on an isolated background serial thread queue. Images are cached in-memory and rendered at 60 FPS using high-quality bilinear blending.
* **Real-Time Bandwidth Instrumentation** – Features a non-blocking `libcurl` transfer info callback that calculates and prints live file download size metrics right to your dashboard status panel as streams write to disk.
* **Proactive Storage Protection** – An automated background disk monitor queries Haiku Storage Kit partition volumes every 5 seconds, flashing high-visibility warnings if storage space drops below 5GB.
* **SQLITE Database** – XML data is downloaded and stored in a SQL database for easy management and less CPU hits for larger XML guides.  Intelligently rebuilds the database every 3 days to keep guide data up-to-date.
* **DLNA Server Built In** – The DVR_Server provides its own DLNA server that points to the recordings folder.  The DLNA server intelligently will update the IP if the IP changes or is down.



## Licensing & Intellectual Property

* **HaikuDVR Application & Service** – Released under the permissive **MIT License**. You are free to modify, distribute, and utilize the source code for personal or commercial application suites.
* **HDHomeRun Interface Layer (`libhdhomerun`)** – This project dynamically links against SiliconDust's official device interface library, which is governed under the **GNU Lesser General Public License (LGPL v2.1)**. 

*Disclaimer: HaikuDVR is a third-party open-source application and is not officially affiliated with or endorsed by Silicondust.*


## System Compatibility

* **Operating System Baseline** – This software was built and verified exclusively on **Haiku Beta x86_64 hrev59783**. Compatibility with older revisions or nightly builds is not guaranteed.



## Installation & Build Requirements

Ensure your Haiku system has the required development libraries:
- libcurl_devel nlohmann_json sqlite_devel 

mpv or vlc recommended for watching videos or [hTV](https://github.com/ablyssx74/hTV/releases) if you have [nebula](https://github.com/X547/nvidia-haiku) ( nividia driver installed for GPU acceleration )

A reboot is required for the backend service worker to register with the Haiku Launcher Roster.

To build.
```
make release
```

## Vitruvian

Install it with Ablyss Package Manager, which also installs [hTV](https://github.com/ablyssx74/hTV), the player
HaikuDVR uses there. By hand: install hTV's `-vitruvian` package first, then the `.deb` from the newest
`-vitruvian` release here with `sudo apt install ./haikudvr_<version>_amd64.deb`. The package installs only on the
`vos` version it was built on.

To build it (needs `libcurl4-openssl-dev libsqlite3-dev nlohmann-json3-dev`):
```
make -f Makefile.vitruvian
./package-vitruvian.sh
```

Vitruvian has no launch daemon for programs, so HaikuDVR starts `dvr_server` itself and links it into
`~/config/settings/boot/launch`, so that recordings are made after a restart without HaikuDVR being opened. The
built-in update check is off there: Ablyss Package Manager does the updating.

### Screenshots
<img align="left"  width="920" height="580" alt="Image" src="https://github.com/user-attachments/assets/91de19fa-97ae-4ddd-ac1c-ab86b4138549" />
