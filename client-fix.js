// 9.0.1: preserve old failed drafts, use one request per selected service operation.
const openRecord901=openRecord;
openRecord=function(r){
 if(r&&!r.pack9&&!r.parent9&&!r.finishedAt&&r.data?.job==='Комплексное ТО'&&Array.isArray(r.data.tasks)&&r.data.tasks.length&&!r.guide&&!r.workText&&!r.answer&&!r.messages?.length&&!r.completed?.length&&!r.serviceDone?.length){
  r.pack9=true;persist();
 }
 return openRecord901(r);
};
const ask901=ask;
ask=async function(){if(current?.pack9&&screen==='assistant'){status('aiStatus','Выбери одну операцию из списка комплексного ТО.');return}return ask901()};
$('askAI').onclick=ask;
