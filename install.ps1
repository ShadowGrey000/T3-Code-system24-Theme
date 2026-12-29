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
    # <shared look>
    $accentColor = '189;140;218'; $selectedColor = '69;54;81'
    $shades = '219;192;235', '206;169;227', '194;149;221', '174;129;201', '144;106;166', '110;81;126'
    $logo = @(
        '########7######7      ######7 ######7 ######7 #######7'
        'L==##F==JL====##7    ##F====J##F===##7##F==##7##F====J'
        '   ##|    #####FJ    ##|     ##|   ##|##|  ##|#####7'
        '   ##|    L===##7    ##|     ##|   ##|##|  ##|##F==J'
        '   ##|   ######FJ    L######7L######FJ######FJ#######7'
        '   L=J   L=====J      L=====J L=====J L=====J L======J'
    )
    # The logo and colors need a real console. Anything else, and -Yes, gets plain lines.
    $fancy = !$Yes -and !$env:NO_COLOR -and $Host.Name -eq 'ConsoleHost' -and $Host.UI.SupportsVirtualTerminal -and
        ![Console]::IsInputRedirected -and ![Console]::IsOutputRedirected -and [Console]::WindowWidth -ge 60
    # This file stays ASCII: Windows PowerShell misreads other characters in a script without a BOM.
    # The glyphs are ones Consolas has, for the classic console window.
    $esc = [string][char]27
    $dot = [char]0x25CF; $ring = [char]0x25CB; $arrow = [char]0x25BA
    $down = [char]0x2502; $across = [char]0x2500; $fork = [char]0x251C; $corner = [char]0x2514
    $full = [string][char]0x2588; $empty = [string][char]0x2591
    $ui = @{ open = $false }

    function Format-Color($text, $color) {
        $code = switch ($color) {
            'accent' { "38;2;$accentColor" }
            'dim' { '38;2;128;134;139' }
            'yellow' { '38;2;235;190;110' }
            'bold' { '1' }
            'selected' { "48;2;$selectedColor;38;2;245;248;250" }
            default { "38;2;$color" }
        }
        "$esc[${code}m$text$esc[0m"
    }
    # An open line is one in progress. The next line replaces it.
    function Write-Line($text, [switch]$Open) {
        $start = if ($ui.open) { "`r$esc[K" } else { '' }
        $ui.open = [bool]$Open
        Write-Host "$start$text" -NoNewline:$Open
    }
    function Write-Gap { if (!$ui.open) { Write-Line "  $(Format-Color $down accent)" } }
    function Split-Text([string]$text, [int]$width) {
        $line = ''
        foreach ($word in $text -split ' ') {
            if ($line -and $line.Length + 1 + $word.Length -gt $width) { $line; $line = $word }
            elseif ($line) { $line += " $word" }
            else { $line = $word }
        }
        $line
    }
    function Write-Title($text) {
        Write-Host ''
        if (!$fancy) { Write-Host $text -ForegroundColor Green; return }
        if ([Console]::WindowWidth -ge 78) {
            # Letters stand for the corners and lines of the box drawing font.
            $glyphs = @{ '#' = 0x2588; '=' = 0x2550; '|' = 0x2551; 'F' = 0x2554; '7' = 0x2557; 'L' = 0x255A; 'J' = 0x255D; ' ' = 0x20 }
            for ($i = 0; $i -lt $logo.Count; $i++) {
                $row = -join ($logo[$i].ToCharArray() | ForEach-Object { [char]$glyphs["$_"] })
                Write-Host "  $(Format-Color $row $shades[$i % $shades.Count])"
            }
            Write-Host ''
        }
        Write-Line "  $(Format-Color $dot accent)  $(Format-Color $text bold)"
    }
    function Write-Step($label, $detail) {
        if (!$fancy) { Write-Host "  ${label}: $detail"; return }
        Write-Gap
        # The download bar is colored already and fits.
        $lines = @(if ("$detail".Contains($esc)) { "$detail" } else { Split-Text "$detail" ([Console]::WindowWidth - 24) })
        Write-Line "  $(Format-Color "$fork$across$dot" accent)  $($label.PadRight(16))$(Format-Color $lines[0] dim)"
        foreach ($line in $lines | Select-Object -Skip 1) { Write-Line "  $(Format-Color $down accent)$(' ' * 20)$(Format-Color $line dim)" }
    }
    function Start-Step($label, $detail) {
        if (!$fancy) { return }
        Write-Gap
        Write-Line "  $(Format-Color "$fork$across" accent)$(Format-Color $ring dim)  $($label.PadRight(16))$(Format-Color $detail dim)" -Open
    }
    function Write-Note($text) {
        if (!$fancy) { Write-Host "  $text" -ForegroundColor Yellow; return }
        Write-Gap
        $mark = Format-Color '!' yellow
        foreach ($line in Split-Text $text ([Console]::WindowWidth - 9)) {
            Write-Line "  $(Format-Color $down accent) $mark  $(Format-Color $line yellow)"
            $mark = ' '
        }
    }
    function Write-End($text, [string[]]$next, $color = 'accent') {
        if ($fancy) {
            Write-Gap
            Write-Line "  $(Format-Color "$corner$across$arrow" accent)  $(Format-Color $text $color)"
        } else {
            Write-Host "  $text" -ForegroundColor $(if ($color -eq 'accent') { 'Green' } else { 'Yellow' })
        }
        for ($i = 0; $i -lt $next.Count; $i++) {
            if (!$fancy) { Write-Host "  $($i + 1). $($next[$i])"; continue }
            $lead = "$($i + 1)."
            foreach ($line in Split-Text $next[$i] ([Console]::WindowWidth - 12)) { Write-Host "       $lead $line"; $lead = '  ' }
        }
        Write-Host ''
    }
    # A menu with arrow keys. Each item has a name, a title, a line about it and, if wanted, its own color.
    # Returns the names chosen. Without -Many that is the one Enter was pressed on.
    function Select-Item($question, $items, [string[]]$default, [switch]$Many) {
        $picked = @{}
        foreach ($name in $default) { $picked[$name] = $true }
        $at = [Math]::Max(0, [array]::IndexOf(@($items | ForEach-Object { $_.name }), "$($default[0])"))
        $wide = ($items | ForEach-Object { $_.title.Length } | Measure-Object -Maximum).Maximum
        $keys = "$([char]0x2191)$([char]0x2193) move, "
        $help = $keys + $(if ($Many) { 'Space select, Enter install' } else { 'Enter choose' })
        $hint = $help
        $done = $false
        Write-Gap
        Write-Line "  $(Format-Color $dot accent)  $(Format-Color $question bold)"
        [Console]::CursorVisible = $false
        try {
            while ($true) {
                for ($i = 0; $i -lt $items.Count; $i++) {
                    $item = $items[$i]
                    $on = if ($Many) { $picked[$item.name] } else { $i -eq $at }
                    $title = $item.title.PadRight($wide)
                    $room = [Console]::WindowWidth - $wide - 14
                    $about = "$($item.about)"
                    if ($about.Length -gt $room) { $about = $about.Substring(0, $room - 3) + '...' }
                    $mark = if ($on) { $dot } else { $ring }
                    $row = if ($item.color) {
                        "$(if ($i -eq $at -and !$done) { $arrow } else { ' ' }) $(Format-Color $mark $item.color) $(Format-Color $title $item.color)  $(Format-Color $about dim)"
                    } elseif ($i -eq $at -and !$done) {
                        Format-Color "$arrow $mark $title  $about " selected
                    } elseif ($on) {
                        "  $(Format-Color $mark accent) $title  $(Format-Color $about dim)"
                    } else {
                        Format-Color "  $mark $title  $about" dim
                    }
                    Write-Host "`r$esc[K  $(Format-Color $down accent)  $row"
                }
                if ($done) { Write-Host "$esc[K" -NoNewline; break }
                Write-Host "`r$esc[K  $(Format-Color $down accent)  $(Format-Color $hint dim)" -NoNewline
                $hint = $help
                # A blocking read would ignore Ctrl+C until the next key.
                while (![Console]::KeyAvailable) { Start-Sleep -Milliseconds 20 }
                $key = [Console]::ReadKey($true)
                $number = if ("$($key.KeyChar)" -match '^[1-9]$') { [int]"$($key.KeyChar)" - 1 } else { -1 }
                if ($key.Key -eq 'UpArrow') { $at = ($at + $items.Count - 1) % $items.Count }
                elseif ($key.Key -eq 'DownArrow') { $at = ($at + 1) % $items.Count }
                elseif ($key.Key -eq 'Enter') {
                    if (!$Many -or ($items | Where-Object { $picked[$_.name] })) { $done = $true }
                    else { $hint = 'Select at least one with Space' }
                }
                elseif ($number -ge 0 -and $number -lt $items.Count) {
                    $at = $number
                    if ($Many) { $picked[$items[$at].name] = !$picked[$items[$at].name] }
                }
                elseif ($Many -and $key.Key -eq 'Spacebar') { $picked[$items[$at].name] = !$picked[$items[$at].name] }
                Write-Host "`r$esc[$($items.Count)A" -NoNewline
            }
        } finally { [Console]::CursorVisible = $true }
        if ($Many) { $items | Where-Object { $picked[$_.name] } | ForEach-Object { $_.name } } else { $items[$at].name }
    }
    # </shared look>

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
            Write-Note "T3 Model Router setup stopped. $($_.Exception.Message)"
        }
    }
    function Resolve-Color($text) {
        $text = "$text".Trim().ToLowerInvariant()
        if ($colors.Contains($text)) { return $colors[$text] }
        if ($text -match '^#?([0-9a-f]{6})$') { return "#$($Matches[1])" }
    }
    function ConvertTo-Rgb($hex) { (1, 3, 5 | ForEach-Object { [Convert]::ToInt32($hex.Substring($_, 2), 16) }) -join ';' }
    function Read-Accent($path) {
        if ((Test-Path -LiteralPath $path) -and [IO.File]::ReadAllText($path) -match '"accent":\s*"(#[0-9a-fA-F]{6})"') { $Matches[1] }
    }

    if ($Theme -and !$names.Contains($Theme.ToLowerInvariant())) { throw "'$Theme' is not a theme. Use $($names.Keys -join ' or ')." }

    if ($Uninstall) {
        $wanted = if ($Theme) { $Theme.ToLowerInvariant() } else { $names.Keys }
        $remove = @($wanted | Where-Object { Test-Path -LiteralPath (Get-Installed $_) })
        Write-Title 'Removing T3 Code // system24'
        if (!$remove) { Write-End "Not installed: $(@($wanted | ForEach-Object { $names[$_] }) -join ', ')."; return }
        if ("$(Invoke-T3 'theme', 'show')" -match "Environment theme: `"($($remove -join '|'))`"") { $null = Invoke-T3 'theme', 'clear' }
        foreach ($id in $remove) {
            Remove-Item -LiteralPath (Get-Installed $id)
            Write-Step 'Removed' $names[$id]
        }
        Write-End 'Done.'
        return
    }

    # The router's installer offers the same three parts and sets T3_THEME_ONLY when it runs this one.
    if ($env:T3_THEME_ONLY) { $logo = @() }
    Write-Title 'T3 Code system24 setup'
    $others = @()
    if (!$Theme -and !$Accent -and !$Yes -and !$env:T3_THEME_ONLY -and [Environment]::Is64BitOperatingSystem) {
        if ($fancy) {
            $answer = @(Select-Item 'What do you want to install?' @(
                @{ name = '1'; title = 'T3 Model Router'; about = 'Picks the account, model and effort of requests' }
                @{ name = '2'; title = 'T3 Code system24'; about = 'A terminal look for all of T3 Code' }
                @{ name = '3'; title = 'Account usage'; about = 'All account limits. The router includes it' }
            ) '2' -Many) -join ','
        } else {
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
        }
        $others = @('1', '3' | Where-Object { $answer.Contains($_) })
        if (!$answer.Contains('2')) { Install-Others; return }
    }

    if (!(Test-Path -LiteralPath (Split-Path $themes))) { throw "T3 Code has not been set up in $t3Home. Open it once, then run this again." }
    $id = "$Theme".ToLowerInvariant()
    if (!$id) {
        # An update without a question keeps SHADOW when that is the only one installed.
        $id = if ((Test-Path -LiteralPath (Get-Installed 'shadow')) -and !(Test-Path -LiteralPath (Get-Installed 'system24'))) { 'shadow' } else { 'system24' }
        if ($fancy -and !$Accent) {
            $id = Select-Item 'Which look?' @(
                @{ name = 'system24'; title = 'system24'; about = 'Square frames and near-black greys' }
                @{ name = 'shadow'; title = 'SHADOW'; about = 'Darker, with a grid and slow lights behind the chat' }
            ) $id
        }
        while (!$fancy -and !$Yes -and !$Accent) {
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
        $ask = !$Yes
        if ($fancy) {
            $choices = @(if ($current) { @{ name = $current; title = 'keep'; about = $current; color = ConvertTo-Rgb $current } })
            $choices += foreach ($entry in $colors.GetEnumerator()) { @{ name = $entry.Value; title = $entry.Key; about = $entry.Value; color = ConvertTo-Rgb $entry.Value } }
            $choices += @{ name = 'other'; title = 'other'; about = 'type any #rrggbb' }
            $picked = Select-Item 'Accent color' $choices $color
            $ask = $picked -eq 'other'
            if (!$ask) { $color = $picked }
        }
        while ($ask) {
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

        Write-Step 'Accent' $color
        if (Invoke-T3 'theme', 'set', $file) {
            $result = "$name is on. T3 Code switches to it by itself."
        } else {
            New-Item -ItemType Directory -Path $themes -Force | Out-Null
            Copy-Item -LiteralPath $file -Destination $installed -Force
            $result = "$name is installed. Turn it on in T3 Code: Settings, Appearance, $name."
        }
        if ("$(Invoke-T3 '--version')" -match '(\d+)\.(\d+)\.(\d+)' -and [version]$Matches[0] -lt [version]'0.1.10') {
            Write-Note "T3 Code $($Matches[0]) uses only the colors. Update it to 0.1.10 or newer for the frames and labels."
        }
        Write-Step 'Another accent' 'run this again, or duplicate the theme in Settings, Appearance'
        Write-End $result
    } finally {
        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
    }
    if ($others) { Install-Others }
} $PSScriptRoot
