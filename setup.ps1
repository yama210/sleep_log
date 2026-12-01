$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

function Invoke-Docker {
    param([string[]]$DockerArgs)
    & docker @DockerArgs
    if ($LASTEXITCODE -ne 0) {
        throw "Docker command failed (exit $LASTEXITCODE): docker $($DockerArgs -join ' ')"
    }
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw 'Docker is not installed or is not on PATH.'
}

Write-Host 'Checking Docker Desktop...'
Invoke-Docker -DockerArgs @('info', '--format', '{{.OSType}}')
Invoke-Docker -DockerArgs @('compose', 'config', '--quiet')

Write-Host 'Building the Rails development image...'
Invoke-Docker -DockerArgs @('compose', 'build', 'rails')

if (-not (Test-Path -LiteralPath 'Gemfile')) {
    Write-Host 'Generating the Rails application...'
    Invoke-Docker -DockerArgs @(
        'compose', 'run', '--rm', '--no-deps', 'rails',
        'rails', 'new', '.', '--name=sleep_log', '--database=mysql',
        '--skip-bundle', '--skip-git', '--skip-docker', '--skip-kamal',
        '--template=/app/docker/rails-template.rb'
    )
}

if (-not (Test-Path -LiteralPath 'bin/rails')) {
    throw 'Rails generation is incomplete. Check the generator output before continuing.'
}

Write-Host 'Installing gems...'
Invoke-Docker -DockerArgs @('compose', 'run', '--rm', '--no-deps', 'rails', 'bundle', 'install')

Write-Host 'Preparing MySQL databases...'
Invoke-Docker -DockerArgs @('compose', 'run', '--rm', 'rails', 'bin/rails', 'db:prepare')

Write-Host 'Starting Rails...'
Invoke-Docker -DockerArgs @('compose', 'up', '-d')

Write-Host 'Waiting for Rails to respond...'
$ready = $false
for ($attempt = 0; $attempt -lt 30; $attempt++) {
    try {
        $response = Invoke-WebRequest -Uri 'http://127.0.0.1:3000/up' -UseBasicParsing -TimeoutSec 3
        if ($response.StatusCode -eq 200) {
            $ready = $true
            break
        }
    } catch {
        Start-Sleep -Seconds 2
    }
}

if (-not $ready) {
    Invoke-Docker -DockerArgs @('compose', 'logs', '--tail', '80', 'rails')
    throw 'Rails did not become ready. Check the logs above.'
}

Invoke-Docker -DockerArgs @('compose', 'ps')
Write-Host 'Setup complete: http://localhost:3000'
