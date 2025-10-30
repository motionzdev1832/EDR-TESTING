<#
payload_demo.ps1
Safe demo payload for EDR testing.
Creates copies of files in the target decoy folder and renames copies to .simlocked
#>

param(
    [string]$DecoyPath = "C:\EDR_DEMO\DECOY",
    [int]$SampleFiles = 100,
    [int]$DelayMs = 75
)

# Ensure decoy exists
if (-not (Test-Path $DecoyPath)) { New-Item -Path $DecoyPath -ItemType Directory -Force | Out-Null }

# Create sample files if not present (harmless)
$existing = (Get-ChildItem -Path $DecoyPath -File -ErrorAction SilentlyContinue).Count
if ($existing -lt $SampleFiles) {
    for ($i = 1; $i -le $SampleFiles; $i++) {
        $fname = Join-Path $DecoyPath ("doc_demo_{0}.txt" -f $i)
        if (-not (Test-Path $fname)) {
            "Demo file $i - $(Get-Date)" | Out-File -FilePath $fname -Encoding UTF8
        }
    }
}

# Mass copy & rename (non destructive)
Get-ChildItem -Path $DecoyPath -File | ForEach-Object {
    try {
        $src = $_.FullName
        $copy = "$src.copy"
        Copy-Item -Path $src -Destination $copy -Force
        $locked = [IO.Path]::ChangeExtension($copy, ".simlocked")
        Rename-Item -Path $copy -NewName (Split-Path $locked -Leaf) -Force
    } catch {
        # swallow errors — this is demo code
    }
    Start-Sleep -Milliseconds $DelayMs
}

# Create harmless recovery note
$rnote = Join-Path $DecoyPath "RECOVERY_NOTE.txt"
@"
THIS IS A SAFE DEMO PAYLOAD (EDR TEST)
No files were encrypted. Copies with extension .simlocked were created for demonstration only.
"@ | Out-File -FilePath $rnote -Encoding UTF8
