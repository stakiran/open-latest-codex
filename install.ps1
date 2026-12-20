param([string]$CodexHome = (Join-Path $HOME '.codex'))
$ErrorActionPreference = 'Stop'
$hook = Join-Path $CodexHome 'hooks.json'
$script = Join-Path $CodexHome 'save-answer.ps1'
$body = @'
$ErrorActionPreference = 'Stop'
[Console]::InputEncoding = [Text.Encoding]::UTF8
$msg = ([Console]::In.ReadToEnd() | ConvertFrom-Json -DateKind String).last_assistant_message
if (![string]::IsNullOrWhiteSpace($msg)) {
    $folder = Join-Path $PSScriptRoot 'answers'
    [void][IO.Directory]::CreateDirectory($folder)
    $mutex = [Threading.Mutex]::new($false, 'Local\CodexAnswerWriter7194')
    try { $locked = $mutex.WaitOne(10000) } catch [Threading.AbandonedMutexException] { $locked = $true }
    if (!$locked) { throw 'Answer writer timeout' }
    try {
        $stamp = [datetime]::Now.ToString('yyMMdd-HHmmss',[cultureinfo]::InvariantCulture)
        $file = Join-Path $folder "$stamp.md"
        $i = 1
        while ([IO.File]::Exists($file)) {
            $file = Join-Path $folder ("{0}-{1:D2}.md" -f $stamp,$i++)
        }
        [IO.File]::WriteAllText($file,$msg)
        $tmp = Join-Path $folder ([IO.Path]::GetRandomFileName())
        [IO.File]::Copy($file,$tmp)
        [IO.File]::Move($tmp,(Join-Path $folder 'latest.md'),$true)
    } finally { $mutex.ReleaseMutex(); $mutex.Dispose() }
}
'{}'
'@
$command = 'pwsh.exe -NoProfile -NonInteractive -File "' + $script + '"'
$config = @{hooks=@{Stop=@(@{hooks=@(@{type='command';command=$command})})}} | ConvertTo-Json -Depth 9
[void][IO.Directory]::CreateDirectory($CodexHome)
foreach ($pair in @(@($script,$body),@($hook,$config))) {
    if ((Test-Path -LiteralPath $pair[0]) -and [IO.File]::ReadAllText($pair[0]) -cne $pair[1]) { throw "Already exists: $($pair[0])" }
}
foreach ($pair in @(@($script,$body),@($hook,$config))) {
    if (!(Test-Path -LiteralPath $pair[0])) {
        $stream = [IO.File]::Open($pair[0],'CreateNew','Write')
        try { $stream.Write([Text.Encoding]::UTF8.GetBytes($pair[1])) } finally { $stream.Dispose() }
    }
}
Write-Host 'Restart Codex and trust the Stop hook via /hooks.'
