@echo off
REM Starts n8n for this project with the Gemini key loaded from .env
REM Open http://localhost:5678 in your browser after it says "Editor is now accessible".
cd /d "%~dp0"

for /f "usebackq eol=# tokens=1,* delims==" %%A in (".env") do set "%%A=%%B"

set "N8N_USER_FOLDER=%~dp0."
set "N8N_BLOCK_ENV_ACCESS_IN_NODE=false"
set "N8N_RESTRICT_FILE_ACCESS_TO=D:\Projects\ai-inquiry-triage"
set "N8N_DIAGNOSTICS_ENABLED=false"
set "N8N_RUNNERS_ENABLED=true"

call n8n-app\node_modules\.bin\n8n.cmd start
