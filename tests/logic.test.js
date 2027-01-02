'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const L=require('../site/logic.js');
const input={priority:'High',asset:'sl-101',zone:'North',fault:'Not working',details:'Light stays off after dusk'};
const now='2030-05-20T10:00:00.000Z';
test('creates normalized open report without mutating source',()=>{const old=[];const next=L.report(old,input,'1',now);assert.equal(old.length,0);assert.equal(next[0].asset,'SL-101');assert.equal(next[0].status,'open');assert.equal(next[0].createdAt,now);});
test('rejects duplicate open asset regardless of case',()=>{const r=L.report([],input,'1',now);assert.throws(()=>L.report(r,{...input,asset:'SL-101'},'2',now),/already exists/);});
test('allows another asset in the same zone',()=>{const r=L.report([],input,'1',now);assert.equal(L.report(r,{...input,asset:'SL-102'},'2',now).length,2);});
test('resolves a report and permits a later report for the asset',()=>{const r=L.resolve(L.report([],input,'1',now),'1',now);assert.equal(r[0].resolvedAt,now);const next=L.report(r,input,'2',now);assert.deepEqual(L.totals(next),{total:2,open:1,resolved:1});});
test('rejects invalid form inputs',()=>{for(const bad of [{asset:'101'},{zone:'Unknown'},{fault:'Unknown'},{details:' '},{details:'x'.repeat(121)}])assert.throws(()=>L.report([],{...input,...bad},'1',now));});
test('rejects duplicate report IDs and invalid report timestamps',()=>{const r=L.report([],input,'1',now);assert.throws(()=>L.report(r,{...input,asset:'SL-102'},'1',now),/ID/);assert.throws(()=>L.report([],input,'2','invalid'),/timestamp/);});
test('filters reports and rejects unknown or resolved report resolution',()=>{const r=L.resolve(L.report([],input,'1',now),'1',now);assert.equal(L.filter(r,'resolved').length,1);assert.equal(L.filter(r,'open').length,0);assert.throws(()=>L.resolve(r,'1',now));assert.throws(()=>L.resolve(r,'missing',now));});

for(const [priority,deadline] of [['High','2030-05-20T14:00:00.000Z'],['Medium','2030-05-21T10:00:00.000Z'],['Low','2030-05-23T10:00:00.000Z']])
 test(priority+' deadline',()=>{assert.equal(L.report([],{...input,priority},'1',now)[0].deadline,deadline);});
test('rejects missing or unknown priority',()=>{for(const priority of [undefined,'','Urgent'])assert.throws(()=>L.report([],{...input,priority},'1',now),/priority/);});
test('keeps V1 records usable',()=>{const old=[{id:'a',asset:'SL-200',status:'open'}];const r=L.resolve(old,'a',now);assert.equal(r[0].status,'resolved');assert.equal(r[0].priority,undefined);});
test('deliberate failure demo',()=>{assert.equal(1,2);});
