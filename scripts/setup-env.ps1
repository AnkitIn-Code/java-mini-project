# Sets JAVA_HOME and MAVEN_HOME for this repository (current PowerShell session only)
$ErrorActionPreference = 'Stop'

$proj = Split-Path $PSScriptRoot -Parent
$tools = Join-Path $proj 'tools'

if (-not (Test-Path $tools)) {
  throw "Tools folder not found: $tools. Please ensure the portable JDK and Maven are installed under 'tools'."
}

# Find JDK 21 under tools
$jdkDir = Get-ChildItem -Path $tools -Directory |
  Where-Object { $_.Name -like 'jdk-21*' -or $_.Name -like 'jdk*21*' } |
  Sort-Object Name -Descending |
  Select-Object -First 1

if (-not $jdkDir) {
  throw "JDK 21 not found under $tools. Expected a folder like 'jdk-21.0.9+10'."
}

# Find Maven under tools
$mvnDir = Get-ChildItem -Path $tools -Directory |
  Where-Object { $_.Name -like 'apache-maven-*' } |
  Sort-Object Name -Descending |
  Select-Object -First 1

if (-not $mvnDir) {
  throw "Apache Maven not found under $tools. Expected a folder like 'apache-maven-3.9.4'."
}

$env:JAVA_HOME = $jdkDir.FullName
$env:MAVEN_HOME = $mvnDir.FullName
$env:PATH = "$($env:MAVEN_HOME)\bin;$($env:JAVA_HOME)\bin;$env:PATH"

Write-Host "JAVA_HOME = $env:JAVA_HOME" -ForegroundColor Green
Write-Host "MAVEN_HOME = $env:MAVEN_HOME" -ForegroundColor Green

# Quick sanity
& "$env:MAVEN_HOME\bin\mvn.cmd" -version | Write-Host
& java -version 2>&1 | Write-Host
