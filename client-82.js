let draftTimer82;
function flushDraft82(){clearTimeout(draftTimer82);draftTimer82=null;persist()}
function queueDraft82(){clearTimeout(draftTimer82);draftTimer82=setTimeout(flushDraft82,400)}
window.addEventListener('pagehide',()=>{if(draftTimer82)flushDraft82()});
document.addEventListener('visibilitychange',()=>{if(document.visibilityState==='hidden'&&draftTimer82)flushDraft82()});
// Debounced catalogue search; the original renderer and selectors remain unchanged.
let pickerTimer82;
$('catalogSearch').oninput=()=>{clearTimeout(pickerTimer82);pickerTimer82=setTimeout(()=>{if(screen==='picker')renderPicker()},100)};
// Cache brand requests within this page, including requests already in progress.
const fetchBrandOriginal82=fetchBrand, pendingBrands82=new Map();
fetchBrand=function(b){const k=slug(canonical(b));if(pendingBrands82.has(k))return pendingBrands82.get(k);const task=fetchBrandOriginal82(b).finally(()=>pendingBrands82.delete(k));pendingBrands82.set(k,task);return task};
// Reuse sorted merged models until the underlying data or brand changes.
let modelMemo82;
const modelOptionsOriginal82=modelOptions;
modelOptions=function(){if(modelMemo82&&modelMemo82.brand===vehicle.brand&&modelMemo82.remote===brandData)return modelMemo82.result;const result=modelOptionsOriginal82();modelMemo82={brand:vehicle.brand,remote:brandData,result};return result};
const generationGroupsOriginal82=generationGroups,genMemo82=new WeakMap();
generationGroups=function(){if(!chosenModel||typeof chosenModel!=='object')return generationGroupsOriginal82();if(!genMemo82.has(chosenModel))genMemo82.set(chosenModel,generationGroupsOriginal82());return genMemo82.get(chosenModel)};
// Only show progress of complete step titles, never actionable partial JSON.
function structuredProgress82(text){const titles=[];const re=/"title"\s*:\s*"((?:[^"\\]|\\.)*)"/g;for(const m of text.matchAll(re)){try{titles.push(JSON.parse('"'+m[1]+'"'))}catch{}}return titles.length>1?'Формируется инструкция · '+(titles.length-1)+' шаг(а) в черновике. Дождись полной проверки формата.':'Формируется инструкция…';}
// A small connection warm-up (no credentials or AI generation).
if(navigator.onLine){const hint=document.createElement('link');hint.rel='preconnect';hint.href=URL;hint.crossOrigin='anonymous';document.head.append(hint)}
