# Ren'Py Extractor Tool (rpa2rpy)

An automated tool designed to extract `.rpa` game archives and recursively decompile compiled `.rpyc` scripts into readable `.rpy` source code. 

This utility is perfect for automating routine tasks during modding, translating, or analyzing visual novels built on the Ren'Py engine.

## Features
* **Full Automation:** The utility checks the environment and automatically installs the required libraries.
* **Always Up-to-Date Decompiler:** On its first run, it automatically fetches the latest version of `unrpyc` directly from the official GitHub repository.
* **Deep Scanning:** Recursively processes all subdirectories (scripts, GUI, system files).
* **Clean Results:** Automatically cleans up temporary `.rpyc` files, leaving you only with ready-to-use `.rpy` scripts and game assets.

## System Requirements
1. **Windows** (Windows 10 and 11 are supported).
2. **Python 3.x** installed on your system.
   * *Important:* Make sure to check the **"Add python.exe to PATH"** checkbox during Python installation.

## Quick Start Guide

### 1. Repository Setup
Clone this repository or simply download the `rpa2rpy.bat` file into a separate empty folder on your PC.

### 2. Usage
1. Launch the **`rpa2rpy.bat`** file by double-clicking it.
2. **Select Archive:** The script will prompt you for the path to the `.rpa` file. Simply drag and drop the target game file (e.g., `archive.rpa`) from Windows Explorer directly into the console window and press `Enter`.
3. **Select Output Folder:** Enter or paste the path to the folder where you want to store the extracted files (e.g., `C:\Users\Username\Downloads\Game-extracted`) and press `Enter`.

The script will handle the rest. Once completed, the specified directory will contain all extracted game assets and text story scripts (`.rpy`).

## Git Project Structure
To keep the repository clean, only the following files are tracked by Git:
* `rpa2rpy.bat` — the main executable script.
* `README.md` — this documentation file.
* `.gitignore` — the file exclusion configuration.

*Note: All downloaded dependencies (the `unrpyc_master` folder) are created locally upon the first launch and are intentionally ignored by the version control system.*
