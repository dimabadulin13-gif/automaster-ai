$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$utf8=New-Object System.Text.UTF8Encoding($false)
$base='https://raw.githubusercontent.com/dimabadulin13-gif/automaster-ai/main'
$wc=New-Object System.Net.WebClient
$wc.Encoding=$utf8
try{$html=$wc.DownloadString("$base/index.html");$sw=$wc.DownloadString("$base/sw.js")}finally{$wc.Dispose()}
function One([string]$s,[string]$old,[string]$new){$i=$s.IndexOf($old,[StringComparison]::Ordinal);if($i -lt 0 -or $s.IndexOf($old,$i+$old.Length,[StringComparison]::Ordinal) -ge 0){throw ('Unexpected marker: '+$old.Substring(0,[Math]::Min($old.Length,100)))};return $s.Substring(0,$i)+$new+$s.Substring($i+$old.Length)}
if(!$html.Contains('AutoMaster 9.0 MAX Dual') -or !$html.Contains('function packCard9(') -or $html.Contains('openRecord901') -or !$sw.Contains("const CACHE='automaster-v900'")){throw 'Expected original 9.0 Repair Engine / v900. Do not overwrite other versions.'}
if(!(Test-Path 'original-index-90.html')){[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'original-index-90.html'),$html,$utf8)}
if(!(Test-Path 'original-sw-90.js')){[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'original-sw-90.js'),$sw,$utf8)}
$html=One $html 'AutoMaster 9.0 MAX Dual' 'AutoMaster 9.0.1 MAX Dual'
$html=One $html 'body.ping?12000:30000' "body.ping?12000:body.context?.includes('JSON-объект')?60000:30000"
$html=One $html 'deadline=setTimeout(()=>{timed=true;ctrl.abort()},135000)' 'deadline=setTimeout(()=>{timed=true;ctrl.abort()},150000)'
$html=One $html 'let timed=false,timer,deadline,first82=null,fullPreview82="",progressTime82=0;' 'let timed=false,timer,deadline,first82=null,fullPreview82="",progressTime82=0,received901=false;'
$html=One $html "signal:ctrl.signal,cache:'no-store'});arm();let j;" "signal:ctrl.signal,cache:'no-store'});received901=true;arm();let j;"
$html=One $html "if(timed)e=Error('Сервер не ответил вовремя. Повтори запрос.');" "if(timed)e=Error((received901?'Поток ответа остановился или превышено время генерации. ':'Нет ответа от сервера. Проверь сеть и VPN. ')+Math.round((performance.now()-start)/1000)+' с. Повтори одну операцию.');"
$marker="diagnostics81();window.addEventListener('online',diagnostics81);"
$patch=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'client-fix.js'),$utf8)
$html=One $html $marker ($patch+"`n"+$marker)
$sw=One $sw "const CACHE='automaster-v900'" "const CACHE='automaster-v901'"
$matches=[regex]::Matches($html,'(?s)<script(?:\s[^>]*)?>(.*?)</script>')
if($matches.Count -ne 1){throw 'Unexpected script count'}
$check=Join-Path $PSScriptRoot 'syntax-check-901.js'
[IO.File]::WriteAllText($check,$matches[0].Groups[1].Value,$utf8)
if(Get-Command node -ErrorAction SilentlyContinue){& node --check $check;if($LASTEXITCODE -ne 0){throw 'JavaScript syntax check failed; no upload generated'}}else{Write-Warning 'Node not found: full JavaScript syntax check skipped.'}
$out=Join-Path $PSScriptRoot 'upload-to-github'
New-Item -ItemType Directory -Path $out -Force|Out-Null
[IO.File]::WriteAllText((Join-Path $out 'index.html'),$html,$utf8)
[IO.File]::WriteAllText((Join-Path $out 'sw.js'),$sw,$utf8)
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'worker.js') -Destination (Join-Path $out 'worker.js') -Force
Write-Host 'Done. Upload index.html, sw.js, worker.js from upload-to-github only. Backups saved.'
