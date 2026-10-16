# Run after mise package installation
if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
    $installer = Join-Path $env:TEMP "scoop-install.ps1"

    Invoke-RestMethod "https://get.scoop.sh" -OutFile $installer
    & $installer
    Remove-Item $installer -Force
    $env:PATH = "$HOME\scoop\shims;$env:PATH"

    # Re-applies scoop packages via the child process
    mise bootstrap packages apply --manager scoop --yes
}

