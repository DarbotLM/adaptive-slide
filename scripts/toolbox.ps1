#Requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('Help', 'Install', 'Check', 'Launch')]
    [string]$Action = 'Help',
    [ValidateRange(1, 65535)]
    [int]$Port = 18224
)

$ErrorActionPreference = 'Stop'

function Invoke-Checked([string]$Program, [string[]]$Arguments) {
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$Program exited with code $LASTEXITCODE."
    }
}

Push-Location (Split-Path $PSScriptRoot -Parent)
try {

    switch ($Action) {
        Help {
            Write-Output 'Adaptive Slide toolbox. Install restores locked npm dependencies. Check validates decks, builds the viewer, and tests rendering. Launch builds and serves the MCP app on loopback.'
        }
        Install {
            Invoke-Checked npm @('ci', '--allow-remote=all')
        }
        Check {
            Invoke-Checked npm @('run', 'validate')
            Invoke-Checked npm @('run', 'build')
            Invoke-Checked npm @('test')
        }
        Launch {
            Invoke-Checked npm @('run', 'build')
            $previousPort = $env:PORT
            $previousHost = $env:ADAPTIVE_SLIDE_HOST
            try {
                $env:PORT = "$Port"
                $env:ADAPTIVE_SLIDE_HOST = '127.0.0.1'
                Invoke-Checked npm @('run', 'serve')
            } finally {
                $env:PORT = $previousPort
                $env:ADAPTIVE_SLIDE_HOST = $previousHost
            }
        }
    }

} finally {
    Pop-Location
}
