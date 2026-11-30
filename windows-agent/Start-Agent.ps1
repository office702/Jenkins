$ErrorActionPreference = 'Stop'
$java = Join-Path $PSScriptRoot 'java-21/bin/java.exe'
$agent = Join-Path $PSScriptRoot 'agent.jar'
$work = Join-Path $PSScriptRoot 'work'
$secret = Join-Path $env:LOCALAPPDATA 'Jenkins/audio-windows/agent.secret'
$controllerUrl = $env:JENKINS_CONTROLLER_URL
if ([string]::IsNullOrWhiteSpace($controllerUrl)) {
    $urlFile = Join-Path $PSScriptRoot 'jenkins-url.txt'
    if (!(Test-Path -LiteralPath $urlFile -PathType Leaf)) {
        throw "Set JENKINS_CONTROLLER_URL or configure $urlFile."
    }
    $controllerUrl = (Get-Content -Raw -LiteralPath $urlFile).Trim()
}
if ([string]::IsNullOrWhiteSpace($controllerUrl)) {
    throw 'The Jenkins controller URL is empty.'
}

foreach ($path in $java, $agent, $secret) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Missing Jenkins agent file: $path"
    }
}

& $java -jar $agent -url $controllerUrl -name 'audio-windows' -webSocket -secret "@$secret" -workDir $work
exit $LASTEXITCODE
