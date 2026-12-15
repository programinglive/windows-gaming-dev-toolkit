function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Assert-Administrator {
    if (-not (Test-IsAdministrator)) {
        throw 'Perintah ini membutuhkan PowerShell yang dibuka dengan Run as administrator.'
    }
}

function Get-ToolkitRoot {
    return (Split-Path -Parent $PSScriptRoot)
}

function Get-ToolkitDataPath {
    param(
        [Parameter(Mandatory)]
        [ValidateSet('reports', 'state')]
        [string]$Name
    )

    $path = Join-Path (Get-ToolkitRoot) $Name
    if (-not (Test-Path -LiteralPath $path)) {
        New-Item -ItemType Directory -Path $path -Force | Out-Null
    }
    return $path
}

function Save-Json {
    param(
        [Parameter(Mandatory)] [object]$Value,
        [Parameter(Mandatory)] [string]$Path,
        [int]$Depth = 8
    )

    $Value | ConvertTo-Json -Depth $Depth | Set-Content -LiteralPath $Path -Encoding utf8
}

function Resolve-ServiceMatches {
    param([string[]]$Patterns)

    $all = @(Get-Service -ErrorAction SilentlyContinue)
    $matches = foreach ($pattern in $Patterns) {
        $all | Where-Object { $_.Name -like $pattern -or $_.DisplayName -like $pattern }
    }
    return @($matches | Sort-Object Name -Unique)
}

function Convert-StartMode {
    param([string]$Mode)

    switch ($Mode) {
        'Auto' { 'Automatic' }
        'Automatic' { 'Automatic' }
        'Manual' { 'Manual' }
        'Disabled' { 'Disabled' }
        default { 'Manual' }
    }
}

function Get-RegistryValueBackup {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [Parameter(Mandatory)]
        [string]$Name
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        return [pscustomobject]@{ Path = $Path; Name = $Name; Existed = $false; Value = $null; Kind = $null }
    }

    $item = Get-Item -LiteralPath $Path
    $property = (Get-ItemProperty -LiteralPath $Path).PSObject.Properties[$Name]
    if ($null -eq $property) {
        return [pscustomobject]@{ Path = $Path; Name = $Name; Existed = $false; Value = $null; Kind = $null }
    }

    return [pscustomobject]@{
        Path    = $Path
        Name    = $Name
        Existed = $true
        Value   = $property.Value
        Kind    = $item.GetValueKind($Name).ToString()
    }
}

function Set-RegistryTweak {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        $Value,

        [Parameter(Mandatory)]
        [ValidateSet('String', 'Binary', 'DWord', 'QWord', 'MultiString', 'ExpandString')]
        [string]$Kind
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
    New-ItemProperty -LiteralPath $Path -Name $Name -Value $Value -PropertyType $Kind -Force | Out-Null
}

function Restore-RegistryBackup {
    param(
        [Parameter(Mandatory)]
        [object]$Backup
    )

    if ($Backup.Existed) {
        if (-not (Test-Path -LiteralPath $Backup.Path)) {
            New-Item -Path $Backup.Path -Force | Out-Null
        }
        New-ItemProperty -LiteralPath $Backup.Path -Name $Backup.Name -Value $Backup.Value -PropertyType $Backup.Kind -Force | Out-Null
    }
    else {
        Remove-ItemProperty -LiteralPath $Backup.Path -Name $Backup.Name -ErrorAction SilentlyContinue
    }
}
