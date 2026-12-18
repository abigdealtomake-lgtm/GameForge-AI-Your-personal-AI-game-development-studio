$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$form = New-Object System.Windows.Forms.Form
$form.Text = 'GameForge - Game Build Request Creator'
$form.StartPosition = 'CenterScreen'
$form.Size = New-Object System.Drawing.Size(900, 850)
$form.MinimumSize = New-Object System.Drawing.Size(820, 760)
$form.Font = New-Object System.Drawing.Font('Segoe UI', 9)
$form.AutoScroll = $true

function Add-Label {
    param([string]$Text, [int]$X, [int]$Y, [int]$Width = 820)
    $label = New-Object System.Windows.Forms.Label
    $label.Text = $Text
    $label.Location = New-Object System.Drawing.Point($X, $Y)
    $label.Size = New-Object System.Drawing.Size($Width, 22)
    $label.Font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
    $form.Controls.Add($label)
    return $label
}

function Add-TextBox {
    param([int]$X, [int]$Y, [int]$Width, [int]$Height, [bool]$Multiline = $false, [string]$Text = '')
    $box = New-Object System.Windows.Forms.TextBox
    $box.Location = New-Object System.Drawing.Point($X, $Y)
    $box.Size = New-Object System.Drawing.Size($Width, $Height)
    $box.Text = $Text
    $box.Multiline = $Multiline
    $box.ScrollBars = if ($Multiline) { [System.Windows.Forms.ScrollBars]::Vertical } else { [System.Windows.Forms.ScrollBars]::None }
    $box.AcceptsReturn = $Multiline
    $box.Anchor = 'Top,Left,Right'
    $form.Controls.Add($box)
    return $box
}

function Add-Combo {
    param([int]$X, [int]$Y, [int]$Width, [string[]]$Items, [int]$SelectedIndex = 0)
    $combo = New-Object System.Windows.Forms.ComboBox
    $combo.Location = New-Object System.Drawing.Point($X, $Y)
    $combo.Size = New-Object System.Drawing.Size($Width, 28)
    $combo.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    [void]$combo.Items.AddRange($Items)
    $combo.SelectedIndex = $SelectedIndex
    $combo.Anchor = 'Top,Left'
    $form.Controls.Add($combo)
    return $combo
}

$heading = New-Object System.Windows.Forms.Label
$heading.Text = 'Describe the game. GameForge will turn this into a build request for Copilot.'
$heading.Location = New-Object System.Drawing.Point(20, 18)
$heading.Size = New-Object System.Drawing.Size(840, 34)
$heading.Font = New-Object System.Drawing.Font('Segoe UI Semibold', 14)
$form.Controls.Add($heading)

Add-Label 'Game idea / player fantasy (required)' 20 60 | Out-Null
$ideaBox = Add-TextBox 20 84 840 120 $true 'Create an original game based on this idea: '

Add-Label 'Genre / tone' 20 216 250 | Out-Null
Add-Label 'Dimension / camera' 300 216 250 | Out-Null
Add-Label 'Engine preference' 580 216 250 | Out-Null
$genreCombo = Add-Combo 20 240 260 @('Choose for me', 'Action / adventure', 'RPG', 'Horror / survival', 'Shooter', 'Platformer', 'Strategy / simulation', 'Puzzle', 'Racing / sports', 'Sandbox / builder', 'Roguelike', 'Cozy / casual', 'Other') 0
$dimensionCombo = Add-Combo 300 240 250 @('Choose for me', '2D', '2.5D', '3D', 'Isometric') 0
$engineCombo = Add-Combo 580 240 280 @('Auto-select (recommended)', 'Godot 4', 'Unity', 'Unreal Engine', 'Browser / HTML5', 'Other / existing project') 0

Add-Label 'Visual direction / atmosphere' 20 282 | Out-Null
$visualBox = Add-TextBox 20 306 840 42 $false ''

Add-Label 'Core mechanics / things the player does' 20 358 | Out-Null
$mechanicsBox = Add-TextBox 20 382 840 60 $true ''

Add-Label 'World, levels, characters, enemies, story, progression' 20 452 | Out-Null
$worldBox = Add-TextBox 20 476 840 60 $true ''

Add-Label 'Must-have features / extra notes' 20 546 | Out-Null
$notesBox = Add-TextBox 20 570 840 60 $true ''

Add-Label 'Build target' 20 640 260 | Out-Null
Add-Label 'Scope / quality target' 300 640 300 | Out-Null
Add-Label 'Controls' 580 640 250 | Out-Null
$targetCombo = Add-Combo 20 664 250 @('Windows 10/11 x64 (default)', 'Windows + Linux', 'Windows + macOS', 'Windows + web build') 0
$scopeCombo = Add-Combo 300 664 250 @('Polished playable vertical slice', 'Quick prototype', 'Full game in staged milestones') 0
$controlsCombo = Add-Combo 580 664 280 @('Keyboard + mouse (default)', 'Controller', 'Keyboard + mouse + controller', 'Touch / mobile') 0

$generateButton = New-Object System.Windows.Forms.Button
$generateButton.Text = 'Generate prompt + copy to clipboard'
$generateButton.Location = New-Object System.Drawing.Point(20, 715)
$generateButton.Size = New-Object System.Drawing.Size(310, 42)
$generateButton.BackColor = [System.Drawing.Color]::FromArgb(35, 105, 180)
$generateButton.ForeColor = [System.Drawing.Color]::White
$generateButton.FlatStyle = 'Flat'
$generateButton.Anchor = 'Top,Left'
$form.Controls.Add($generateButton)

$openFolderButton = New-Object System.Windows.Forms.Button
$openFolderButton.Text = 'Open saved requests folder'
$openFolderButton.Location = New-Object System.Drawing.Point(345, 715)
$openFolderButton.Size = New-Object System.Drawing.Size(230, 42)
$openFolderButton.Anchor = 'Top,Left'
$form.Controls.Add($openFolderButton)

$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.Text = 'The launcher creates a prompt only. Paste it into Copilot Chat with GameForge selected.'
$statusLabel.Location = New-Object System.Drawing.Point(20, 770)
$statusLabel.Size = New-Object System.Drawing.Size(840, 36)
$statusLabel.ForeColor = [System.Drawing.Color]::DimGray
$statusLabel.Anchor = 'Top,Left,Right'
$form.Controls.Add($statusLabel)

$outDirectory = Join-Path ([Environment]::GetFolderPath('Desktop')) 'GameForge_Requests'

$generateButton.Add_Click({
    try {
        $idea = $ideaBox.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($idea)) {
            [System.Windows.Forms.MessageBox]::Show('Please enter a game idea first.', 'Game idea required', 'OK', 'Information') | Out-Null
            return
        }

        $prompt = @"
# GAMEFORGE BUILD REQUEST

Act as the **GameForge** custom agent. Build the actual playable game in the currently open coding workspace. Do not stop at a design document, mockup, or code sample.

## Game concept
$idea

## Direction
- Genre / tone: $($genreCombo.SelectedItem)
- Dimension / camera: $($dimensionCombo.SelectedItem)
- Engine: $($engineCombo.SelectedItem)
- Visual direction: $(if ([string]::IsNullOrWhiteSpace($visualBox.Text)) { 'Invent an original visual identity that fits the concept.' } else { $visualBox.Text.Trim() })
- Core mechanics: $(if ([string]::IsNullOrWhiteSpace($mechanicsBox.Text)) { 'Design the core gameplay loop to best realize the concept.' } else { $mechanicsBox.Text.Trim() })
- World / content: $(if ([string]::IsNullOrWhiteSpace($worldBox.Text)) { 'Invent appropriate levels, characters, enemies, and progression.' } else { $worldBox.Text.Trim() })
- Extra requirements: $(if ([string]::IsNullOrWhiteSpace($notesBox.Text)) { 'Use your judgment; include the features that best support the experience.' } else { $notesBox.Text.Trim() })
- Target: $($targetCombo.SelectedItem)
- Scope: $($scopeCombo.SelectedItem)
- Controls: $($controlsCombo.SelectedItem)

## Required execution
1. Inspect the workspace and available engine/toolchain before choosing an implementation path. Preserve any existing project.
2. State your assumptions and a concise milestone plan, then start implementing immediately.
3. Create a complete playable loop with functional controls, menus, feedback, clear objectives, and a restart/quit path.
4. Use original or properly licensed assets. If polished assets are unavailable, create coherent procedural/vector/placeholder assets and keep the art direction consistent.
5. Run the strongest available import, parse, test, startup, and build/export checks. Fix errors rather than hiding them.
6. Package a Windows 10/11 x64 build in `dist/Windows/` and a ZIP containing every required runtime file whenever the installed toolchain allows. Keep the editable source project separate.
7. If a native executable cannot be built, explain the exact missing dependency and provide the strongest tested playable alternative plus reproducible build instructions. Never fabricate a successful build or playtest.
8. Finish with the exact launch path, controls, artifact paths, verification results, and known limitations.

Preserve the full creative vision. If the scope is larger than one pass, deliver the strongest playable vertical slice first and record the remaining vision as a phased roadmap. Make original design decisions where details are missing instead of interrogating me with a long questionnaire.
"@

        New-Item -ItemType Directory -Path $outDirectory -Force | Out-Null
        $stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
        $outputFile = Join-Path $outDirectory "GameRequest_$stamp.md"
        Set-Content -LiteralPath $outputFile -Value $prompt -Encoding UTF8

        $clipboardStatus = 'Saved the prompt. Clipboard copy was unavailable; open the saved file and copy its contents.'
        try {
            [System.Windows.Forms.Clipboard]::SetText($prompt)
            $clipboardStatus = 'Prompt saved and copied to clipboard. Paste it into Copilot Chat with GameForge selected.'
        }
        catch {
            # Saving the request is the primary deliverable; clipboard support can vary by Windows session.
        }

        $statusLabel.Text = "$clipboardStatus  File: $outputFile"
        [System.Windows.Forms.MessageBox]::Show("Your GameForge request is ready.`r`n`r`nSaved to:`r`n$outputFile`r`n`r`n$clipboardStatus", 'GameForge request created', 'OK', 'Information') | Out-Null
    }
    catch {
        [System.Windows.Forms.MessageBox]::Show("Could not create the request: $($_.Exception.Message)", 'GameForge error', 'OK', 'Error') | Out-Null
    }
})

$openFolderButton.Add_Click({
    try {
        New-Item -ItemType Directory -Path $outDirectory -Force | Out-Null
        Start-Process -FilePath 'explorer.exe' -ArgumentList "`"$outDirectory`""
    }
    catch {
        [System.Windows.Forms.MessageBox]::Show("Could not open the folder: $($_.Exception.Message)", 'GameForge error', 'OK', 'Error') | Out-Null
    }
})

[void]$form.ShowDialog()
