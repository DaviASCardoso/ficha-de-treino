const {chromium}=require('playwright');
(async()=>{
  const b=await chromium.launch();
  const ctx=await b.newContext({viewport:{width:360,height:740},hasTouch:true,isMobile:true,locale:'pt-BR'});
  const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));
  await p.addInitScript(()=>{window.__n={end:0,calls:[]};window.Android={startTimer(s){__n.calls.push(['old',s]);__n.end=Date.now()+s*1000},
    startRest(s,t,x,c){__n.calls.push([s,t,x,c]);__n.end=Date.now()+s*1000},cancelTimer(){__n.calls.push(['cancel']);__n.end=0},restEnd(){return String(__n.end>Date.now()?__n.end:0)}}});
  let ok=0,bad=0;const t=(n,c)=>{c?ok++:(bad++,console.log('FAIL',n))};
  await p.goto('file:///home/claude/out/index.html');
  await p.evaluate(()=>{seedExamples();D.logs.forEach(l=>delete l.ex);save()});await p.reload();
  await p.click('.hero [data-start]');await p.click('.go');
  const c=await p.evaluate(()=>__n.calls.at(-1));console.log(JSON.stringify(c));
  t('nativo recebe título, texto e cor',c[0]===60&&/A seguir/.test(c[1])&&/reps|Aquecimento/.test(c[2])&&/^#/.test(c[3]));
  // +30 s pela notificação
  await p.evaluate(()=>{__n.end+=30000});await p.waitForTimeout(1400);
  const n=await p.textContent('#rest-num');t('página acompanha +30 s da notificação '+n,/^1:2[5-9]$/.test(n));
  // pular pela notificação
  await p.evaluate(()=>{__n.end=0});await p.waitForTimeout(1400);
  t('página acompanha o pular da notificação',await p.locator('.stage.rest').count()===0&&await p.evaluate(()=>D.rest===null));
  // escolher uma série pelo círculo e desmarcar
  await p.click('.chp >> nth=0');t('série marcada vira desmarcar',(await p.textContent('.go')).includes('Desmarcar'));
  await p.click('.go');t('desmarcou',await p.evaluate(()=>D.ses.ex[plan(D.ses.plan).ex[0].id].c[0]===false));
  await p.click('.chp >> nth=3');t('pula pra série 3',(await p.textContent('.st-h small')).includes('série 3'));
  await p.click('.exr >> nth=2');t('troca de exercício pelo toque na lista',(await p.textContent('.st-h b')).length>3&&(await p.textContent('.st-h small')).includes('Exercício 3'));
  console.log('ok',ok,'bad',bad,'errs',errs);await b.close();
})();
