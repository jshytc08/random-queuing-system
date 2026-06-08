# Terminal & Environment Setup (Windows)

1. One-Time PowerShell Setup (IMPORTANT)
    Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
2. Create Virtual Environment
    python -m venv venv
3. Activate Virtual Environment
    .\venv\Scripts\Activate
4. Install Dependencies
    pip install -r requirements.txt
5. Run the Backend Server
    uvicorn app.main:app --reload --port 8100 or python -m uvicorn app.main:app --reload --port 8100
6. Deactivate Virtual Environment
    deactivate
7. Update dependencies list (only when dependencies change)
    pip freeze > requirements.txt
8. To shut down all listening ports, you don’t really close “ports” directly, you stop the processes using them.
   If you want to kill common Python/uvicorn servers quickly on Windows:
      Get-Process | Where-Object { $_.ProcessName -match 'python|uvicorn' } | Stop-Process -Force

   Safer option for just the offshore local port 8100:
      Get-NetTCPConnection -LocalPort 8100 -State Listen | Select-Object -ExpandProperty OwningProcess -Unique | ForEach-Object { Stop-Process -Id $_ -Force }