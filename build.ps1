[CmdletBinding()]
param([string]$OutputDirectory, [string]$FontDirectory)
$ErrorActionPreference = 'Stop'
if (-not $OutputDirectory) { $OutputDirectory = Join-Path $PSScriptRoot ('build-output/build-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + ([guid]::NewGuid().ToString('N').Substring(0,6))) }
$Source = Join-Path $PSScriptRoot 'latex'
$Work = Join-Path (Join-Path $PSScriptRoot 'build') ([guid]::NewGuid().ToString('N'))
$Target = [IO.Path]::GetFullPath($OutputDirectory)
$XeLaTeX = (Get-Command xelatex -CommandType Application -ErrorAction Stop).Source
$null = New-Item -Path $Work,$Target -ItemType Directory -Force
$OldTexInputs = $env:TEXINPUTS
$OldFontConfig = $env:FONTCONFIG_FILE
try {
    if ($FontDirectory) {
        $FontRoot = Get-Item -LiteralPath $FontDirectory
        if (-not $FontRoot.PSIsContainer) { throw 'FontDirectory must name a directory.' }
        $Dir = [Security.SecurityElement]::Escape($FontRoot.FullName.Replace('\', '/'))
        $Cache = [Security.SecurityElement]::Escape($Work.Replace('\', '/'))
        $Config = Join-Path $Work 'fonts.conf'
        [IO.File]::WriteAllText($Config, ('<?xml version="1.0"?><fontconfig><dir>{0}</dir><cachedir>{1}</cachedir></fontconfig>' -f $Dir,$Cache))
        $env:FONTCONFIG_FILE = $Config
    }
    $env:TEXINPUTS = '.;./figures;'
    Push-Location -LiteralPath $Source
    try {
        for ($Pass = 1; $Pass -le 3; $Pass++) {
            $Log = Join-Path $Work "pass-$Pass.txt"
            & $XeLaTeX -no-shell-escape -recorder -halt-on-error -file-line-error -interaction=nonstopmode "-output-directory=$Work" main.tex *> $Log
            if ($LASTEXITCODE -ne 0) {
                Get-Content -LiteralPath $Log -Tail 34
                throw "XeLaTeX pass $Pass failed ($LASTEXITCODE)."
            }
        }
    } finally { Pop-Location }
    $Out = Join-Path $Target '计算机操作系统（第4版）.pdf'
    $Python = (Get-Command python -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
    & $Python (Join-Path $PSScriptRoot 'book-info/merge.py') (Join-Path $Work 'main.pdf') $Out
    if ($LASTEXITCODE -ne 0) { throw 'Unable to add the project information page.' }
    Get-Item -LiteralPath $Out
} finally {
    $env:TEXINPUTS = $OldTexInputs
    $env:FONTCONFIG_FILE = $OldFontConfig
}
