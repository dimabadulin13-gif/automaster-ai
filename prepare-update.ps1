$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$source = Join-Path $PSScriptRoot 'original-index.html'
if (!(Test-Path $source)) {
    Write-Host 'Downloading current AutoMaster from GitHub...'
    $wc = New-Object System.Net.WebClient
    $wc.Encoding = $utf8
    try { $html = $wc.DownloadString('https://raw.githubusercontent.com/dimabadulin13-gif/automaster-ai/main/index.html') } finally { $wc.Dispose() }
    [IO.File]::WriteAllText($source, $html, $utf8)
} else { $html = [IO.File]::ReadAllText($source, $utf8) }
function Replace-One([string]$s,[string]$old,[string]$new) {
    $i=$s.IndexOf($old,[StringComparison]::Ordinal)
    if($i -lt 0 -or $s.IndexOf($old,$i+$old.Length,[StringComparison]::Ordinal) -ge 0) { throw ('Unexpected source. No output written. Marker: '+$old.Substring(0,[Math]::Min(70,$old.Length))) }
    return $s.Substring(0,$i)+$new+$s.Substring($i+$old.Length)
}
if (!$html.Contains('AutoMaster 8.0') -or $html.Contains('const NETKEY=')) { throw 'Expected an unpatched AutoMaster 8.0 source. No files replaced.' }
$begin='let activeController=null;async function request(body,code=access)'
$end='function setBusy(v)'
$i=$html.IndexOf($begin,[StringComparison]::Ordinal)
if($i -lt 0) { throw 'Request function not found.' }
$j=$html.IndexOf($end,$i,[StringComparison]::Ordinal)
if($j -lt 0) { throw 'End of request function not found.' }
$patch=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'client-patch.js'),$utf8)
$html=$html.Substring(0,$i)+$patch+"`n"+$html.Substring($j)
$html=Replace-One $html '<p id="connectionStatus" class="status" role="status"></p>' '<p id="connectionStatus" class="status" role="status"></p><pre id="net81" class="notice" style="white-space:pre-wrap;overflow-wrap:anywhere;font-family:inherit" aria-live="polite"></pre>'
$html=Replace-One $html 'go(''home'');if(''serviceWorker''in navigator' 'diagnostics81();window.addEventListener(''online'',diagnostics81);window.addEventListener(''offline'',diagnostics81);go(''home'');if(''serviceWorker''in navigator'
$html=Replace-One $html 'let r=current,v=session,pic=photo,history=conversation.slice(-6)' 'let r=current,v=session,pic=photo,history=conversation.slice(-4)'
$html=Replace-One $html 'parts:[{text:m.text.slice(0,50000)}]' 'parts:[{text:m.text.length>14000?m.text.slice(0,7000)+''\n[сокращённая история]\n''+m.text.slice(-7000):m.text}]'
$html=Replace-One $html 'let d=c.toDataURL(''image/jpeg'',.8);' 'let d=c.toDataURL(''image/jpeg'',.72);'
$html=Replace-One $html 'AutoMaster 8.0 · Каталог:' 'AutoMaster 8.1 Stability · Каталог:'
# Preserve unfinished text in the repair record, not photos or access codes.
$html=Replace-One $html 'else if(r.answer)bubble(''model'',r.answer);$(''question'').value='''';clearPhoto();' 'else if(r.answer)bubble(''model'',r.answer);$(''question'').value=r.draft81||'''';clearPhoto();'
$html=Replace-One $html 'setBusy(true);startWaiting();status(''aiStatus'','''');' 'r.draft81=q;persist();setBusy(true);startWaiting();status(''aiStatus'','''');'
$html=Replace-One $html 'let ok=persist();renderWork();if(!first)' 'delete r.draft81;let ok=persist();renderWork();if(!first)'
$html=Replace-One $html '$(''askAI'').onclick=ask;$(''question'').onkeydown' '$(''askAI'').onclick=ask;$(''question'').addEventListener(''input'',()=>{if(current&&!busy){current.draft81=$(''question'').value;persist()}});$(''question'').onkeydown'
# Catalog only: keep the repair illustration search (commons8) and all camera features.
$html=Replace-One $html "root.className=step===0?'brands':step===4?'years':[1,2].includes(step)?'vehicle-grid8':'';" "root.className=step===0?'brands':step===4?'years':'';"
$html=Replace-One $html "if(step===1)bar.append(button(pro.modelPhotos8===false?'Фото: выкл.':'Фото: вкл.','',()=>{pro.modelPhotos8=pro.modelPhotos8===false;savePro();renderPicker()}));" ''
$html=Replace-One $html 'const photoCache8=new Map(),photoQueue8=[];let activePhotos8=0;' 'const photoCache8=new Map();'
function Remove-Between([string]$s,[string]$begin,[string]$end,[string]$replacement='') {
    $i=$s.IndexOf($begin,[StringComparison]::Ordinal)
    if($i -lt 0 -or $s.IndexOf($begin,$i+$begin.Length,[StringComparison]::Ordinal) -ge 0) { throw ('Unexpected catalog source: '+$begin) }
    $j=$s.IndexOf($end,$i+$begin.Length,[StringComparison]::Ordinal)
    if($j -lt 0 -or $s.IndexOf($end,$j+$end.Length,[StringComparison]::Ordinal) -ge 0) { throw ('Unexpected catalog end: '+$end) }
    return $s.Substring(0,$i)+$replacement+$s.Substring($j)
}
$html=Remove-Between $html 'function photoWords8(s)' 'async function commons8(q,limit=6)'
$catalogList=@'
function vehicleCard8(label,obj){let b=button('','choice',()=>{manualDecade8=null;pick(label,obj)}),t=node('span',label);if(step===2)t.append(node('small',span8(obj?.variants)||'Годы не указаны'));else if(filterYear8&&!((obj?.generations||[]).some(knownRange8)||knownRange8(obj)))t.append(node('small','Год не подтверждён'));b.append(t,node('span','›','muted'));return b}
'@
$html=Remove-Between $html 'function photoMatch8(p,spec)' 'async function decodeVIN8(value)' ($catalogList+"`n")
$html=Replace-One $html 'AutoMaster 8.1 Stability · Каталог:' 'AutoMaster 8.1 Stability · Каталог без фото:'
# Guard against accidentally removing the shared image-search helper used in repair steps.
if (!$html.Contains('async function commons8(q,limit=6)') -or !$html.Contains('await commons8(q,8)') -or !$html.Contains('async function vision7(') -or $html.Contains('modelPhotos8') -or $html.Contains('box.load8')) { throw 'Catalog/repair image separation check failed. No files replaced.' }
$out=Join-Path $PSScriptRoot 'upload-to-github'
[IO.Directory]::CreateDirectory($out)|Out-Null
[IO.File]::WriteAllText((Join-Path $out 'index.html'),$html,$utf8)
Copy-Item (Join-Path $PSScriptRoot 'sw.js') (Join-Path $out 'sw.js') -Force
Write-Host 'Done. Upload only index.html and sw.js from upload-to-github. Original saved in original-index.html.' -ForegroundColor Green
