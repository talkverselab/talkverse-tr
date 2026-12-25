$env:CUDA_VISIBLE_DEVICES = "GPU-918d7c96-fe5c-4d11-e4f1-48631ccbac41"; $env:HF_HUB_OFFLINE = "1"; $env:PYTHONIOENCODING = "utf-8"
$R = "D:\models\art_local\tr_1225"; Set-Location $R
$a = (Get-Content "$R\args.txt" -Raw).Trim() -split " "
& "D:\models\uk_lora\venv\Scripts\python.exe" "$R\gen.py" $a[0] $a[1] *>> "$R\gen.log"
"EXIT $LASTEXITCODE" | Out-File -Append "$R\gen.log"
