@{
    Name = 'GamingDev'

    # Vendor utilities that are not required for Windows, coding, or launching games.
    # Missing services are skipped safely.
    DisableServices = @(
        'cFosSpeedS'
        'EasyTuneEngineService'
        'Gservice'
        'MyService1'
    )

    # Development/emulator services remain installed but start only on demand.
    ManualServices = @(
        'MySQL84'
        'postgresql-x64-14'
        'postgresql-x64-18'
        'pgagent-pg18'
        'MuMuPlayerRemoteService'
    )

    # These services are stopped while applying the gaming-focused profile.
    StopServices = @(
        'cFosSpeedS'
        'EasyTuneEngineService'
        'Gservice'
        'MyService1'
        'MySQL84'
        'postgresql-x64-14'
        'postgresql-x64-18'
        'pgagent-pg18'
        'MuMuPlayerRemoteService'
    )

    Startup = @{
        HKCU = @(
            'Docker Desktop'
            'MuMuPlayerGlobal'
            'GoogleChromeAutoLaunch_*'
            'CometUpdaterTaskUser*'
        )
        HKLM = @(
            'Gigabyte Speed'
        )
    }

    ScheduledTaskPatterns = @(
        '\EasyTune*'
        '\GraphicsCardEngine'
        '\SIV*'
    )

    # Registry tweaks are backed up before applying and restored by
    # Restore-Profile.ps1, same as services, startup values, and tasks.
    RegistryTweaks = @(
        @{
            # Show known file extensions in Explorer (0 = show, 1 = hide).
            Path  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
            Name  = 'HideFileExt'
            Value = 0
            Kind  = 'DWord'
        }
    )

    DevServicePatterns = @(
        'MySQL*'
        'postgresql-*'
        'pgagent-*'
    )

    GameCompatibility = @{
        DeviceNamePatterns = @(
            '*MuMuPlayer*Virtual Display*'
        )
        Services = @(
            'MuMuPlayerRemoteService'
            'SbieSvc'
        )
    }
}
