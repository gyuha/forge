#!/usr/bin/env node
'use strict';
const fs=require('fs'),os=require('os'),path=require('path'),cp=require('child_process'),assert=require('assert');
const here=__dirname, tmp=fs.mkdtempSync(path.join(os.tmpdir(),'forge-followups-test-'));
const id='fu-123456abcdef', marker=`<!-- followup: ${id} | source: sample | task: 1 | date: 2026-10-20 | status: open | taken: - -->`;
const snapshots=[];
try {
 for(const runtime of ['sh','js']) {
  const cwd=path.join(tmp,runtime);fs.mkdirSync(cwd);
  const run=(name,args=[],code=0)=>{const r=cp.spawnSync(runtime==='sh'?'bash':'node',[path.join(here,`${name}.${runtime}`),...args],{cwd,encoding:'utf8'});assert.equal(r.status,code,`${runtime} ${name}: ${r.stdout} ${r.stderr}`);return r;};
  const ledger=path.join(cwd,'.forge/followups.md');
  run('forge-followups',['list']);assert(!fs.existsSync(ledger));
  const add=['add','--id',id,'--source','sample','--task','1','--date','2026-10-20','--text','Candidate 한글\n\nDetails \\ and "quoted"'];
  run('forge-followups',[...add.slice(0,-1),marker+'\nInjected'],6);assert(!fs.existsSync(ledger));
  run('forge-followups',add);run('forge-followups',['take','--id',id,'--task','2']);
  run('forge-followups',add);assert(fs.readFileSync(ledger,'utf8').includes('status: taken | taken: 2'));
  run('forge-followups',['take','--id',id,'--task','2']);
  run('forge-followups',['take','--id',id,'--task','3'],6);
  run('forge-followups',['dismiss','--id',id],6);
  let before=fs.readFileSync(ledger,'utf8');
  const incoming=path.join(cwd,'incoming.md');fs.writeFileSync(incoming,marker+'\nCandidate\n<!-- followup: broken -->\nbad\n');
  run('forge-followups',['collect','--file',incoming],6);assert.equal(fs.readFileSync(ledger,'utf8'),before);
  fs.writeFileSync(path.join(cwd,'.forge/plan.md'),'<!-- forge-slug: sample -->\n');
  fs.writeFileSync(path.join(cwd,'.forge/STATUS.md'),'status: executed\nverified: pending\nretro: skipped\n');
  fs.writeFileSync(path.join(cwd,'.forge/run.md'),marker+'\nCandidate\n');
  run('forge-done',[],3);assert.equal(fs.readFileSync(ledger,'utf8'),before);
  fs.writeFileSync(path.join(cwd,'.forge/STATUS.md'),'status: executed\nverified: yes\nretro: skipped\n');
  fs.writeFileSync(path.join(cwd,'.forge/run.md'),'<!-- followup: bad -->\nCandidate\n');
  run('forge-done',[],6);assert(fs.existsSync(path.join(cwd,'.forge/plan.md')));assert(!fs.existsSync(path.join(cwd,'.forge/done')));
  fs.writeFileSync(path.join(cwd,'.forge/run.md'),marker+'\nCandidate\n');
  fs.mkdirSync(path.join(cwd,'.forge/retro'));
  const marker2=marker.replace(id,'fu-abcdef123456');
  fs.writeFileSync(path.join(cwd,'.forge/retro/261020-100000-sample.md'),marker2+'\nRetro candidate\n');
  fs.writeFileSync(path.join(cwd,'.forge/retro/261020-100000-other-sample.md'),'<!-- followup: bad -->\nUnrelated\n');
  run('forge-done',['--skip-retro','automatic','--sealed-id','261020-120000']);
  before=fs.readFileSync(ledger,'utf8'); assert(before.includes('Retro candidate')); assert(before.includes('status: taken | taken: 2'));
  run('forge-done',['--slug','sample'],5);assert.equal(fs.readFileSync(ledger,'utf8'),before);
  run('forge-followups',['dismiss','--id','fu-abcdef123456']);run('forge-followups',['collect','--file',path.join(cwd,'.forge/retro/261020-100000-sample.md')]);
  assert(fs.readFileSync(ledger,'utf8').includes('status: dismissed | taken: -'));
  run('forge-followups',['take','--id','fu-abcdef123456','--task','9'],6);
  run('forge-followups',['dismiss','--id','fu-abcdef123456']);
  run('forge-followups',['add','--id','fu-000000000002','--source','후속.후보-수집','--task','-','--date','2026-10-20','--text','한글 slug 후보']);
  for (const invalid of ['../escape','.hidden','a..b','a/b','a\\b','two words','a|b','a>b']) run('forge-followups',['add','--source',invalid,'--text','invalid'],6);
  snapshots.push(fs.readFileSync(ledger,'utf8'));
  // A failed archive leaves collected candidates durable; retry is idempotent.
  fs.writeFileSync(path.join(cwd,'.forge/plan.md'),'<!-- forge-slug: retry -->\n');
  fs.writeFileSync(path.join(cwd,'.forge/STATUS.md'),'status: executed\nverified: yes\nretro: skipped\n');
  fs.writeFileSync(path.join(cwd,'.forge/run.md'),marker.replace(id,'fu-000000000001').replace('source: sample','source: retry')+'\nRetry candidate\n');
  fs.renameSync(path.join(cwd,'.forge/done'),path.join(cwd,'.forge/old-done'));
  fs.writeFileSync(path.join(cwd,'.forge/done'),'blocked archive');
  run('forge-done',[],6);assert(fs.existsSync(path.join(cwd,'.forge/run.md')));
  before=fs.readFileSync(ledger,'utf8');fs.unlinkSync(path.join(cwd,'.forge/done'));
  run('forge-done',[]);assert.equal(fs.readFileSync(ledger,'utf8'),before);
  // Branch resolution isolates the ledger and works from a repository subdirectory.
  const git=(args)=>cp.execFileSync('git',args,{cwd,stdio:'pipe'});
  git(['init','-b','main']);git(['-c','user.name=Test','-c','user.email=test@example.com','commit','--allow-empty','-m','test']);git(['checkout','-b','topic']);
  fs.mkdirSync(path.join(cwd,'sub'));
  const branch=cp.spawnSync(runtime==='sh'?'bash':'node',[path.join(here,`forge-followups.${runtime}`),...add],{cwd:path.join(cwd,'sub'),encoding:'utf8'});
  assert.equal(branch.status,0,branch.stderr);assert(fs.existsSync(path.join(cwd,'.forge/branch/topic/followups.md')));
  assert.equal(fs.readFileSync(ledger,'utf8'),before);
  const generated=run('forge-followups',['add','--root','generated','--source','sample','--text','Generated candidate']).stdout.trim();assert(/^fu-[0-9a-f]{12}$/.test(generated));

 }
 assert.equal(snapshots[0],snapshots[1]);console.log('PASS followups: twins, lazy storage, state transitions, atomic validation, gate-first collection, exact retro, duplicate seal');
 // Follow-up bundles (ADR 261220-152351): optional trailing `| bundle:` field.
 const A='fu-aaaaaaaaaaa1', B='fu-bbbbbbbbbbb2', C='fu-ccccccccccc3';
 const m=(i,extra='')=>`<!-- followup: ${i} | source: sample | task: 1 | date: 2026-10-20 | status: open | taken: -${extra} -->`;
 const legacy=`# Follow-ups\n\n${m(A)}\n- first\n\n${m(B)}\n- second\n\n${m(C)}\n- third\n`;
 const bundleSnapshots=[];
 for(const runtime of ['sh','js']) {
  const cwd=path.join(tmp,'bundle-'+runtime);fs.mkdirSync(path.join(cwd,'.forge'),{recursive:true});
  const run=(args,code=0)=>{const r=cp.spawnSync(runtime==='sh'?'bash':'node',[path.join(here,`forge-followups.${runtime}`),args[0],'--root','.forge',...args.slice(1)],{cwd,encoding:'utf8'});assert.equal(r.status,code,`${runtime} ${args.join(' ')}: ${r.stdout} ${r.stderr}`);return r;};
  const ledger=path.join(cwd,'.forge/followups.md'), read=()=>fs.readFileSync(ledger,'utf8');
  fs.writeFileSync(ledger,legacy);
  // A legacy 6-field ledger is byte-identical after list and a no-op collect.
  run(['list']);run(['collect','--file',ledger]);assert.equal(read(),legacy,`${runtime}: legacy ledger rewritten`);
  // group sets the field on the named entries only.
  run(['group','--bundle','docs-numbers','--id',A,'--id',C]);
  assert.equal(read(),legacy.replace(m(A),m(A,' | bundle: docs-numbers')).replace(m(C),m(C,' | bundle: docs-numbers')),`${runtime}: group changed more than the marker lines`);
  // A 7-field ledger round-trips unchanged.
  let before=read();run(['collect','--file',ledger]);assert.equal(read(),before);
  // Replay never overwrites the ledger's bundle (ledger wins, like status).
  const incoming=path.join(cwd,'incoming.md');fs.writeFileSync(incoming,`${m(A,' | bundle: other')}\n- first\n\n${m(B,' | bundle: -')}\n- second\n`);
  run(['collect','--file',incoming]);assert.equal(read(),before);
  // Invalid bundle tokens and unknown IDs are rejected atomically.
  for(const bad of ['../x','.hidden','a..b','a/b','a\\b','two words','a|b','a>b','']) run(['group','--bundle',bad,'--id',A],6);
  run(['group','--bundle','x','--id',A,'--id','fu-000000000009'],6);assert.equal(read(),before);
  run(['group','--bundle','x'],6);
  // take accepts several IDs and is all-or-nothing.
  run(['take','--id',A,'--id','fu-000000000009','--task','5'],6);assert.equal(read(),before);
  run(['take','--id',A,'--id',C,'--task','5']);
  assert(read().includes(`${A} | source: sample | task: 1 | date: 2026-10-20 | status: taken | taken: 5 | bundle: docs-numbers -->`));
  assert(read().includes(`${C} | source: sample | task: 1 | date: 2026-10-20 | status: taken | taken: 5 | bundle: docs-numbers -->`));
  before=read();run(['take','--id',A,'--id',B,'--task','6'],6);assert.equal(read(),before,`${runtime}: partial take`);
  // `--bundle -` clears the field back to the 6-field form.
  run(['group','--bundle','-','--id',C]);assert(read().includes(`${C} | source: sample | task: 1 | date: 2026-10-20 | status: taken | taken: 5 -->`));
  // add --bundle writes the 7-field form; a `bundle: -` marker is read as no bundle.
  run(['add','--id','fu-ddddddddddd4','--source','sample','--task','1','--date','2026-10-20','--bundle','og-image','--text','fourth']);
  assert(read().includes('fu-ddddddddddd4 | source: sample | task: 1 | date: 2026-10-20 | status: open | taken: - | bundle: og-image -->'));
  run(['add','--source','sample','--bundle','a/b','--text','bad'],6);
  fs.writeFileSync(incoming,`${m('fu-eeeeeeeeeee5',' | bundle: -')}\n- fifth\n`);run(['collect','--file',incoming]);
  assert(read().includes(`${m('fu-eeeeeeeeeee5')}\n- fifth`));
  for(const malformed of [' | bundle: a b',' | bundle: ',' | bundle: x | extra: y',' | bundel: x']) {fs.writeFileSync(incoming,`${m('fu-fffffffffff6',malformed)}\n- bad\n`);before=read();run(['collect','--file',incoming],6);assert.equal(read(),before,`${runtime}: accepted ${malformed}`);}
  bundleSnapshots.push(read());
 }
 assert.equal(bundleSnapshots[0],bundleSnapshots[1]);console.log('PASS followups bundles: legacy byte-preservation, group, 7-field round-trip, replay keeps ledger bundle, multi-ID atomic take, twins');
} finally {fs.rmSync(tmp,{recursive:true,force:true});}
