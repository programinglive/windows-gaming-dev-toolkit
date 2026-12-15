# Verifies the registry backup/apply/restore round-trip used by
# Apply-Profile.ps1 and Restore-Profile.ps1, against a throwaway HKCU key.
# Safe to run anywhere: it creates and removes its own key.
$ErrorActionPreference = 'Stop'

. "$PSScriptRoot\..\scripts\Common.ps1"

$testRoot = 'HKCU:\Software\ZettlyToolkitTests\RegistryRollback'
$testPath = Join-Path $testRoot 'Tweak'
$valueName = 'HideFileExtProbe'

try {
    # Case 1: value did not exist before apply, so restore must remove it again.
    if (Test-Path -LiteralPath $testPath) {
        Remove-Item -LiteralPath $testPath -Recurse -Force
    }
    $backupNew = Get-RegistryValueBackup -Path $testPath -Name $valueName
    if ($backupNew.Existed) { throw 'case1: backup should report a missing value as not existed' }

    Set-RegistryTweak -Path $testPath -Name $valueName -Value 0 -Kind DWord
    $applied = (Get-ItemProperty -LiteralPath $testPath).PSObject.Properties[$valueName].Value
    if ($applied -ne 0) { throw "case1: expected applied value 0, got $applied" }

    Restore-RegistryBackup -Backup $backupNew
    $afterRestore = (Get-ItemProperty -LiteralPath $testPath).PSObject.Properties[$valueName]
    if ($null -ne $afterRestore) { throw 'case1: value should be removed after restore' }

    # Case 2: value existed before apply, so restore must bring back the original.
    Set-RegistryTweak -Path $testPath -Name $valueName -Value 1 -Kind DWord
    $backupExisting = Get-RegistryValueBackup -Path $testPath -Name $valueName
    if (-not $backupExisting.Existed -or $backupExisting.Value -ne 1 -or $backupExisting.Kind -ne 'DWord') {
        throw 'case2: backup did not capture the existing DWord value 1'
    }

    Set-RegistryTweak -Path $testPath -Name $valueName -Value 0 -Kind DWord
    Restore-RegistryBackup -Backup $backupExisting
    $restored = (Get-ItemProperty -LiteralPath $testPath).PSObject.Properties[$valueName].Value
    if ($restored -ne 1) { throw "case2: expected restored value 1, got $restored" }

    Write-Host 'Registry tweak rollback verification passed (2 cases).' -ForegroundColor Green
}
finally {
    if (Test-Path -LiteralPath $testRoot) {
        Remove-Item -LiteralPath $testRoot -Recurse -Force
    }
}
