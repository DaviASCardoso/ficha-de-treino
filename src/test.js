const {chromium}=require('playwright');
(async()=>{
  const b=await chromium.launch();
  const ctx=await b.newContext({viewport:{width:360,height:740},hasTouch:true,isMobile:true,locale:'pt-BR',timezoneId:'America/Sao_Paulo'});
  const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));
  let ok=0,bad=0;const t=(n,c)=>{c?ok++:(bad++,console.log('FAIL',n))};
  // dados antigos (formato v1.3, sem t0/dur/names) devem abrir sem erro
  await p.goto('file:///home/claude/out/index.html');
  await p.evaluate(()=>{seedExamples();D.logs.forEach(l=>{delete l.ex;delete l.names});
    const pl=D.plans[1];D.ses={plan:pl.id,date:TK,open:pl.ex[0].id,ex:{}};pl.ex.forEach(ex=>{D.ses.ex[ex.id]={c:Array(ex.s.length+1).fill(false),w:ex.s.map(()=>[40]),pr:ex.s.map(()=>false)}});
    D.rest={end:Date.now()-99999};save()});
  await p.reload();await p.waitForTimeout(300);
  t('abre na sessão antiga',await p.locator('.stage').count()===1 && await p.locator('.stage.rest').count()===0);
  t('sem elapsed em sessão antiga',await p.locator('#elapsed').count()===0);
  await p.click('.go');t('descanso inicia',await p.locator('.stage.rest').count()===1);
  await p.click('[data-restadd]');const n=await p.textContent('#rest-num');t('+30s '+n,n==='1:30'||n==='1:29');
  await p.evaluate(()=>{D.rest.end=Date.now()+600});await p.waitForTimeout(1200);
  t('descanso termina sozinho',await p.locator('.stage.rest').count()===0 && await p.evaluate(()=>D.rest===null));
  // segurar o + repete
  const before=await p.evaluate(()=>D.ses.ex[plan(D.ses.plan).ex[0].id].w[0][0]);
  const plus=p.locator('.stage [data-dw$=".1"]').first();const bx=await plus.boundingBox();
  await p.mouse.move(bx.x+10,bx.y+10);await p.mouse.down();await p.waitForTimeout(1100);await p.mouse.up();await p.waitForTimeout(150);
  const after=await p.evaluate(()=>D.ses.ex[plan(D.ses.plan).ex[0].id].w[0][0]);t('segurar repete '+before+'>'+after,after>=before+7.5);
  await p.locator('.stage [data-dw$=".-1"]').first().click();const a2=await p.evaluate(()=>D.ses.ex[plan(D.ses.plan).ex[0].id].w[0][0]);t('toque simples depois de segurar',a2===after-2.5);
  // digitar carga
  const inp=p.locator('.stage input').first();await inp.click();
  await inp.fill('33,5');await inp.press('Enter');await p.waitForTimeout(100);
  t('carga digitada',await p.evaluate(()=>D.ses.ex[plan(D.ses.plan).ex[0].id].w[0][0])===33.5);
  // navegação e voltar
  await p.click('[data-go="home"]');await p.click('[data-go="evo"]');await p.click('.evr');t('detalhe evo',await p.locator('#chart').count()===1);
  await p.goBack();await p.waitForTimeout(100);t('voltar pra lista evo',await p.locator('.evr').count()>5);
  await p.click('[data-go="week"]');await p.click('.mini');t('mini volta pro treino',await p.locator('.stage').count()===1);
  // zerar
  await p.click('#reset');await p.click('#reset');t('zerou',await p.evaluate(()=>Object.values(D.ses.ex).every(s=>s.c.every(x=>!x))));
  // finalizar sem nada
  await p.locator('.fin').click();t('não salva vazio',await p.evaluate(()=>!!D.ses));
  // marcar exercício inteiro e finalizar
  await p.click('[data-all]');await p.locator('.fin').click();await p.waitForTimeout(200);
  t('resumo',await p.locator('.fin-hero').count()===1 && await p.evaluate(()=>D.ses===null&&D.rest===null));
  await p.click('[data-go="home"]');t('home feito hoje',(await p.textContent('.hero')).includes('Feito hoje'));
  // ficha: novo treino via importação
  await p.click('[data-go="ficha"]');await p.click('[data-newplan]');await p.click('[data-impopen]');
  await p.fill('#imp-txt','TREINO D\nCorpo inteiro\nDIAS: Ter, Sáb\nLeg press | 4x10\nSupino reto | 12, 10, 8, 6\nElevação lateral | 4x10 | até o máx');
  await p.click('[data-impgo]');await p.click('[data-esave]');await p.waitForTimeout(200);
  t('treino D importado',await p.evaluate(()=>{const d=D.plans.find(x=>x.name==='D');return d&&d.ex.length===3&&d.days.join()==='2,6'&&d.ex[1].n==='Supino reto'}));
  await p.click('[data-export]');t('exporta',(await p.inputValue('#exp-txt')).startsWith('TREINO D'));
  await p.click('[data-edit]');await p.fill('[data-ef="0.s"]','3x15');t('prévia séries',(await p.textContent('#pv-0')).includes('3 séries'));
  await p.goBack();await p.waitForTimeout(100);t('voltar sai da edição',await p.locator('.tabs').count()===1);
  // bi-set no dock
  await p.click('[data-go="home"]');await p.locator('.tile',{hasText:'Pernas'}).click();
  await p.evaluate(()=>{D.ses.open=plan(D.ses.plan).ex[1].id;D.ses.ex[D.ses.open].c[0]=true;D.rest=null;save();render()});
  await p.screenshot({path:'/home/claude/shots/t-biset.png'});
  const dk=await p.locator('.stage').boundingBox();t('dock bi-set cabe '+Math.round(dk.height),dk.height<430);
  const ov=await p.evaluate(()=>document.documentElement.scrollWidth>innerWidth);t('sem rolagem horizontal',!ov);
  console.log('ok',ok,'bad',bad,'errs',errs);
  await b.close();
})();
