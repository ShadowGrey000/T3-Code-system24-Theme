<#
.SYNOPSIS
  Installs the system24 or SHADOW theme in T3 Code on Windows and turns it on.
.DESCRIPTION
  irm https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main/install.ps1 | iex

  T3 Code can stay open. Running it again updates the theme and keeps your accent color.
  It first asks if you also want T3 Model Router or the usage of all your accounts in T3 Code.
  They have their own installer. -Theme, -Accent and -Yes skip that question.
.PARAMETER Theme
  system24 or shadow. Skips the question.
.PARAMETER Accent
  A color name (purple, blue, cyan, green, amber, red, pink) or #rrggbb. Skips the question.
.PARAMETER Yes
  Ask nothing.
.PARAMETER Uninstall
  Remove both themes, or only the one named with -Theme, and go back to T3 Code's own look.
#>
[CmdletBinding()]
# No validation attributes here: iex applies them to the empty defaults and fails.
param([string]$Theme, [string]$Accent, [switch]$Yes, [switch]$Uninstall)
# A child scope, so running this through iex leaves the caller's session as it was.
& {
    param($here)
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    $source = 'https://raw.githubusercontent.com/ShadowGrey000/T3-Code-system24-Theme/main'
    $routerSetup = 'https://github.com/ShadowGrey000/T3-Model-Router/releases/latest/download/install.ps1'
    $colors = [ordered]@{ purple = '#bd8cda'; blue = '#7aa2f7'; cyan = '#6cc7d9'; green = '#7fc8a9'; amber = '#e0b26c'; red = '#e67e80'; pink = '#e58fb7' }
    $t3Home = if ($env:T3CODE_HOME) { $env:T3CODE_HOME } else { Join-Path $env:USERPROFILE '.t3' }
    $themes = Join-Path $t3Home 'userdata\themes'
    $names = [ordered]@{ system24 = 'system24'; shadow = 'SHADOW' }
    function Get-Installed($id) { Join-Path $themes "$id.json" }

    # Runs T3 Code's own command line: the t3 command, or the one inside the desktop app.
    function Invoke-T3([string[]]$arguments) {
        $command = Join-Path $t3Home 'bin\t3.cmd'
        if (!(Test-Path -LiteralPath $command)) {
            $found = Get-Command t3.cmd, t3.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
            $command = if ($found) { $found.Source }
        }
        $before = $env:ELECTRON_RUN_AS_NODE, $env:T3CODE_HOME
        # T3 Code writes notes to stderr. Windows PowerShell would turn those into errors.
        $ErrorActionPreference = 'Continue'
        try {
            $env:T3CODE_HOME = $t3Home
            if (!$command) {
                $app = Get-ChildItem -Path (Join-Path $env:LOCALAPPDATA 'Programs\t3code*\T3 Code*.exe') -ErrorAction SilentlyContinue | Select-Object -First 1
                if (!$app) { return }
                $archive = 'server.asar', 'app.asar' | ForEach-Object { Join-Path $app.DirectoryName "resources\$_" } |
                    Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
                if (!$archive) { return }
                $command = $app.FullName
                $arguments = @("$archive\apps\server\dist\bin.mjs") + $arguments
                $env:ELECTRON_RUN_AS_NODE = '1'
            }
            $global:LASTEXITCODE = 0
            $text = & $command @arguments 2>&1 | Out-String
            if ($LASTEXITCODE -eq 0) { $text.Trim() }
        } finally {
            $env:ELECTRON_RUN_AS_NODE, $env:T3CODE_HOME = $before
        }
    }
    # T3 Model Router and the account usage cards come from the router's installer.
    function Install-Others {
        Write-Host ''
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
            & ([scriptblock]::Create((Invoke-RestMethod -UseBasicParsing $routerSetup))) -Install $others
        } catch {
            Write-Host "  T3 Model Router setup stopped. $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }
    function Resolve-Color($text) {
        $text = "$text".Trim().ToLowerInvariant()
        if ($colors.Contains($text)) { return $colors[$text] }
        if ($text -match '^#?([0-9a-f]{6})$') { return "#$($Matches[1])" }
    }
    function Read-Accent($path) {
        if ((Test-Path -LiteralPath $path) -and [IO.File]::ReadAllText($path) -match '"accent":\s*"(#[0-9a-fA-F]{6})"') { $Matches[1] }
    }

    if ($Theme -and !$names.Contains($Theme.ToLowerInvariant())) { throw "'$Theme' is not a theme. Use $($names.Keys -join ' or ')." }

    if ($Uninstall) {
        $wanted = if ($Theme) { $Theme.ToLowerInvariant() } else { $names.Keys }
        $remove = @($wanted | Where-Object { Test-Path -LiteralPath (Get-Installed $_) })
        if (!$remove) { Write-Host "Not installed: $(@($wanted | ForEach-Object { $names[$_] }) -join ', ')."; return }
        if ("$(Invoke-T3 'theme', 'show')" -match "Environment theme: `"($($remove -join '|'))`"") { $null = Invoke-T3 'theme', 'clear' }
        foreach ($id in $remove) {
            Remove-Item -LiteralPath (Get-Installed $id)
            Write-Host "$($names[$id]) removed." -ForegroundColor Green
        }
        return
    }

    # The router's installer offers the same three parts and sets T3_THEME_ONLY when it runs this one.
    $others = @()
    if (!$Theme -and !$Accent -and !$Yes -and !$env:T3_THEME_ONLY -and [Environment]::Is64BitOperatingSystem) {
        Write-Host ''
        Write-Host 'T3 Code system24 setup' -ForegroundColor Green
        Write-Host '  1  T3 Model Router' -ForegroundColor Cyan
        Write-Host '     Picks the account, model and effort of your requests. App, MCP server and T3 Code extension'
        Write-Host '  2  T3 Code system24' -ForegroundColor Cyan
        Write-Host '     A terminal look for all of T3 Code: system24 or SHADOW, with an accent color you choose'
        Write-Host '  3  Account usage' -ForegroundColor Cyan
        Write-Host '     The limits of all your accounts in Thread Details. The extension of 1 includes it'
        Write-Host '  Previews: https://github.com/ShadowGrey000/T3-Code-system24-Theme#choose-what-to-install'
        while ($true) {
            $answer = (Read-Host '  What do you want to install? One or more numbers, such as 1,2. Enter for 2').Trim()
            if (!$answer) { $answer = '2' }
            if ($answer -match '^[1-3]([\s,+]+[1-3])*$') { break }
            Write-Host "  '$answer' is not a choice. Enter 1, 2 or 3, or several, such as 1,2." -ForegroundColor Yellow
        }
        $others = @('1', '3' | Where-Object { $answer.Contains($_) })
        if (!$answer.Contains('2')) { Install-Others; return }
    }

    if (!(Test-Path -LiteralPath (Split-Path $themes))) { throw "T3 Code has not been set up in $t3Home. Open it once, then run this again." }
    $id = "$Theme".ToLowerInvariant()
    if (!$id) {
        # An update without a question keeps SHADOW when that is the only one installed.
        $id = if ((Test-Path -LiteralPath (Get-Installed 'shadow')) -and !(Test-Path -LiteralPath (Get-Installed 'system24'))) { 'shadow' } else { 'system24' }
        while (!$Yes -and !$Accent) {
            $answer = (Read-Host "  Theme: $($names.Keys -join ' or '). Enter for $id").Trim().ToLowerInvariant()
            if (!$answer) { break }
            if ($names.Contains($answer)) { $id = $answer; break }
            Write-Host "  '$answer' is not one of the themes." -ForegroundColor Yellow
        }
    }
    $name = $names[$id]
    $installed = Get-Installed $id
    $first = 'purple'
    if ($id -eq 'shadow') { $first = 'cyan'; $colors.cyan = '#79c7d6' }

    if ($Accent) {
        $color = Resolve-Color $Accent
        if (!$color) { throw "'$Accent' is not a color. Use $($colors.Keys -join ', ') or #rrggbb." }
    } else {
        $current = Read-Accent $installed
        $color = if ($current) { $current } else { $colors[$first] }
        while (!$Yes) {
            $keep = if ($current) { "keep $current" } else { $first }
            $answer = Read-Host "  Accent color: $($colors.Keys -join ', ') or #rrggbb. Enter for $keep"
            if (!$answer.Trim()) { break }
            $picked = Resolve-Color $answer
            if ($picked) { $color = $picked; break }
            Write-Host "  '$answer' is not a color." -ForegroundColor Yellow
        }
    }

    $work = Join-Path ([IO.Path]::GetTempPath()) ('t3-system24-' + [guid]::NewGuid())
    New-Item -ItemType Directory -Path $work | Out-Null
    try {
        $file = Join-Path $work "$id.json"
        if ($here -and (Test-Path -LiteralPath (Join-Path $here "$id.json"))) {
            Copy-Item -LiteralPath (Join-Path $here "$id.json") -Destination $file
        } else {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
            Invoke-WebRequest -UseBasicParsing "$source/$id.json" -OutFile $file
        }
        # Only the accent changes, so the text is edited instead of parsed and written again.
        $text = [IO.File]::ReadAllText($file)
        [IO.File]::WriteAllText($file, ([regex]'"accent":\s*"[^"]*"').Replace($text, "`"accent`": `"$color`"", 1))

        if (Invoke-T3 'theme', 'set', $file) {
            Write-Host "$name is on. T3 Code switches to it by itself." -ForegroundColor Green
        } else {
            New-Item -ItemType Directory -Path $themes -Force | Out-Null
            Copy-Item -LiteralPath $file -Destination $installed -Force
            Write-Host "$name is installed. Turn it on in T3 Code: Settings, Appearance, $name." -ForegroundColor Yellow
        }
        if ("$(Invoke-T3 '--version')" -match '(\d+)\.(\d+)\.(\d+)' -and [version]$Matches[0] -lt [version]'0.1.10') {
            Write-Host "T3 Code $($Matches[0]) uses only the colors. Update it to 0.1.10 or newer for the frames and labels." -ForegroundColor Yellow
        }
        Write-Host '  Another accent later: run this again, or duplicate the theme in Settings, Appearance.'
    } finally {
        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
    }
    if ($others) { Install-Others }
} $PSScriptRoot
