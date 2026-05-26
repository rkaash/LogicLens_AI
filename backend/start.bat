@echo off
cd /d "%~dp0"
"C:\Program Files\Nodejs\node.exe" index.js > startup.log 2>&1
