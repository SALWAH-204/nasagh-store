
$ErrorActionPreference = "Stop"

$adb = "D:\Android\platform-tools\adb.exe"
$pkg = "com.example.nasagh_store"

Set-Location $PSScriptRoot

$files = @(
    "nasagh_plant_notes.txt",
    "nasagh_order_receipt.txt"
)

$previous = @{}

if (!(Test-Path $adb)) {
    throw "ADB not found."
}

& $adb devices

Write-Host "Two-way synchronization started."
Write-Host "Press Ctrl+C to stop."

while ($true) {

    foreach ($name in $files) {

        try {
            $local = Join-Path $PSScriptRoot $name
            $remote = "app_flutter/$name"

            $lines = & $adb shell run-as $pkg cat $remote 2>$null

            if ($LASTEXITCODE -ne 0) {
                continue
            }

            $android = ($lines -join "`n").TrimEnd()

            if (!(Test-Path $local)) {
                [IO.File]::WriteAllText($local, $android)
            }

            $pc = [IO.File]::ReadAllText($local).TrimEnd()

            if (!$previous.ContainsKey($name)) {

                if ($pc -ne $android) {
                    Copy-Item $local "$local.backup" -Force
                    [IO.File]::WriteAllText($local, $android)
                }

                $previous[$name] = $android
                continue
            }

            $old = $previous[$name]

            if ($pc -eq $android) {
                $previous[$name] = $pc
            }

            elseif ($android -ne $old -and $pc -eq $old) {

                [IO.File]::WriteAllText($local, $android)
                $previous[$name] = $android

                Write-Host "Android -> PC: $name" -ForegroundColor Green
            }

            elseif ($pc -ne $old -and $android -eq $old) {

                $encoded = [Convert]::ToBase64String(
                    [Text.Encoding]::UTF8.GetBytes($pc)
                )

                & $adb shell "run-as $pkg sh -c 'echo $encoded | base64 -d > $remote.tmp && mv $remote.tmp $remote'"

                if ($LASTEXITCODE -eq 0) {
                    $previous[$name] = $pc

                    Write-Host "PC -> Android: $name" -ForegroundColor Cyan
                }
            }

            else {
                Write-Host "Conflict: $name. Resolve manually." -ForegroundColor Yellow
            }
        }

        catch {
            Write-Host $_.Exception.Message -ForegroundColor Red
        }
    }

    Start-Sleep -Seconds 2
}
