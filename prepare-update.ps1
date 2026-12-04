$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$base = 'https://raw.githubusercontent.com/dimabadulin13-gif/automaster-ai/main'
$source = Join-Path $PSScriptRoot 'original-index-81.html'
$swSource = Join-Path $PSScriptRoot 'original-sw-81.js'
$wc = New-Object System.Net.WebClient
$wc.Encoding = $utf8
try {
    $html = $wc.DownloadString("$base/index.html")
    $sw = $wc.DownloadString("$base/sw.js")
} finally { $wc.Dispose() }
function Replace-One([string]$s,[string]$old,[string]$new) {
    $i=$s.IndexOf($old,[StringComparison]::Ordinal)
    if($i -lt 0 -or $s.IndexOf($old,$i+$old.Length,[StringComparison]::Ordinal) -ge 0) { throw ('Unexpected source. No output written. Marker: '+$old.Substring(0,[Math]::Min(75,$old.Length))) }
    return $s.Substring(0,$i)+$new+$s.Substring($i+$old.Length)
}
if (!$html.Contains('AutoMaster 8.1 Stability') -or !$html.Contains('const NETKEY=') -or $html.Contains('modelPhotos8') -or $html.Contains('draftTimer82') -or !$sw.Contains('automaster-v811')) { throw 'Expected existing 8.1 Stability without catalog photos. No update written. Do not overwrite another version.' }
# Back up exact downloaded originals, never overwrite a prior backup.
if(!(Test-Path $source)){[IO.File]::WriteAllText($source,$html,$utf8)}
if(!(Test-Path $swSource)){[IO.File]::WriteAllText($swSource,$sw,$utf8)}
$html=Replace-One $html 'AutoMaster 8.1 Stability' 'AutoMaster 8.2 MAX Dual'
$html=Replace-One $html 'let timed=false,timer,deadline;' 'let timed=false,timer,deadline,first82=null,fullPreview82="",progressTime82=0;'
$html=Replace-One $html 'deadline=setTimeout(()=>{timed=true;ctrl.abort()},180000)' 'deadline=setTimeout(()=>{timed=true;ctrl.abort()},135000)'
$html=Replace-One $html 'timer=setTimeout(()=>{timed=true;ctrl.abort()},95000)' 'timer=setTimeout(()=>{timed=true;ctrl.abort()},body.ping?12000:30000)'
$html=Replace-One $html "net81.backup=j.backupConfigured;" "net81.backup=j.backupConfigured;"
$html=Replace-One $html "net81.ms=Math.round(performance.now()-start)" "net81.ms=Math.round(performance.now()-start);net81.first=first82??j.firstTextMs??null;net81.provider=j.provider||'';net81.quota=j.quota||null"
$html=Replace-One $html "net81.model?'Последняя модель: '+net81.model+' · '+Math.round((net81.ms||0)/1000)+' с':''" "net81.model?'Последняя модель: '+(net81.provider||'')+' '+net81.model+' · '+((net81.ms||0)/1000).toFixed(1)+' с':'',net81.first!=null?'До первого текста: '+(net81.first/1000).toFixed(1)+' с':''"
$html=Replace-One $html "preview=(preview+p.text).slice(-1800);progress81(structured?'Формируется пошаговый план…':'',preview,structured)" "if(first82===null)first82=Math.round(performance.now()-start);preview=(preview+p.text).slice(-1800);if(structured){fullPreview82=(fullPreview82+p.text).slice(0,120000);if(performance.now()-progressTime82>160){progressTime82=performance.now();progress81(structuredProgress82(fullPreview82),'',true)}}else if(performance.now()-progressTime82>80){progressTime82=performance.now();progress81('',preview,false)}"
$html=Replace-One $html "if(typeof j.text!=='string'||!j.text.trim())throw Error('Пустой ответ ИИ.');bubble('user',q,pic);" "if(typeof j.text!=='string'||!j.text.trim())throw Error('Пустой ответ ИИ.');if(j.truncated)throw Error('Ответ достиг лимита. Раздели работу на операции; неполная инструкция не сохранена.');if(!r.finishedAt&&!r.guide?.steps?.length&&!parseGuide(j.text))throw Error('Некорректный формат плана. Повтори запрос.');bubble('user',q,pic);"
$html=Replace-One $html "current.draft81=`$('question').value;persist()" "current.draft81=`$('question').value;queueDraft82()"
# One context pair for follow-ups once a complete guide exists; preserve more for other modes.
$html=Replace-One $html 'history=conversation.slice(-4)' 'history=conversation.slice(r.guide?.steps?.length?-2:-4)'
# Replace duplicate instructions with a compact, format-specific prompt preserving safety checks.
$startGuide='function guideContext(r)'
$endGuide='function parseGuide(t)'
$gi=$html.IndexOf($startGuide,[StringComparison]::Ordinal)
$gj=$html.IndexOf($endGuide,[StringComparison]::Ordinal)
if($gi -lt 0 -or $gj -le $gi -or $html.IndexOf($startGuide,$gi+$startGuide.Length,[StringComparison]::Ordinal) -ge 0 -or $html.IndexOf($endGuide,$gj+$endGuide.Length,[StringComparison]::Ordinal) -ge 0){throw 'Guide source changed. No update written.'}
$guide=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'guide-82.js'),$utf8)
$html=$html.Substring(0,$gi)+$guide+"`n"+$html.Substring($gj)
# Preserve critical image details; compress only unusually large chat photos, not diagnosis originals.
$html=Replace-One $html "let d=c.toDataURL('image/jpeg',.72);photo=d.split(',')[1]" "let d=c.toDataURL('image/jpeg',.72);if(d.length>950000)d=c.toDataURL('image/jpeg',.60);photo=d.split(',')[1]"
$html=Replace-One $html 'Gemini не имеет заводской базы. Не передавай персональные данные клиентов.' 'Gemini и резервный ИИ не имеют заводской базы. Не передавай персональные данные клиентов.'
# Minimize catalog comparison work, preserve sorting and all variants.
$html=Replace-One $html 'return [...remote,...local.filter(x=>!remote.some(y=>norm(y.name)===norm(x.name)))].sort' 'let remoteNames=new Set(remote.map(y=>norm(y.name)));return [...remote,...local.filter(x=>!remoteNames.has(norm(x.name)))].sort'
# Inject after all application functions exist and before the app starts.
$marker = "diagnostics81();window.addEventListener('online',diagnostics81);"
$patch=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'client-82.js'),$utf8)
$html=Replace-One $html $marker ($patch+"`n"+$marker)
$sw=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'sw.js'),$utf8)
# Do not deploy broken code if Node is installed on Windows.
$out=Join-Path $PSScriptRoot 'upload-to-github'
$check=Join-Path $PSScriptRoot 'syntax-check-82.js'
$matches=[regex]::Matches($html,'(?s)<script(?:\s[^>]*)?>(.*?)</script>')
if($matches.Count -ne 1){throw 'Unexpected script count; no files written.'}
[IO.File]::WriteAllText($check,$matches[0].Groups[1].Value,$utf8)
if(Get-Command node -ErrorAction SilentlyContinue){ & node --check $check; if($LASTEXITCODE -ne 0){throw 'JavaScript syntax check failed. No files written.'} }
New-Item -ItemType Directory -Path $out -Force | Out-Null
[IO.File]::WriteAllText((Join-Path $out 'index.html'),$html,$utf8)
[IO.File]::WriteAllText((Join-Path $out 'sw.js'),$sw,$utf8)
Write-Host 'Done. Upload only index.html and sw.js from upload-to-github. Backups saved.'
