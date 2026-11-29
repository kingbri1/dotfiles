[Console]::InputEncoding  = [System.Text.UTF8Encoding]::new()
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()
$OutputEncoding = [System.Text.UTF8Encoding]::new()

# Import the Chocolatey Profile that contains the necessary code to enable
# tab-completions to function for `choco`.
# Be aware that if you are missing these lines from your profile, tab completion
# for `choco` will not function.
# See https://ch0.co/tab-completion for details.
# $ChocolateyProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
# if (Test-Path($ChocolateyProfile)) {
#   Import-Module "$ChocolateyProfile"
# }

# Mise
(&mise activate pwsh) | Out-String | Invoke-Expression

# Starship
starship init powershell --print-full-init | Out-String | Invoke-Expression
function Invoke-Starship-TransientFunction {
    &starship module character
}

Enable-TransientPrompt

# fzf - Lazy loading
function Initialize-PSFzf {
    if (-not (Get-Module PSFzf)) {
        Import-Module PSFzf -Global -ErrorAction Stop
    }

    Set-PsFzfOption `
        -PSReadlineChordProvider 'Ctrl+t' `
        -PSReadlineChordReverseHistory 'Ctrl+r' `
        -TabExpansion

    Set-PSReadLineKeyHandler -Key Tab -ScriptBlock {
        Invoke-FzfTabCompletion
    }
}

Set-PSReadLineKeyHandler -Key 'Ctrl+t' -ScriptBlock {
    Initialize-PSFzf
    Invoke-FzfPsReadlineHandlerProvider
}

Set-PSReadLineKeyHandler -Key 'Ctrl+r' -ScriptBlock {
    Initialize-PSFzf
    Invoke-FzfPsReadlineHandlerHistory
}

Set-PSReadLineKeyHandler -Key Tab -ScriptBlock {
    Initialize-PSFzf
    Invoke-FzfTabCompletion
}

# zoxide
Invoke-Expression (& {
    (zoxide init --cmd cd powershell | Out-String)
})

# Fix modifyOtherKeys not cleaning up properly with ssh
if ($env:SSH_CONNECTION) {
    function nvim {
        try {
            & nvim.exe @args
        }
        finally {
            [Console]::Write("`e[>4;0m")
        }
    }
}

# Zellij editor
function zedit {
    param(
        [string]$Target = $PWD.Path
    )

    if (Test-Path -Path $Target -PathType Container) {
        $Target = (Resolve-Path $Target).Path
    }

    $oldTarget = $env:ZELLIJ_EDITOR_TARGET

    try {
        $env:ZELLIJ_EDITOR_TARGET = $Target
        zellij --layout editor-windows
    }
    finally {
        if ($null -eq $oldTarget) {
            Remove-Item Env:ZELLIJ_EDITOR_TARGET -ErrorAction SilentlyContinue
        }
        else {
            $env:ZELLIJ_EDITOR_TARGET = $oldTarget
        }
    }
}

function Enter-VsDev {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"

    if (-not (Test-Path $vswhere)) {
        Write-Error "Visual Studio Installer not found."
        return
    }

    $vsPath = & $vswhere `
        -latest `
        -products * `
        -property installationPath

    if (-not $vsPath) {
        Write-Error "Visual Studio installation not found."
        return
    }

    $vsDevShell = Join-Path $vsPath "Common7\Tools\Launch-VsDevShell.ps1"

    if (-not (Test-Path $vsDevShell)) {
        Write-Error "Launch-VsDevShell.ps1 not found."
        return
    }

    & $vsDevShell `
        -SkipAutomaticLocation `
        -Arch amd64 `
        -HostArch amd64
}

Set-Alias vsdev Enter-VsDev

# if (
#     -not [Console]::IsInputRedirected -and
#     -not [Console]::IsOutputRedirected -and
#     -not $env:ZELLIJ -and
#     -not $env:NO_ZELLIJ -and
#     (Get-Command zellij -ErrorAction SilentlyContinue)
# ) {
#     zellij
#     exit
# }
