$DDrive="D:"
$DOTFILES="$DDrive\Workspace\dotfiles"
$PSModuleFolder="$DOTFILES\.config\pwsh\modules"
$PSScriptFolder="$DOTFILES\.config\pwsh\scripts"

# Load custom configurations
$Configs = Import-PowerShellDataFile -Path "$DOTFILES\.config\pwsh\Configurations.psd1"
$GitHubUsername = $Configs.GitHubUsername

neofetch --ascii $DOTFILES\.config\neofetch\ascii\windows_small.txt

if ($Configs.EnableWelcomeText) {
    Write-Host $Configs.WelcomeText
}

if ($Configs.Theme -eq "light") {
    $ConsoleColorOverrides = @{
        Number = 'DarkGray'
        Member = 'DarkGray'
    }

    Set-PSReadLineOption -Colors $ConsoleColorOverrides
}

Import-Module -Name $PSModuleFolder\New-Symlink.psm1
Import-Module -Name $PSModuleFolder\library.psm1
Import-Module -Name $PSModuleFolder\Format-PowerShellFile.psm1
Import-Module -Name $PSModuleFolder\Search-Google.psm1
Import-Module -Name $PSModuleFolder\Show-Calendar.psm1
Import-Module -Name $PSModuleFolder\Push-GitTag.psm1
Import-Module -Name $PSModuleFolder\Get-EnvironmentVariables.psm1
Import-Module -Name $PSModuleFolder\Prune-LocalBranch.psm1 -DisableNameChecking
Import-Module -Name $PSModuleFolder\Open-GitHubRepository.psm1
Import-Module -Name $PSModuleFolder\Open-GitHubRepository2.psm1
Import-Module -Name $PSModuleFolder\Get-Colors.psm1
Import-Module -Name $PSModuleFolder\Get-FreeDiskSpace.psm1
Import-Module -Name $PSModuleFolder\Amalgamate-Search.psm1 -DisableNameChecking
Import-Module -Name $PSModuleFolder\Open-GenAI.psm1
Import-Module -Name $PSModuleFolder\Show-MultiplicationTable.psm1
Import-Module -Name $PSModuleFolder\Convert-Colors.psm1
Import-Module -Name $PSModuleFolder\Modify-TempEnv.psm1 -DisableNameChecking
Import-Module -Name $PSModuleFolder\Get-PortProcess.psm1
Import-Module -Name $PSModuleFolder\Set-PreviousLocation.psm1
Import-Module -Name $PSModuleFolder\keybinds.psm1
Import-Module -Name $PSModuleFolder\Get-HistoryWithTimestamp.psm1
Import-Module -Name $PSModuleFolder\aliases.psm1
Import-Module -Name $PSModuleFolder\Show-LoremIpsum.psm1
Import-Module -Name $PSModuleFolder\Get-DeviceInfo.psm1
Import-Module -Name $PSModuleFolder\Generate-Parentheses.psm1 -DisableNameChecking

Set-Alias -Name ln -Value New-Symlink
Set-Alias -Name np -Value notepad.exe
Set-Alias -Name exp -Value explorer.exe
Set-Alias -Name google -Value Search-Google
Set-Alias -Name envs -Value Get-EnvironmentVariables # 'env' conflicts with scoop install script
Set-Alias -Name goto -Value Switch-Location
Set-Alias -Name gh -Value Open-GitHubRepository
Set-Alias -Name g -Value Open-GitHubRepository2
Set-Alias -Name colors -Value Show-Colors
Set-Alias -Name ".." -Value Switch-PreviousLocation
Set-Alias -Name s -Value Amalgamate-Search
Set-Alias -Name gen -Value Open-GenAI
Set-Alias -Name back -Value Set-PreviousLocation
Set-Alias -Name hist -Value Get-HistoryWithTimestamp
Set-Alias -Name activate -Value './.venv/Scripts/activate'
Set-Alias -Name touch -Value New-Item
Set-Alias -Name lower -Value Convert-ToLowerCase
Set-Alias -Name upper -Value Convert-ToUpperCase
Set-Alias -Name title -Value Convert-ToTitleCase
Set-Alias -Name lorem -Value Show-LoremIpsum
Set-Alias -Name ipsum -Value Show-LoremIpsum
Set-Alias -Name tps -Value Get-TopProcesses
Set-Alias -Name tfs -Value Get-TopFiles
Set-Alias -Name localhost -Value Open-Localhost

function reason {
    Write-Host The Solar Council has neutralised your intent to break the rules.
}

function ip {
    (Invoke-WebRequest ifconfig.me/ip).Content
}

function weather {
    (Invoke-WebRequest wttr.in).Content
}

function skyline {
    (Invoke-WebRequest skyline.github.com).Content
}

function mkcd {
    $DirPath = $args[0]
    mkdir -p $DirPath
    Set-Location $DirPath
}

function refresh {
    # preceding . to indicate execution of file
    .$PSScriptFolder\refresh.ps1
}

function google2 {
    Search-GoogleSession -Prompt "google> "
}

function ... {
    Switch-PreviousLocation -Levels 2
}

function .... {
    Switch-PreviousLocation -Levels 3
}

function :q {
    exit
}

function now {
    Get-Date (Get-Date).ToUniversalTime() -UFormat '+%Y-%m-%dT%H:%M:%S.000Z'
}

function quote {
    $quote = (Invoke-RestMethod -Uri 'https://uselessfacts.jsph.pl/api/v2/facts/random' ).text
    Write-Host $quote
    (New-Object -com SAPI.SpVoice).speak($quote) > $null
}

if (Get-Command az -ErrorAction SilentlyContinue) {
    # Az CLI autocomplete
    # Reference: https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-windows?view=azure-cli-latest&pivots=msi#enable-tab-completion-in-powershell
    Register-ArgumentCompleter -Native -CommandName az -ScriptBlock {
        param($commandName, $wordToComplete, $cursorPosition)
        $completion_file = New-TemporaryFile
        $env:ARGCOMPLETE_USE_TEMPFILES = 1
        $env:_ARGCOMPLETE_STDOUT_FILENAME = $completion_file
        $env:COMP_LINE = $wordToComplete
        $env:COMP_POINT = $cursorPosition
        $env:_ARGCOMPLETE = 1
        $env:_ARGCOMPLETE_SUPPRESS_SPACE = 0
        $env:_ARGCOMPLETE_IFS = "`n"
        $env:_ARGCOMPLETE_SHELL = 'powershell'
        az 2>&1 | Out-Null
        Get-Content $completion_file | Sort-Object | ForEach-Object {
            [System.Management.Automation.CompletionResult]::new($_, $_, "ParameterValue", $_)
        }
        Remove-Item $completion_file, Env:\_ARGCOMPLETE_STDOUT_FILENAME, Env:\ARGCOMPLETE_USE_TEMPFILES, Env:\COMP_LINE, Env:\COMP_POINT, Env:\_ARGCOMPLETE, Env:\_ARGCOMPLETE_SUPPRESS_SPACE, Env:\_ARGCOMPLETE_IFS, Env:\_ARGCOMPLETE_SHELL
    }
}

Set-PSReadLineOption -EditMode Emacs
# Set-PSReadLineOption -PredictionSource HistoryAndPlugin
# Set-PSReadLineOption -PredictionViewStyle ListView

# Press Tab will show all list of possible commands
Set-PSReadlineKeyHandler -Key Tab -Function MenuComplete

$ENV:STARSHIP_CONFIG = "$HOME/.config/starship.toml"
$ENV:STARSHIP_CACHE = "$HOME/AppData/Local/Temp" # logging

# Start Starship
Invoke-Expression (&starship init powershell)
