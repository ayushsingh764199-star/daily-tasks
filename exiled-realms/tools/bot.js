window.bot={log:[],sim:0,stuck:0,lp:[0,0],side:0,deaths:0,tms:{}};
window.botRun=(secs)=>{const B=bot,g=G,hy=Math.hypot;const wr=(a,b)=>{let d=(a-b)%(2*Math.PI);return d>Math.PI?d-2*Math.PI:d<-Math.PI?d+2*Math.PI:d};
for(let i=0;i<secs*60;i++){const S=g.S,P=g.P;B.sim+=1/60;if(g.state==='talk'){const b=[...document.querySelectorAll('#talk button')];b[b.length-1].click();continue}
if(g.state==='menu'){const m=document.querySelector('#menu');const x=m.querySelector('[data-a="pick:kael"]')||m.querySelector('[data-a=fight]')||m.querySelector('[data-a=back]');x.click();continue}
g.step(1/60);if(P.dead){if(!B.dd){B.dd=1;B.deaths++;B.log.push('died at '+g.Q.id+' t='+B.sim.toFixed(0)+' lvl '+S.level)}continue}B.dd=0;
if(B.step!==S.step){B.log.push(`${B.sim.toFixed(0)}s -> ${g.Q.id} level ${S.level} gold ${S.gold}`);B.step=S.step;if(S.step>=10)return'done'}
g.input.x=g.input.y=0;const boss=g.boss;if(boss&&boss.over)continue;let T=null;const seals=boss?.seals.filter(s=>s.hp>0)||[];const near=g.foes.filter(f=>f.hp>0&&f.awake&&f.type!=='boss'&&hy(f.pos.x-P.pos.x,f.pos.z-P.pos.z)<(boss?6:11)).sort((a,b)=>a.pos.distanceTo(P.pos)-b.pos.distanceTo(P.pos))[0];
if(boss&&g.state==='play'){const gr=boss.phase===3&&boss.exposed<=0?boss.graves.filter(q=>q.m.visible).sort((a,b)=>a.pos.distanceTo(P.pos)-b.pos.distanceTo(P.pos))[0]:null;T=near&&near.type!=='wisp'?near:seals.sort((a,b)=>a.pos.distanceTo(P.pos)-b.pos.distanceTo(P.pos))[0]||(gr?{pos:gr.pos,go:1}:boss)}else T=near;
if(P.hp<g.D.maxHp(S.level)*.5)g.press.potion();
const go=(p,stop)=>{const dx=p.x-P.pos.x,dz=p.z-P.pos.z,d=hy(dx,dz);if(d<stop)return true;g.cam.yaw=Math.atan2(dx,dz)+B.side;g.input.y=1;return false};
if(T){const d=hy(T.pos.x-P.pos.x,T.pos.z-P.pos.z)-(T.r||.4);const wind=g.foes.find(f=>(f.s==='wind'&&f.type!=='wisp'&&f.t<.22&&hy(f.pos.x-P.pos.x,f.pos.z-P.pos.z)<3.4)||(f.type==='boss'&&['sweep','slam','roots'].includes(f.s)&&f.t<.24&&f.t>0.05));
if(wind&&P.stam>22&&P.dodge<=0){const a=Math.atan2(P.pos.x-wind.pos.x,P.pos.z-wind.pos.z)+(wind.type==='boss'&&wind.s!=='sweep'?1.4:.5);g.cam.yaw=a;g.input.y=1;g.press.dodge()}
else if(T.go){if(go(T.pos,2.2))g.near?.go()}else if(d>1.7)go(T.pos,.1);else{g.cam.yaw=Math.atan2(T.pos.x-P.pos.x,T.pos.z-P.pos.z);if(!P.move){if(Math.random()<.04&&P.cd[1]<=0&&P.mana>30)g.press.skill(1);else if(P.cd[3]<=0&&P.mana>40&&boss)g.press.skill(3);else g.press.atk()}}}
else{const n=g.near;const q=g.Q,gl=g.goal()[0];if(q.kind==='lanterns'){const c=g.props.filter(p=>p.label&&/Oath|Root|Moon/.test(p.label)).sort((a,b)=>a.pos.distanceTo(P.pos)-b.pos.distanceTo(P.pos))[0];if(c&&go(c.pos,2)&&n&&n.label===c.label)n.go()}
else if(gl){const e=g.escort;if(e&&e.pos.distanceTo(P.pos)>7)continue;if(go(gl,1.9)&&n){if(q.kind==='boss'||q.kind!=='escort'||!e)n.go()}else if(n&&q.kind==='talk'&&/Talk/.test(n.label)&&gl.distanceTo(P.pos)<2.7)n.go()}}
if(i%30===0){const mv=hy(P.pos.x-B.lp[0],P.pos.z-B.lp[1]);if(g.input.y&&mv<.6&&!(T&&T.type==='boss')){B.stuck++;B.side=(Math.random()-.5)*4;B.hold=5;if(B.stuck%40===39)B.log.push('stuck near '+P.pos.x.toFixed(1)+','+P.pos.z.toFixed(1)+' for '+q0())}else if(mv>1.2&&--B.hold<0)B.side*=.3;B.lp=[P.pos.x,P.pos.z]}}return null};const q0=()=>G.Q.id;
