# ---------------------------------------------------------------
# 1️⃣ Locate the real python.exe that was installed by the MSI.
# ---------------------------------------------------------------
$pythonExe = Get-ChildItem -Path "$env:LOCALAPPDATA\Programs\Python\Python311" `
              -Recurse -Filter python.exe -ErrorAction SilentlyContinue |
              Where-Object { $_.FullName -notmatch 'WindowsApps' } |
              Select-Object -First 1 -ExpandProperty FullName

if (-not $pythonExe) {
    Write-Error "❌ Could not locate python.exe in the per‑user install."
    exit 1
}

Write-Host "✅ Found python at $pythonExe"

# ---------------------------------------------------------------
# 2️⃣ Add its containing folder to this session's PATH.
# ---------------------------------------------------------------
$pythonDir = Split-Path $pythonExe -Parent
$env:PATH = "$pythonDir;$env:PATH"
Write-Host "🔧 Added $pythonDir to PATH"

# ---------------------------------------------------------------
# 3️⃣ Verify that we now have a working interpreter.
# ---------------------------------------------------------------
python --version

# ---------------------------------------------------------------
# 4️⃣ (Re)create a clean virtual environment in the project root.
# ---------------------------------------------------------------
if (Test-Path .venv) { Remove-Item -Recurse -Force .venv }
python -m venv .venv
Write-Host "🗂️ Created fresh .venv"

# ---------------------------------------------------------------
# 5️⃣ Activate the venv (PowerShell activation script).
# ---------------------------------------------------------------
& .\.venv\Scripts\Activate.ps1
Write-Host "🚀 Activated virtual environment"

# ---------------------------------------------------------------
# 6️⃣ Install the project's Python dependencies.
# ---------------------------------------------------------------
pip install -r .\requirements.txt
Write-Host "📦 Dependencies installed"

# ---------------------------------------------------------------
# 7️⃣ Launch the FastAPI app.
# ---------------------------------------------------------------
uvicorn main:app --host 127.0.0.1 --port 8000 --reload
