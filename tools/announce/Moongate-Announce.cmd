@echo off
rem Starts Moongate Announce. Needs the GitHub CLI (gh) installed and signed in.
start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0Moongate-Announce.ps1"
