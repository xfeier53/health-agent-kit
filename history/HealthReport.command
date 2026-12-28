#!/bin/bash
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.volta/bin:$PATH"
if ! command -v node >/dev/null && [[ -s "$HOME/.nvm/nvm.sh" ]]; then
  set +u
  . "$HOME/.nvm/nvm.sh"
  set -u
fi
if ! command -v node >/dev/null || ! node -e 'process.exit(Number(process.versions.node.split(".")[0])>=22?0:1)'; then
  echo '需要 Node.js 22 或更高版本。可从 https://nodejs.org 安装 LTS 版，也可以直接用浏览器打开 history/HealthHistory.html。' >&2
  exit 1
fi
interactive=no
if [[ $# == 0 ]]; then
  interactive=yes
  input=$(osascript -e 'POSIX path of (choose file with prompt "选择 Apple 健康导出的 ZIP 或 XML 文件")') || exit 0
  set -- "$input"
fi
result=$(mktemp)
trap 'rm -f "$result"' EXIT
node --input-type=module - "$@" > "$result" <<'HEALTH_REPORT_JS'

import {openAsBlob} from 'node:fs';
import {open, stat, unlink} from 'node:fs/promises';
import path from 'node:path';


const options = {
  source: {value:'watch'}, only: {value:'all'}, window: {value:'28'},
  cut: {value:''}, progress: {},
  state: {set textContent(message) {
    if (process.stderr.isTTY) process.stderr.write('\r'+message);
  }}
};
const $ = key => options[key];
const unzipHint='无法读取健康 ZIP。请先解压，再用这个脚本选择 export.xml 或导出.xml。';
const changeHint='如需调整，用 Safari 或 Chrome 打开 history/HealthHistory.html，选择同一个档案，再修改「比较起点」或「步数来源」。';
// ==== 共享核心开始：本段须与 HealthHistory.html / HealthReport.command 中的同名区段逐字一致 ====
const fail=m=>{throw Error(m)}, enc=new TextDecoder(),DAY=86400000;
const iso=t=>new Date(t).toISOString().slice(0,10),shift=(d,n)=>iso(Date.parse(d)+n*DAY),diff=(a,b)=>Math.round((Date.parse(b)-Date.parse(a))/DAY);
const today=()=>{let d=new Date();return iso(d.getTime()-d.getTimezoneOffset()*60000)};
const valid=d=>/^\d{4}-\d\d-\d\d$/.test(d)&&Number.isFinite(Date.parse(d))&&iso(Date.parse(d))===d;
async function xmlStream(file){
 const read=async(p,n)=>new DataView(await file.slice(p,p+n).arrayBuffer()),u=(d,i)=>d.getUint32(i,true),w=(d,i)=>d.getUint16(i,true),big=(d,i)=>Number(d.getBigUint64(i,true));
 let tail=await read(Math.max(0,file.size-65600),65600),p=tail.byteLength-22;
 if(file.size<4)fail('文件为空或内容不完整。');
 if(w(await read(0,4),0)!==0x4b50)return [file.stream(),file.size];
 while(p>=0&&u(tail,p)!==0x06054b50)p--;
 if(p<0)fail('ZIP 不完整，请重新传输或解压后选 XML。');
 let len=u(tail,p+12),at=u(tail,p+16);
 if(at===4294967295||len===4294967295||w(tail,p+10)===65535){
 let pos=file.size-tail.byteLength+p-20,loc=await read(pos,20);
 if(u(loc,0)!==0x07064b50)fail('请在 Mac 上解压后选择 XML。');
 let z=await read(big(loc,8),56);at=big(z,48);len=big(z,40)}
 if(len>50000000||at+len>file.size)fail('请先解压并选择健康数据 XML。');
 let cd=await read(at,len),best;
 for(let i=0;i+46<=len&&u(cd,i)===0x02014b50;){
 let nameLen=w(cd,i+28),ex=w(cd,i+30),q=i+46+nameLen,next=q+ex+w(cd,i+32),name=enc.decode(new Uint8Array(cd.buffer,i+46,nameLen)).toLowerCase(),base=name.split('/').pop();
 if(base.endsWith('.xml')&&!base.includes('cda')&&!name.includes('__macosx')&&!base.startsWith('.')){
 let v=[u(cd,i+24),u(cd,i+20),u(cd,i+42)];
 for(let j=q;j+4<=q+ex;j+=4+w(cd,j+2))if(w(cd,j)===1){let k=j+4;v=v.map(n=>{if(n!==4294967295)return n;let a=big(cd,k);k+=8;return a});break}
 let rank=['export.xml','导出.xml','匯出.xml'].includes(base)?1:0;
 if(!best||rank>best.rank||rank===best.rank&&v[0]>best.v[0])best={v,rank,method:w(cd,i+10)};
 }i=next}
 if(!best)fail('未找到健康记录 XML。请使用健康 App 导出的完整档案。');
 let [size,compressed,offset]=best.v,h=await read(offset,30);
 if(u(h,0)!==0x04034b50||w(h,6)&1)fail('请解压后直接选择 XML。');
 let start=offset+30+w(h,26)+w(h,28),st=file.slice(start,start+compressed).stream();
 if(best.method===0)return [st,size];
 try{if(best.method===8)return [st.pipeThrough(new DecompressionStream('deflate-raw')),size]}catch{}
 fail(unzipHint)
}
const fields={HeartRateVariabilitySDNN:'hrv',RestingHeartRate:'rest',WalkingHeartRateAverage:'walk',VO2Max:'vo2',OxygenSaturation:'oxy',RespiratoryRate:'breath',BodyMass:'kg',WaistCircumference:'waist',BodyFatPercentage:'fat',LeanBodyMass:'lean',StepCount:'steps',DistanceWalkingRunning:'dist',FlightsClimbed:'floors',ActiveEnergyBurned:'active',BasalEnergyBurned:'basal',AppleExerciseTime:'ex',SleepAnalysis:'sleep'};
const sumKeys=['steps','active','basal','ex','dist','floors'],onlyKeys=['hrv','rest'],measureKeys=['kg','waist','fat','lean'],avgKeys=['hrv','rest','walk','vo2','breathN','oxyN','breath','oxy'];
const esc=v=>String(v??'').replace(/[<>&"']/g,c=>({'<':'&lt;','>':'&gt;','&':'&amp;','"':'&quot;',"'":'&#39;'}[c]));
function decode(s){return s.replace(/&(lt|gt|amp|quot|apos|#x[\da-fA-F]+|#\d+);/g,(_,x)=>x[0]==='#'?String.fromCodePoint(Math.min(0x10ffff,Number(x.slice(1).replace(/^x/,'0x')))):{lt:'<',gt:'>',amp:'&',quot:'"',apos:"'"}[x])}
function attrs(s){let o=Object.create(null);for(let m of s.matchAll(/(\w+)\s*=\s*"([^"]*)"/g))o[m[1]]=m[2];return o}
function stamp(s){
 let m=/^(\d{4}-\d\d-\d\d)[T ](\d\d):(\d\d):(\d\d)(?:\.\d+)?\s*([+-]\d\d):?(\d\d)$/.exec(s);
 if(!m||m[1]<'1900-01-01'||m[1]>'2200-01-01')return null;
 let t=Date.parse(m[1]+'T'+m[2]+':'+m[3]+':'+m[4]+m[5]+':'+m[6])/1000;
 if(!Number.isFinite(t))return null;
 return {t,d:m[1],clock:Number(m[2])*60+Number(m[3])+Number(m[4])/60,zone:(+m[5]*60+(m[5][0]==='-'?-1:1)*+m[6])*60}
}
const local=(t,z)=>new Date((t+z)*1000).toISOString().slice(0,19).replace('T',' ');
function number(v){return v==null||String(v).trim()===''?NaN:Number(v)}
function convert(k,val,unit){
 let v=number(val),u=(unit||'').toLowerCase().replace(/\s/g,'').replace(/·/g,'*');
 if(!Number.isFinite(v)||v<0||v===0&&!sumKeys.includes(k))return NaN;
 switch(k){
 case 'steps':return u==='count'?v:NaN;
 case 'active':case 'basal':return u==='kcal'||unit==='Cal'?v:u==='kj'?v/4.184:u==='cal'?v/1000:u==='j'?v/4184:NaN;
 case 'kg':case 'lean':return u==='kg'?v:['lb','lbs'].includes(u)?v*.45359237:u==='g'?v/1000:u==='st'?v*6.35029318:NaN;
 case 'waist':return u==='cm'?v:u==='m'?v*100:u==='mm'?v/10:u==='in'?v*2.54:u==='ft'?v*30.48:NaN;
 case 'fat':return u==='%'?(v<=1?v*100:v<=100?v:NaN):NaN;
 case 'dist':return u==='km'?v:u==='m'?v/1000:u==='mi'?v*1.609344:u==='ft'?v*.0003048:u==='yd'?v*.0009144:u==='cm'?v/100000:NaN;
 case 'floors':return u==='count'?v:NaN;
 case 'hrv':return u==='s'?v*1000:u==='ms'?v:NaN;
 case 'ex':return ['min','mins','minute','minutes'].includes(u)?v:['s','sec'].includes(u)?v/60:['hr','h'].includes(u)?v*60:NaN;
 case 'oxy':return ['%','percent','1'].includes(u)&&v<=100?(v<=1?v*100:v):NaN;
 case 'vo2':return /^ml\/(\(kg\*min\)|kg\/min|kg\*min|kgmin|min\*kg|\(min\*kg\)|min\/kg)$/.test(u)?v:NaN;
 default:return ['bpm','count/min','breaths/min','beats/min','1/min'].includes(u)?v:NaN;
 }
}
const stages={'0':'bed','1':'unspecified','2':'awake','3':'core','4':'deep','5':'rem',InBed:'bed',Asleep:'unspecified',AsleepUnspecified:'unspecified',Awake:'awake',AsleepCore:'core',AsleepDeep:'deep',AsleepREM:'rem',REM:'rem',Core:'core',Deep:'deep'};
const sportNames={TraditionalStrengthTraining:'传统力量',FunctionalStrengthTraining:'功能性力量',Running:'跑步',Tennis:'网球',Walking:'步行',Cycling:'骑行',Swimming:'游泳',HighIntensityIntervalTraining:'间歇训练',Hiking:'徒步',CoreTraining:'核心训练',Yoga:'瑜伽',Elliptical:'椭圆机',Badminton:'羽毛球',Basketball:'篮球',Rowing:'划船',MixedCardio:'混合有氧',Pilates:'普拉提',Other:'其他'};
function fresh(){return {src:[],idx:new Map(),raw:new Map(),sleep:[],weights:[],resp:[],work:[],rings:new Map(),stepSources:new Set(),dups:0,skipped:0,n:0,unknown:new Set(),end:'',ringsDup:0,ringsConflict:0,other:new Map(),counts:new Map()}}
let db=fresh(),days=[],intervals=[],cache={},pre,recent,week;
function source(a){
 let name=decode(a.sourceName||'未知来源'),dev=decode(a.device||''),watch=/model:\s*Watch|hardware:\s*Watch|Apple\s*Watch/i.test(dev)||/Apple\s*Watch|苹果手表|蘋果手錶/i.test(name);
 let model=(dev.match(/hardware:\s*([a-z]+\d+,\d+)/i)||[])[1]||'',id=JSON.stringify([name,watch,model]);
 if(!db.idx.has(id)){db.idx.set(id,db.src.length);db.src.push({name,watch,model})}return db.idx.get(id)
}
function rawDay(d){if(!db.raw.has(d))db.raw.set(d,{dupe:new Set(),avg:{},groups:{}});return db.raw.get(d)}
function addAvg(o,k,v){let a=o[k]??=[0,0];a[0]+=v;a[1]++}
function ingest(a,k){
 let b=stamp(a.startDate);if(!b){db.skipped++;return}
 let val=k==='sleep'?stages[(a.value||'').replace(/^HKCategoryValueSleepAnalysis/,'')]:convert(k,a.value,a.unit);
 if(k==='sleep'?typeof val!=='string':!Number.isFinite(val)){
 db.skipped++;if(db.unknown.size<15)db.unknown.add(k+' '+(k==='sleep'?a.value:a.unit));return}
 let j=source(a),e=a.endDate&&a.endDate!==a.startDate?stamp(a.endDate):b;
 if(k==='sleep'&&(!e||e.t<=b.t)){db.skipped++;return}
 let o=rawDay(b.d),id=[k,j,b.t,e?.t,val].join('/');
 if(o.dupe.has(id)){db.dups++;return}o.dupe.add(id);db.n++;db.counts.set(k,(db.counts.get(k)||0)+1);
 if(k==='sleep'){
 let night=b.clock>=1080?b.d:b.clock<840?shift(b.d,-1):null;
 db.sleep.push({lo:b.t,hi:e.t,z:b.zone,z2:e.zone,d:night,key:val,w:db.src[j].watch});return}
 if(measureKeys.includes(k)){
 let i=db.weights.length,m=o.meas??={},c=o.mconf??={},w=m[k];db.weights.push({k,s:b,v:val,w:db.src[j].watch});
 if(!w||b.t<w.t){m[k]={t:b.t,v:val,i};c[k]=false}
 else if(b.t===w.t&&val!==w.v)c[k]=true;
 return}
 if(sumKeys.includes(k)){
 let m=o.groups[k]??=new Map();if(!m.has(j))m.set(j,[0,0]);let z=m.get(j);z[0]+=val;z[1]++;if(k==='steps')db.stepSources.add(j);return}
 addAvg(o.avg,k,val);if(onlyKeys.includes(k)&&db.src[j].watch)addAvg(o.avg,k+'Watch',val);
 if(k==='oxy'||k==='breath')db.resp.push({t:b.t,k,v:val})
}
function ring(a){
 let d=a.dateComponents;if(!valid(d)||d<'1900-01-01'||d>'2200-01-01')return;
 let q={active:convert('active',a.activeEnergyBurned,a.activeEnergyBurnedUnit),ex:convert('ex',a.appleExerciseTime,'min')};
 if(!Number.isFinite(q.active)&&!Number.isFinite(q.ex))return;
 let old=db.rings.get(d);
 if(!old)db.rings.set(d,q);
 else{db.ringsDup++;for(let k in q)if(Number.isFinite(q[k])){if(Number.isFinite(old[k])&&old[k]!==q[k])db.ringsConflict++;old[k]=q[k]}}
 db.n++
}
function workout(a){
 let s=stamp(a.startDate),e=stamp(a.endDate);if(!s||!e||e.t<s.t){db.skipped++;return null}
 let dur=convert('ex',a.duration,a.durationUnit),elapsed=(e.t-s.t)/60,flags=[],name=decode(a.workoutActivityType||'Other').replace(/^HKWorkoutActivityType/,'');
 if(!(dur>0)){dur=elapsed||null;flags.push('缺时长')}
 if(dur>=120)flags.push('≥120 分钟');
 if(dur>elapsed+2)flags.push('时长大于起止跨度');
 let kcal=convert('active',a.totalEnergyBurned,a.totalEnergyBurnedUnit),km=convert('dist',a.totalDistance,a.totalDistanceUnit);
 let obj={s,e,d:s.d,name,sport:sportNames[name]||name,dur,flags,kcal,energyType:Number.isFinite(kcal)?'训练总能量':'',km:Number.isFinite(km)?km:NaN,source:source(a)};
 db.work.push(obj);db.n++;return obj
}
async function parse(file){
 let [stream,size]=await xmlStream(file),reader=stream.getReader(),dec=new TextDecoder(),buf='',n=0,last=0,root=false,closed=false,work=null;
 const tags=/<(?:Record|ExportDate|ActivitySummary|Workout|WorkoutStatistics|HealthData)(?=[\s>])[^>]*>|<\/(?:HealthData|Workout)\s*>/g;
 const relevant=new RegExp('\\btype\\s*=\\s*"HK(?:Quantity|Category)TypeIdentifier('+Object.keys(fields).join('|')+')"'),typeOf=/\btype\s*=\s*"([^"]+)"/;
 while(true){
 let {done,value}=await reader.read();if(done)break;n+=value.length;buf+=dec.decode(value,{stream:true});
 let i=buf.lastIndexOf('>');if(i<0){if(buf.length>16000000)fail('XML 标签过长，请检查文件。');continue}
 let part=buf.slice(0,i+1);buf=buf.slice(i+1);
 for(let m of part.matchAll(tags)){
 let s=m[0];
 if(s.startsWith('<Record')){let hit=relevant.exec(s);if(hit)ingest(attrs(s),fields[hit[1]]);else{let t=(typeOf.exec(s)||[])[1]||'未知类型';t=t.replace(/^HK(?:Quantity|Category|Correlation|Data)TypeIdentifier/,'');db.other.set(t,(db.other.get(t)||0)+1)}continue}
 if(s.startsWith('<ActivitySummary')){ring(attrs(s));continue}
 if(s.startsWith('<WorkoutStatistics')){
 if(work&&s.includes('HKQuantityTypeIdentifierHeartRate"')){let a=attrs(s);work.hr=convert('rest',a.average,a.unit);let x=convert('rest',a.maximum,a.unit);if(Number.isFinite(x))work.hrMax=x}
 if(work&&s.includes('HKQuantityTypeIdentifierActiveEnergyBurned')){let a=attrs(s),v=convert('active',a.sum,a.unit);if(Number.isFinite(v)){work.kcal=v;work.energyType='活动能量'}}
 if(work&&/HKQuantityTypeIdentifierDistance\w+"/.test(s)){let a=attrs(s),v=convert('dist',a.sum,a.unit);if(Number.isFinite(v))work.km=v}
 continue}
 if(s.startsWith('</Workout')){work=null;continue}
 if(s.startsWith('<Workout')){work=workout(attrs(s));if(s.endsWith('/>'))work=null;continue}
 if(s.startsWith('<HealthData'))root=true;
 if(s.startsWith('</HealthData'))closed=true;
 if(s.startsWith('<ExportDate'))db.end=(attrs(s).value||'').slice(0,10)
 }
 if(performance.now()-last>55){$('progress').value=n/size;$('state').textContent='正在本机读取 '+Math.min(100,Math.floor(n/size*100))+'% · '+db.n.toLocaleString()+' 条相关记录';await new Promise(r=>setTimeout(r,0));last=performance.now()}
 }
 if(!root||!closed||size!==n)fail('未找到完整的 Apple 健康档案。请检查 ZIP 或导出的 XML。');
 if(!db.n)fail('没有可用的相关记录。请检查文件内容和指标单位。');
 if(!valid(db.end)||db.end>'2200-01-01'||db.end<'1900-01-01')db.end=today();
 for(let o of db.raw.values())delete o.dupe;
 db.idx.clear();normalize()
}
const keys={
 hrv:['HRV · SDNN','ms','heart'],rest:['静息心率','次/分','heart'],walk:['步行平均心率','次/分','heart'],vo2:['VO₂ Max','mL/kg/min','heart'],breathN:['睡眠呼吸频率','次/分','heart'],oxyN:['睡眠血氧','%','heart'],breath:['全天呼吸频率','次/分','heart'],oxy:['全天血氧','%','heart'],
 sleep:['睡眠时长','分钟','sleep'],bedtime:['首段睡眠开始','时刻','sleep'],wake:['末段睡眠结束','时刻','sleep'],deep:['深睡','分钟','sleep'],rem:['REM','分钟','sleep'],core:['核心睡眠','分钟','sleep'],unspecified:['未分期睡眠','分钟','sleep'],awake:['睡眠间清醒','分钟','sleep'],
 awakeN:['清醒次数','次','sleep'],bouts:['已睡区间数','段','sleep'],longest:['最长连续已睡','分钟','sleep'],gap:['已睡区间最长间隔','分钟','sleep'],unknown:['无记录间隔','分钟','sleep'],
 kg:['体重','kg','activity'],waist:['腰围','cm','activity'],fat:['体脂率','%','activity'],lean:['瘦体重','kg','activity'],steps:['步数','步','activity'],dist:['步行跑步距离','km','activity'],floors:['爬楼层数','层','activity'],active:['活动能量','kcal','activity'],basal:['静息能量','kcal','activity'],ex:['锻炼分钟','分钟','activity'],
 sessions:['训练次数','次','sports'],minutes:['训练总时长','分钟','sports'],sessionAvg:['每次训练','分钟','sports'],flag:['待确认训练','次','sports']
};
const names=Object.keys(keys);
const stagesList=['deep','rem','core','unspecified'],clockKeys=['bedtime','wake'],totals=['sessions','flag','minutes'];
const round=(n,p=1)=>Number(n.toFixed(p)),two=n=>String(n).padStart(2,'0');
function fmt(k,v){
 if(!Number.isFinite(v))return '—';
 let n=Math.round(v);
 if(clockKeys.includes(k)){n=(n%1440+1440)%1440;return two(Math.floor(n/60))+':'+two(n%60)}
 if(['sleep','minutes','longest','gap','unknown'].includes(k))return Math.floor(n/60)+'时'+two(n%60)+'分';
 return ['steps','active','basal','sessions','flag','floors'].includes(k)?n.toLocaleString('en-US'):v.toFixed(['kg','lean','dist'].includes(k)?2:1)
}
function partAt(t,z,d){return (t+z-Date.parse(d)/1000)/60}
function mergeNight(d,list){
 let ev=[],active=new Set(),parts=[],o={};
 for(let r of list){if(r.key==='bed')continue;ev.push([r.lo,1,r],[r.hi,0,r])}
 ev.sort((x,y)=>x[0]-y[0]);let prev=0;
 for(let [t,add,r] of ev){
 if(t>prev&&active.size){
 let top=null,rank=-1;
 for(let p of active){let v=p.key==='awake'?6:(p.key==='unspecified'?0:2)+Number(p.w);if(v>rank){rank=v;top=p}}
 parts.push({a:prev,b:t,d,key:top.key,z:top.zone||top.z,z2:t===top.hi?top.z2:top.z})
 }
 if(add)active.add(r);else active.delete(r);prev=t
 }
 let asleep=parts.filter(p=>p.key!=='awake');
 if(!asleep.length)return;
 intervals.push(...asleep);
 let first=asleep[0],last=asleep[asleep.length-1],specific=false;
 o.bedtime=partAt(first.a,first.z,d);o.wake=partAt(last.b,last.z2,d);
 o.sleep=0;for(let p of asleep){let m=(p.b-p.a)/60;o.sleep+=m;o[p.key]=(o[p.key]||0)+m;if(p.key!=='unspecified')specific=true}
 if(specific){for(let k of stagesList)o[k]??=0}
 let ar=parts.filter(p=>p.key==='awake'&&p.a>=first.a&&p.b<=last.b);
 const runs=list=>{let out=[];for(let p of list){let r=out.at(-1);if(r&&r.b===p.a)r.b=p.b;else out.push({a:p.a,b:p.b})}return out};
 let bouts=runs(asleep),known=0;
 o.bouts=bouts.length;o.longest=Math.max(...bouts.map(r=>(r.b-r.a)/60));o.gap=0;
 for(let i=1;i<bouts.length;i++)o.gap=Math.max(o.gap,(bouts[i].a-bouts[i-1].b)/60);
 if(ar.length||specific){o.awake=ar.reduce((v,p)=>v+(p.b-p.a)/60,0);o.awakeN=runs(ar).length;known=o.awake}
 o.unknown=Math.max(0,(last.b-first.a)/60-o.sleep-known);
 let raw=rawDay(d);raw.night=o;raw.span=[local(first.a,first.z),local(last.b,last.z2)]
}
function normalize(){
 intervals=[];let nights=new Map();
 db.sleep.sort((x,y)=>x.lo-y.lo);
 for(let r of db.sleep){if(!r.d||r.d>=db.end)continue;if(!nights.has(r.d))nights.set(r.d,[]);nights.get(r.d).push(r)}
 for(let [d,l] of nights)mergeNight(d,l);
 intervals.sort((a,b)=>a.a-b.a);
 db.resp.sort((a,b)=>a.t-b.t);
 let j=0;
 for(let r of db.resp){while(j<intervals.length&&intervals[j].b<=r.t)j++;
 if(j<intervals.length&&intervals[j].a<=r.t)addAvg(rawDay(intervals[j].d).avg,r.k+'N',r.v)}
 db.resp=[];intervals=[];
 let seen=new Set(),last=null,unique=[];
 for(let w of db.work.sort((a,b)=>a.s.t-b.s.t)){
 if(w.d>=db.end)continue;
 let id=[w.name,w.s.t,w.e.t].join('/');if(seen.has(id)){db.dups++;continue}seen.add(id);
 if(last&&last.e.t>w.s.t){for(let row of [w,last])if(!row.flags.includes('训练重叠'))row.flags.push('训练重叠')}
 if(!last||last.e.t<w.e.t)last=w;
 unique.push(w);(rawDay(w.d).work??=[]).push(w)
 }
 db.work=unique;for(let d of db.rings.keys())rawDay(d);
 for(let o of db.raw.values())delete o.dupe
}
// ==== 读取部分结束 ====
const methodNotes=[
'日期与均值。按档案中每条记录的当地日期统计，排除导出当天，跨时区时可能与手机当前显示不同。每个有记录的日期权重相同，缺失的日期不算入平均值，也不填为零。HRV、静息心率等先取每天的均值。体重、腰围、体脂率和瘦体重取每天最早一次，同一时刻有多条不同读数时按档案顺序选第一条并提示冲突，另有逐次明细。每日最早一次称重不等于空腹晨重。每日明细只列有记录的日期，包括明确的零值。训练按开始日归属。相同来源、指标、起止时间及数值相同的记录去重。',
'活动。步数、距离和爬楼层数每个日期只选一个来源，不同来源不相加。手表模式下步数只用识别为 Apple Watch 的来源，同一天有多块手表时选样本数最多的一块，其他候选列在每日明细的「多来源待核对」中。只有未选来源有步数的日期仍列在每日明细中，见「步数来源状态」。全天活动能量与锻炼分钟逐项优先取活动圆环，包括零值，缺少时按单一来源合计。重复的圆环记录不会用空字段覆盖已有值，数值不同时采用档案中较后的一条。静息能量按单一来源合计，先选手表，再按样本数排序。单次训练的能量不加到全天活动能量。活动与静息能量是设备记录，不能直接当作实际热量缺口。',
'睡眠。按入夜日归属，纳入开始于当天 18:00 至次日 14:00 前的片段，以片段开始时的当地时间判断。合并所有已睡片段，只扣除与明确清醒重叠的部分，不计单纯卧床。重叠时清醒优先，其次取手表的具体阶段，再取其他来源的具体阶段。只有笼统睡眠时不推算深睡和 REM。一晚只有卧床或清醒时，睡眠时长记为缺失。首段睡眠开始和末段睡眠结束是当晚已睡片段的最早和最晚时刻，可能包含午后补睡，不等于上床和起床时间，也不能相减得到睡眠时长。每日明细另列两者的完整当地日期时间。已睡区间数和最长连续已睡按相邻已睡片段合并后计算。清醒次数把相邻的清醒片段合为一次，没有清醒或分期记录的晚上清醒次数为空，表示未知，不等于零。无记录间隔是首末跨度中既没有已睡也没有明确清醒的分钟数，不能视为清醒。时长按绝对时间计算，跨夏令时也准确。晨间导出若睡眠尚未结束，应在醒后重新导出。',
'心肺。HRV 使用 SDNN。睡眠呼吸频率和睡眠血氧只取已睡区间内开始的样本，另列全天呼吸频率和全天血氧。VO₂ Max 和步行平均心率只读现有值。每日明细列出每项的样本数。不同设备、佩戴时长及测量条件会影响比较。',
'训练。相同类型和起止时刻的重复训练只统计一次。时间重叠的不同训练保留并标记。达到 120 分钟、缺少时长或时长大于起止跨度时标记为待确认，超过两小时也可能是正常训练，统计中仍包含这些记录。缺少时长时用起止时间估算。距离和最高心率只取该次训练自带的统计，不用全天数据补。没有训练记录的日期称为未记录训练日，不能证明当天未运动。',
'个人基准。分别统计全部历史和截至导出日前一天的最近 365、180、90、28、7 个自然日。按日期截取窗口，不用最后 N 条记录代替。每个指标先按天或按晚得到一个值，再计算均值、中位数、P10、P25、P75、P90 和总体标准差。分位数用排序后 (n−1)×p 位置的线性插值。明确记录的零参与计算，缺失不补。有效数为 1 时只列该值，少于 7 时标注样本少。个人分位数只用于和自己比较，不是医疗阈值。'];
function daily(){
 let only=$('only').value==='watch',src=$('source').value;
 const tag=id=>(db.src[id].watch?'手表':'其他')+' #'+(id+1);
 days=[];cache={};
 for(let d of [...db.raw.keys()].sort()){
 if(d>=db.end)continue;
 let o=db.raw.get(d),r={d,v:{...o.night},n:{},from:{},multi:{},conflicts:[],span:o.span,work:o.work||[]};
 for(let k of names){
 let z=o.avg[only&&onlyKeys.includes(k)?k+'Watch':k];if(z){r.v[k]=z[0]/z[1];r.n[k]=z[1]}
 }
 for(let k of measureKeys)if(o.meas?.[k]){r.v[k]=o.meas[k].v;if(o.mconf[k])r.conflicts.push(k)}
 for(let k of sumKeys){
 let value=db.rings.get(d)?.[k];if(Number.isFinite(value)){r.v[k]=value;r.from[k]='圆环';continue}
 let pool=Array.from(o.groups[k]||[]),all=pool.length;
 if(k==='steps'&&src!=='auto')pool=pool.filter(([id])=>src==='watch'?db.src[id].watch:id===Number(src));
 if(k==='steps'&&pool.length<all)r.excluded=true;
 if(!pool.length)continue;
 pool.sort((a,b)=>Number(db.src[b[0]].watch)-Number(db.src[a[0]].watch)||b[1][1]-a[1][1]);
 let [id,t]=pool[0],peers=pool.filter(([j])=>db.src[j].watch===db.src[id].watch);
 r.v[k]=t[0];r.from[k]=tag(id);
 if(peers.length>1)r.multi[k]=peers.map(([j,z])=>tag(j)+' '+round(z[0],1)+'（'+z[1]+' 条'+(j===id?'，已选':'，未计入')+'）').join('；')
 }
 r.stepStatus=r.v.steps!=null?(r.from.steps.startsWith('手表')?'手表':'其他来源（iPhone 或未识别设备）'):r.excluded?'仅未选来源有记录':'无记录';
 if(r.work.length){
 r.v.sessions=r.work.length;r.v.flag=r.work.filter(w=>w.flags.length).length;
 const durations=r.work.filter(x=>x.dur!=null);if(durations.length){r.v.minutes=durations.reduce((n,w)=>n+w.dur,0);r.v.sessionAvg=r.v.minutes/durations.length}
 }
 if(Object.keys(r.v).length||r.excluded)days.push(r)
 }
}
function group(lo,hi,subset){
 let list=subset||days.filter(r=>r.d>=lo&&r.d<hi),g={lo,hi,len:diff(lo,hi),n:{},v:{},counts:{},work:[],sources:{},types:new Map()};
 for(let r of list){
 for(let [k,v] of Object.entries(r.v)){g.v[k]=(g.v[k]||0)+v;g.n[k]=(g.n[k]||0)+1}
 for(let [k,v] of Object.entries(r.n))g.counts[k]=(g.counts[k]||0)+v;
 for(let [k,v] of Object.entries(r.from))(g.sources[k]??=new Set()).add(v);
 for(let w of r.work){g.work.push(w);let a=g.types.get(w.sport)||[0,0,0];a[0]++;if(w.dur!=null){a[1]+=w.dur;a[2]++}g.types.set(w.sport,a)}
 }
 for(let k in g.v)if(!totals.includes(k))g.v[k]/=g.n[k];
 if(g.v.minutes!=null)g.v.sessionAvg=g.v.minutes/g.work.filter(w=>w.dur!=null).length;
 return g
}
const startOf=(s,p)=>p==='day'?s:p==='week'?shift(s,-((new Date(s).getUTCDay()+6)%7)):p==='month'?s.slice(0,7)+'-01':s.slice(0,4)+'-01-01';
function series(p){
 if(cache[p])return cache[p];
 let a=[],i=0;
 for(let lo=startOf(days[0].d,p);lo<db.end;){
 let hi=p==='day'?shift(lo,1):p==='week'?shift(lo,7):p==='month'?startOf(shift(lo,32),'month'):startOf(shift(lo,370),'year');
 if(hi>db.end)hi=db.end;
 let start=i;while(i<days.length&&days[i].d<hi)i++;
 a.push(group(lo,hi,days.slice(start,i)));lo=hi
 }
 return cache[p]=a
}
const span=g=>g.lo+' 至 '+shift(g.hi,-1);
const label=(g,p)=>p==='day'?g.lo:p==='week'?g.lo+' – '+shift(g.hi,-1).slice(5):g.lo.slice(0,p==='month'?7:4);
function sportText(g){return [...g.types.entries()].map(([k,[n,t,c]])=>k+' '+n+'次'+(c?' / '+Math.round(t)+'分钟':'')).join('、')||'无训练记录'}
const title=k=>keys[k][0]+' · '+keys[k][1];
const srcLabel=()=>$('source').value==='watch'?'仅识别的 Apple Watch':$('source').value==='auto'?'每日单一来源，手表优先':'指定的单一来源 #'+(Number($('source').value)+1);
function firstWeightText(){let r=days.find(r=>r.v.kg!=null);return r?'首次称重 '+r.d+'，'+fmt('kg',r.v.kg)+' kg。':'档案中没有可用的称重记录。'}
function noDaysReason(){
 if(![...db.raw.keys()].some(d=>d<db.end))return '档案中只有导出当天（'+db.end+'）的记录。导出当天不计入统计，至少需要一个完整日期。';
 if(days.length&&!effective().length)return '按当前步数来源没有可用数据：档案里只有未选来源的步数记录。'+changeHint;
 return '当前来源设置下没有可用日期。'+changeHint
}
const effective=()=>days.filter(r=>Object.keys(r.v).length);
const archiveDays=()=>[...db.raw.keys()].filter(d=>d<db.end).sort();
function gapRows(){
 let rows=[['开始','结束','天数']],a=archiveDays();
 for(let i=1;i<a.length;i++){let n=diff(a[i-1],a[i])-1;if(n>0)rows.push([shift(a[i-1],1),shift(a[i],-1),n])}
 return rows
}
function qualityNotes(){
 const count=k=>days.reduce((n,r)=>n+Number(r.v[k]!=null),0),eff=effective();
 const missing=names.filter(k=>!count(k)).map(k=>keys[k][0]);
 const main=['hrv','rest','sleep','kg','steps','active','breathN','oxyN'];
 const multi=days.filter(r=>Object.keys(r.multi).length).length,onlyOther=days.filter(r=>r.stepStatus==='仅未选来源有记录'),flagged=db.work.filter(x=>x.flags.length).length;
 const status={};for(let r of days)status[r.stepStatus]=(status[r.stepStatus]||0)+1;
 const gaps=gapRows().slice(1),gapDays=gaps.reduce((n,g)=>n+g[2],0);
 const q=[eff[0].d+' 至 '+eff.at(-1).d+' 中有记录的天数：'+main.map(k=>keys[k][0]+' '+count(k)+' 天').join('，')+'。',
 '步数来源状态：'+Object.entries(status).map(([k,n])=>k+' '+n+' 天').join('，')+'。'+(onlyOther.length?'只有未选来源有步数的日期仍列在每日明细中，最近一天是 '+onlyOther.at(-1).d+'。':''),
 '活动能量有 '+days.filter(r=>r.from.active==='圆环').length+' 天取自活动圆环，其余有值的日期使用单一来源的样本。'+(db.ringsDup?'重复的圆环日期 '+db.ringsDup+' 次'+(db.ringsConflict?'，其中 '+db.ringsConflict+' 项数值不同，采用档案中较后的一条':'')+'。':''),
 '训练记录共 '+db.work.length+' 次，其中 '+flagged+' 次请确认结束时间。超过两小时也可能是正常训练，统计中仍包含这些记录。',
 '过滤重复记录 '+db.dups+' 条，跳过无法解析或单位不支持的记录 '+db.skipped+' 条。',
 gaps.length?'档案中有 '+gaps.length+' 段完全没有支持指标记录的日期，共 '+gapDays+' 天，见「无记录区间」。':'档案首末日期之间每天都有支持指标的记录。'];
 const runs=[];for(let r of days){let s=r.from.steps;if(!s)continue;let x=runs.at(-1);if(x&&x.s===s){x.b=r.d;x.n++}else runs.push({s,a:r.d,b:r.d,n:1})}
 if(new Set(runs.map(x=>x.s)).size>1)q.push('步数采用的来源有变化：'+runs.filter(x=>x.n>=7).slice(-6).map(x=>x.s+' '+x.a+' 至 '+x.b+'（'+x.n+' 天）').join('；')+'。只列连续 7 天以上的区段。');
 if(multi)q.push(multi+' 天的同一指标有多个同类来源，已按样本数选一个，未相加。请在每日明细的「多来源待核对」列确认。');
 const conflicts=days.filter(r=>r.conflicts.length).length;
 if(conflicts)q.push(conflicts+' 天在同一时刻有不同的体重或体成分读数，已按档案顺序选第一条。');
 if(!count('steps')){
 const ids=[...db.stepSources];
 if(!ids.length)q.unshift('档案中没有步数记录。');
 else if($('source').value==='watch')q.unshift((ids.some(i=>db.src[i].watch)?'所选手表没有步数记录，可以换一个来源查看。':'没有识别为 Apple Watch 的步数来源。档案中另有 '+ids.length+' 个来源，可能是 iPhone 或未识别的手表，可以换一个来源查看。')+changeHint);
 else q.unshift('所选来源没有步数记录，可以换一个来源查看。'+changeHint);
 }
 const sides=[];for(let [name,g] of [['参考期',pre],['近期',recent]]){let m=['hrv','rest','sleep','kg','steps'].filter(k=>!g.n[k]).map(k=>keys[k][0]);if(m.length)sides.push(name+'（'+span(g)+'）缺少'+m.join('、'))}
 if(sides.length)q.unshift(sides.join('；')+'，这些指标不计算变化。'+changeHint);
 if(missing.length)q.push('当前没有可用记录的指标为 '+missing.join('、')+'。');
 if(db.unknown.size)q.push('因单位或阶段无法识别而跳过的类型包括 '+[...db.unknown].join('、')+'。');
 return q
}
const csvLine=row=>row.map(x=>{
 let t=String(x??'');
 if(typeof x==='string'&&/^\s*[=+@\-\t\r]/.test(t))t="'"+t;
 return /[",\r\n]|^\s|\s$/.test(t)?'"'+t.replace(/"/g,'""')+'"':t
}).join(',');
const txLabels={day:'每日',week:'每周',month:'每月',year:'每年'};
const cell=(g,k)=>g.v[k]==null?'':clockKeys.includes(k)?fmt(k,g.v[k]):round(g.v[k],3);
function dayRows(list=days){
 return [['日期',...names.map(title),...avgKeys.map(k=>keys[k][0]+'样本数'),'首段睡眠开始（当地日期时间）','末段睡眠结束（当地日期时间）',...sumKeys.map(k=>keys[k][0]+'来源'),'步数来源状态','多来源待核对','同刻读数冲突'],
 ...list.map(r=>[r.d,...names.map(k=>cell(r,k)),...avgKeys.map(k=>r.n[k]||0),r.span?.[0]||'',r.span?.[1]||'',...sumKeys.map(k=>r.from[k]||''),r.stepStatus,Object.entries(r.multi).map(([k,t])=>keys[k][0]+'：'+t).join(' | '),r.conflicts.map(k=>keys[k][0]).join('、')])]
}
function periodRows(p,filtered=false){
 let range=filtered?+$('range').value:0,groups=(p==='day'?days.filter(r=>!range||r.d>=shift(db.end,-range)).map(r=>group(r.d,shift(r.d,1),[r])):series(p).filter(g=>!range||g.hi>shift(db.end,-range)));
 let rows=[['起始日','结束日','区间天数',...names.flatMap(k=>[title(k),keys[k][0]+'有效天数']),...avgKeys.map(k=>keys[k][0]+'样本数'),...sumKeys.map(k=>keys[k][0]+'来源'),'训练类型与时长','心率来源筛选']];
 for(let g of groups)rows.push([g.lo,shift(g.hi,-1),g.len,...names.flatMap(k=>[cell(g,k),g.n[k]||0]),...avgKeys.map(k=>g.counts[k]||0),...sumKeys.map(k=>[...(g.sources[k]||[])].join(' / ')),g.work.length?sportText(g):'',$('only').value]);
 return rows
}
function compareRows(){return [['区间','开始','结束','天数',...names.flatMap(k=>[title(k),keys[k][0]+'有效天数']),'训练类型与时长'],...[['参考期',pre],['近期',recent],['最近七天',week]].map(([k,g])=>[k,g.lo,shift(g.hi,-1),g.len,...names.flatMap(n=>[cell(g,n),g.n[n]||0]),sportText(g)])]}
function workRows(){return [['当地开始','当地结束','类型','原始类型','时长分钟','能量kcal','能量类型','平均心率bpm','最高心率bpm','距离km','核对备注','计入统计'],...db.work.map(w=>[local(w.s.t,w.s.zone),local(w.e.t,w.e.zone),w.sport,w.name,w.dur==null?'':round(w.dur,3),Number.isFinite(w.kcal)?round(w.kcal,3):'',w.energyType,Number.isFinite(w.hr)?round(w.hr):'',Number.isFinite(w.hrMax)?round(w.hrMax):'',Number.isFinite(w.km)?round(w.km,3):'',w.flags.join('、'),'是'])]}
function measureRows(only){
 return db.weights.map((o,i)=>[o,i]).filter(([o])=>o.s.d<db.end&&(only?o.k===only:o.k!=='kg')).sort((a,b)=>a[0].s.t-b[0].s.t||a[1]-b[1]).map(([o,i])=>{
 const raw=db.raw.get(o.s.d);return [local(o.s.t,o.s.zone),keys[o.k][0],round(o.v,4),keys[o.k][1],o.w?'手表':'其他',raw?.meas?.[o.k]?.i===i?'是':'否',raw?.mconf?.[o.k]?'是':'']})
}
function weightRows(){return [['当地时间','体重kg','入选日表','同刻冲突'],...measureRows('kg').map(r=>[r[0],r[2],r[5],r[6]])]}
function bodyRows(){return [['当地时间','指标','数值','单位','来源类别','入选日表','同刻冲突'],...measureRows()]}
function sleepRows(){return [['入夜日','当地开始','当地结束','阶段','分钟','识别为手表','纳入统计窗口'],...db.sleep.filter(r=>r.d?r.d<db.end:local(r.lo,r.z).slice(0,10)<db.end).map(r=>[r.d,local(r.lo,r.z),local(r.hi,r.z2),r.key,round((r.hi-r.lo)/60,3),r.w?'是':'否',r.d&&r.key!=='bed'?'是':'否'])]}
function anomalyRows(lo){
 let rows=[['日期','类型','说明']];
 for(let r of days){if(r.d<lo)continue;
 for(let [k,t] of Object.entries(r.multi))rows.push([r.d,keys[k][0]+'有多个同类来源',t]);
 for(let k of r.conflicts)rows.push([r.d,keys[k][0]+'同刻冲突','同一时刻有不同读数，已按档案顺序选第一条']);
 if(r.stepStatus==='仅未选来源有记录')rows.push([r.d,'步数只有未选来源','按所选来源不计入步数']);
 for(let w of r.work)if(w.flags.length)rows.push([r.d,'请确认训练结束时间',w.sport+' '+fmt('minutes',w.dur)+'：'+w.flags.join('、')])}
 return rows
}
const pct=(s,p)=>{const x=(s.length-1)*p,i=Math.floor(x),j=Math.ceil(x);return s[i]+(s[j]-s[i])*(x-i)};
function stats(values){
 const n=values.length,s=[...values].sort((a,b)=>a-b);if(!n)return {n};
 const mean=s.reduce((a,b)=>a+b,0)/n;
 return {n,mean,median:pct(s,.5),p10:pct(s,.1),p25:pct(s,.25),p75:pct(s,.75),p90:pct(s,.9),sd:Math.sqrt(s.reduce((a,b)=>a+(b-mean)**2,0)/n)}
}
const baselineKeys=['kg','waist','fat','lean','steps','dist','floors','active','basal','ex','hrv','rest','walk','vo2','sleep','breathN','oxyN','breath','oxy'],coreBaseline=['kg','steps','active','basal','ex','hrv','rest','sleep'];
function baselineRows(){
 const rows=[['指标','单位','粒度','窗口','起始日','结束日','有效数','窗口天数','覆盖率','均值','中位数','P10','P25','P75','P90','标准差','说明']];
 const first=days[0].d,last=shift(db.end,-1),r2=v=>v==null?'':round(v,2);
 const windows=[['全部历史',first],...[365,180,90,28,7].map(n=>['最近 '+n+' 天',shift(db.end,-n)])];
 const line=(name,unit,grain,win,lo,len,vals)=>{
 const t=stats(vals),notes=[];
 if(lo<first)notes.push('档案只覆盖其中 '+diff(first,db.end)+' 天');
 if(!t.n)notes.push('无记录');else if(t.n===1)notes.push('单条记录');else if(t.n<7)notes.push('样本少');
 const one=t.n===1;
 rows.push([name,unit,grain,win,lo,last,t.n,len,len?round(t.n/len*100,1)+'%':'',r2(t.mean),r2(t.median),one?'':r2(t.p10),one?'':r2(t.p25),one?'':r2(t.p75),one?'':r2(t.p90),one?'':r2(t.sd),notes.join('；')])};
 for(let k of baselineKeys){
 if(!coreBaseline.includes(k)&&!days.some(r=>r.v[k]!=null))continue;
 for(let [win,lo] of windows)line(keys[k][0],keys[k][1],k==='sleep'?'按晚':'按天',win,lo,diff(lo,db.end),days.filter(r=>r.d>=lo&&r.v[k]!=null).map(r=>r.v[k]))
 }
 const types=new Map();for(let w of db.work)if(w.dur!=null)(types.get(w.sport)??types.set(w.sport,[]).get(w.sport)).push(w.dur);
 for(let [sport,list] of types)line('每次训练时长 · '+sport,'分钟','按次','全部历史',first,diff(first,db.end),list);
 return rows
}
function setPeriods(date,n){
 const end=db.end;
 pre=group(shift(date,-n),date);recent=group([date,shift(end,-n)].sort()[1],end);week=group(shift(end,-7),end);
}
function initialDate(){
 const first=db.weights.filter(o=>o.k==='kg').reduce((v,o)=>o.s.d<v?o.s.d:v,db.end);
 return first<db.end&&valid(first)?first:null
}
const modes={brief:['给 AI 的简报','Health-Brief-'],history:['历史分析报告','Health-Report-'],detailed:['详细报告','Health-Detailed-']};
const reportName=mode=>modes[mode][1]+db.end;
function reportSections(mode){
 const tableSection=(name,rows)=>({head:'['+name+' · '+(rows.length-1)+' 行]\r\n'+csvLine(rows[0]),lines:rows.slice(1).map(csvLine)});
 const eff=effective(),arch=archiveDays(),segs=db.sleep.filter(r=>r.d?r.d<db.end:local(r.lo,r.z).slice(0,10)<db.end).length;
 const omitted={brief:'仅最近 28 天提供逐日记录，更早数据以月度为主。简报不含个人基准、每年和每周汇总、更早的每日明细、训练、称重和逐段睡眠。',
 history:'省略的明细：逐段睡眠片段共 '+segs+' 段，只在详细报告中列出。逐条步数、心率和能量样本只做按天汇总，任何报告都不逐条列出。',
 detailed:'省略的明细：逐条步数、心率和能量样本只做按天汇总，不逐条列出。'}[mode];
 const head=['[Apple 健康历史 · '+modes[mode][0]+' · 格式 3]',
 '档案导出日 '+db.end+'，导出日不计入日统计。档案中可识别的记录日期 '+arch[0]+' 至 '+arch.at(-1)+'，共 '+arch.length+' 天。按当前来源设置有数据的日期 '+eff[0].d+' 至 '+eff.at(-1).d+'，共 '+eff.length+' 天。',
 '参考期 '+span(pre)+'（'+pre.len+' 天），近期 '+span(recent)+'（'+recent.len+' 天），最近七天 '+span(week)+'。比较起点 '+$('cut').value+'，窗口 '+$('window').value+' 天。'+firstWeightText(),
 '步数来源：'+srcLabel()+'。HRV 和静息心率：'+($('only').value==='all'?'取所有来源':'仅取识别的 Apple Watch')+'。来源编号只在本报告内有效，不含设备名称。',
 '只统计以下指标：'+names.map(k=>keys[k][0]).join('、')+'。Apple 健康中的其他数据不在本报告内。',
 omitted,
 '缺失的日期不计入平均值，也不填为零。各表描述同一批记录，不能相加。本文件只包含数据和统计说明。',
 '与格式 2 的区别：新增个人基准、体成分明细和无记录区间。每日明细新增清醒次数、已睡区间数、最长连续已睡、已睡区间最长间隔、无记录间隔、首末睡眠的完整日期时间、腰围、体脂率、瘦体重、步行跑步距离、爬楼层数、全部心肺指标的样本数和步数来源状态，「体重同刻冲突」改为「同刻读数冲突」。训练新增最高心率、距离和是否计入统计，体重明细新增同刻冲突。历史分析报告不再含逐段睡眠，改由详细报告提供。'];
 const s=[{head:head[0],lines:[...head.slice(1),'[统计方法]',...methodNotes,'[覆盖率与质量]',...qualityNotes()]}];
 if(mode==='brief'){
 const lo=shift(db.end,-28),alo=shift(db.end,-365);
 s.push(tableSection('阶段对比',compareRows()),tableSection('每月',periodRows('month')),tableSection('最近 28 天每日 · '+lo+' 至 '+shift(db.end,-1),dayRows(days.filter(r=>r.d>=lo))),tableSection('需要确认的日期 · '+alo+' 至 '+shift(db.end,-1),anomalyRows(alo)));
 }else{
 s.push(tableSection('个人基准',baselineRows()),tableSection('阶段对比',compareRows()),...['year','month','week'].map(p=>tableSection(txLabels[p],periodRows(p))),tableSection('每日',dayRows()),tableSection('全部训练',workRows()),tableSection('体重明细',weightRows()));
 const body=bodyRows();if(body.length>1)s.push(tableSection('体成分明细',body));
 s.push(tableSection('需要确认的日期 · 全部历史',anomalyRows(days[0].d)),tableSection('无记录区间',gapRows()));
 if(mode==='detailed')s.push(tableSection('睡眠片段',sleepRows()));
 }
 const tables=s.length-1,rowsTotal=s.slice(1).reduce((n,x)=>n+x.lines.length,0);
 s[0].lines.splice(1,0,'本文件共 '+tables+' 个表、'+rowsTotal+' 个数据行（不含表头），各表标题注明行数，文末有独立一行【报告结束】。');
 s.at(-1).lines.push('【报告结束】');
 return s
}
// ==== 共享核心结束 ====

async function convertFile(input, mode) {
  if (!(await stat(input)).isFile()) throw Error('请选择 Apple 健康 ZIP 或 XML 文件。');
  const file = await openAsBlob(input);
  await parse(file);
  options.cut.value = initialDate() || shift(db.end,-28);
  daily();
  if (!effective().length) throw Error(noDaysReason());
  setPeriods(options.cut.value,Number(options.window.value));
  const sections = reportSections(mode);
  let output, handle;
  for (let i=1; !handle; i++) {
    output=path.join(path.dirname(input),reportName(mode)+(i===1?'':'-'+i)+'.txt');
    try { handle=await open(output,'wx',0o600); }
    catch(e) { if(e.code!=='EEXIST') throw e; }
  }
  try {
    const send = chunk => handle.writeFile(chunk, 'utf8');
    await send('\uFEFF');
    for(const [i,section] of sections.entries()){
      await send((i?'\r\n\r\n':'')+section.head);
      for(let j=0;j<section.lines.length;j+=2048){
        await send('\r\n'+section.lines.slice(j,j+2048).join('\r\n'));
      }
    }
    await handle.close();
  } catch(e) {
    await handle.close().catch(()=>{});
    await unlink(output).catch(()=>{});
    throw e;
  }
  if(process.stderr.isTTY) process.stderr.write('\n');
  if(!days.some(r=>r.v.steps!=null)&&db.stepSources.size)console.error('提示：报告里没有步数。脚本只取识别为 Apple Watch 的步数，这份档案的步数来自其他来源，例如 iPhone。需要统计时，请用 Safari 或 Chrome 打开 history/HealthHistory.html，在「步数来源」里选择。');
  console.log(output);
}
const usage=`用法：bash HealthReport.command [--detailed | --brief] <健康档案.zip 或 export.xml>
不加参数：生成历史分析报告 Health-Report-日期.txt，含全部年份的每日记录、训练、称重和每晚睡眠统计。
--detailed：生成详细报告 Health-Detailed-日期.txt，另含逐段睡眠时间。旧版不加参数时附带的睡眠片段改由这个参数提供。
--brief：生成给 AI 的简报 Health-Brief-日期.txt，仅最近 28 天有逐日记录。
步数默认只取识别为 Apple Watch 的来源。需要改用 iPhone 等其他来源时，请用 Safari 或 Chrome 打开 history/HealthHistory.html。`;
const args=process.argv.slice(2),flags=args.filter(a=>a.startsWith('-')),files=args.filter(a=>!a.startsWith('-'));
const unknownFlags=flags.filter(a=>!['--brief','--detailed','--help','-h'].includes(a));
if(flags.includes('--help')||flags.includes('-h')){
  console.error(usage);
}else if(unknownFlags.length||flags.includes('--brief')&&flags.includes('--detailed')||files.length!==1){
  console.error((unknownFlags.length?'不认识的参数：'+unknownFlags.join(' ')+'\n':flags.includes('--brief')&&flags.includes('--detailed')?'--brief 和 --detailed 只能选一个。\n':'')+usage);
  process.exitCode=2;
}else{
  try{await convertFile(path.resolve(files[0]),flags.includes('--detailed')?'detailed':flags.includes('--brief')?'brief':'history')}
  catch(e){console.error('\n转换失败：'+(e.code==='EACCES'?'请确认输入文件可读且所在目录可写。':e.code==='ENOENT'?'找不到这个文件，请检查路径。':e.message));process.exitCode=1}
}

HEALTH_REPORT_JS
report=$(<"$result")
if [[ -n "$report" ]]; then
  echo "$report"
  if [[ $interactive == yes ]]; then open -R "$report"; fi
fi
