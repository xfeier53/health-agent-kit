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
  source: {value:'auto'}, only: {value:'all'}, window: {value:'28'},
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
const fields={HeartRateVariabilitySDNN:'hrv',RestingHeartRate:'rest',WalkingHeartRateAverage:'walk',VO2Max:'vo2',OxygenSaturation:'oxy',RespiratoryRate:'breath',BodyMass:'kg',WaistCircumference:'waist',BodyFatPercentage:'fat',LeanBodyMass:'lean',StepCount:'steps',DistanceWalkingRunning:'dist',FlightsClimbed:'floors',ActiveEnergyBurned:'active',BasalEnergyBurned:'basal',AppleExerciseTime:'ex',SleepAnalysis:'sleep',HeartRate:'hr',HeartRateRecoveryOneMinute:'hrr',TimeInDaylight:'daylight',AppleStandHour:'stand',WalkingSpeed:'wspeed',WalkingStepLength:'wstep',WalkingDoubleSupportPercentage:'wdouble',WalkingAsymmetryPercentage:'wasym',AppleWalkingSteadiness:'steady',DistanceCycling:'bike',DistanceSwimming:'swim'};
const sumKeys=['steps','active','basal','ex','dist','floors','daylight','stand','bike','swim'],onlyKeys=['hrv','rest','hrSleep'],measureKeys=['kg','waist','fat','lean'],zeroOk=[...sumKeys,'wasym'];
const avgKeys=['hrv','rest','walk','vo2','breathN','oxyN','breath','oxy','hrAvg','hrSleep','hrWake','hrr','wspeed','wstep','wdouble','wasym','steady'];
const sparseKeys=['hrAvg','hrMed','hrMin','hrMax','hrSleep','hrWake','hrr','daylight','stand','wspeed','wstep','wdouble','wasym','steady','bike','swim'];
const kinds={watch:'Apple Watch',phone:'iPhone',other:'其他来源'},kindRank={watch:0,phone:1,other:2},ringStart='2015-04-24';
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
 if(!Number.isFinite(v)||v<0||v===0&&!zeroOk.includes(k))return NaN;
 switch(k){
 case 'steps':return u==='count'?v:NaN;
 case 'active':case 'basal':return u==='kcal'||unit==='Cal'?v:u==='kj'?v/4.184:u==='cal'?v/1000:u==='j'?v/4184:NaN;
 case 'kg':case 'lean':return u==='kg'?v:['lb','lbs'].includes(u)?v*.45359237:u==='g'?v/1000:u==='st'?v*6.35029318:NaN;
 case 'waist':return u==='cm'?v:u==='m'?v*100:u==='mm'?v/10:u==='in'?v*2.54:u==='ft'?v*30.48:NaN;
 case 'fat':return u==='%'?(v<=1?v*100:v<=100?v:NaN):NaN;
 case 'wspeed':return ['km/hr','km/h','kph'].includes(u)?v:u==='m/s'?v*3.6:['mi/hr','mph'].includes(u)?v*1.609344:NaN;
 case 'wstep':return u==='cm'?v:u==='m'?v*100:u==='mm'?v/10:u==='in'?v*2.54:NaN;
 case 'wdouble':case 'wasym':case 'steady':return u==='%'&&v<=1?v*100:NaN;
 case 'swim':return u==='m'?v:u==='km'?v*1000:u==='yd'?v*.9144:u==='mi'?v*1609.344:NaN;
 case 'dist':case 'bike':return u==='km'?v:u==='m'?v/1000:u==='mi'?v*1.609344:u==='ft'?v*.0003048:u==='yd'?v*.0009144:u==='cm'?v/100000:NaN;
 case 'floors':case 'stand':return u==='count'?v:NaN;
 case 'hrv':return u==='s'?v*1000:u==='ms'?v:NaN;
 case 'ex':case 'daylight':return ['min','mins','minute','minutes'].includes(u)?v:['s','sec'].includes(u)?v/60:['hr','h'].includes(u)?v*60:NaN;
 case 'oxy':return ['%','percent','1'].includes(u)&&v<=100?(v<=1?v*100:v):NaN;
 case 'vo2':return /^ml\/(\(kg\*min\)|kg\/min|kg\*min|kgmin|min\*kg|\(min\*kg\)|min\/kg)$/.test(u)?v:NaN;
 default:return ['bpm','count/min','breaths/min','beats/min','1/min'].includes(u)?v:NaN;
 }
}
const stages={'0':'bed','1':'unspecified','2':'awake','3':'core','4':'deep','5':'rem',InBed:'bed',Asleep:'unspecified',AsleepUnspecified:'unspecified',Awake:'awake',AsleepCore:'core',AsleepDeep:'deep',AsleepREM:'rem',REM:'rem',Core:'core',Deep:'deep'};
const sportNames={TraditionalStrengthTraining:'传统力量',FunctionalStrengthTraining:'功能性力量',Running:'跑步',Tennis:'网球',Walking:'步行',Cycling:'骑行',Swimming:'游泳',HighIntensityIntervalTraining:'间歇训练',Hiking:'徒步',CoreTraining:'核心训练',Yoga:'瑜伽',Elliptical:'椭圆机',Badminton:'羽毛球',Basketball:'篮球',Rowing:'划船',MixedCardio:'混合有氧',Pilates:'普拉提',Other:'其他'};
function fresh(){return {src:[],idx:new Map(),raw:new Map(),sleep:[],weights:[],resp:[],work:[],rings:new Map(),stepSources:new Set(),dups:0,skipped:0,n:0,unknown:new Set(),end:'',ringsDup:0,ringsConflict:0,other:new Map(),counts:new Map(),hrT:[],hrV:[],hrJ:[],hrD:[],hrDay:new Map(),ringSkipped:[],ringConf:new Map(),stageConflict:[0,0]}}
let db=fresh(),days=[],intervals=[],cache={},pre,recent,week;
function source(a){
 let name=decode(a.sourceName||'未知来源'),dev=decode(a.device||''),hw=(dev.match(/hardware:\s*([a-z]+\d+,\d+)/i)||[])[1]||'',model=(dev.match(/model:\s*([^,>]+)/i)||[])[1]?.trim()||'',m=model||hw;
 let kind=m?(/^Watch/i.test(m)?'watch':/^iPhone/i.test(m)?'phone':'other'):/Apple\s*Watch|苹果手表|蘋果手錶/i.test(name)?'watch':/iPhone/i.test(name)?'phone':'other';
 let id=JSON.stringify([kind,name,model,hw]);
 if(!db.idx.has(id)){db.idx.set(id,db.src.length);db.src.push({name,watch:kind==='watch',model:hw||model,kind,key:id,no:0})}return db.idx.get(id)
}
function rawDay(d){if(!db.raw.has(d))db.raw.set(d,{dupe:new Set(),avg:{},groups:{}});return db.raw.get(d)}
function addAvg(o,k,v){let a=o[k]??=[0,0];a[0]+=v;a[1]++}
function ingest(a,k){
 let b=stamp(a.startDate);if(!b){db.skipped++;return}
 let val=k==='sleep'?stages[(a.value||'').replace(/^HKCategoryValueSleepAnalysis/,'')]:k==='stand'?({Stood:1,Idle:0})[(a.value||'').replace(/^HKCategoryValueAppleStandHour/,'')]??NaN:convert(k,a.value,a.unit);
 if(k==='sleep'?typeof val!=='string':!Number.isFinite(val)){
 db.skipped++;if(db.unknown.size<15)db.unknown.add(k+' '+(k==='sleep'||k==='stand'?a.value:a.unit));return}
 let j=source(a),e=a.endDate&&a.endDate!==a.startDate?stamp(a.endDate):b;
 if(k==='sleep'&&(!e||e.t<=b.t)){db.skipped++;return}
 if(k==='hr'){let i=db.hrDay.get(b.d);if(i==null)db.hrDay.set(b.d,i=db.hrDay.size);db.hrT.push(b.t);db.hrV.push(val);db.hrJ.push(j);db.hrD.push(i);db.n++;return}
 let o=rawDay(b.d),id=[k,j,b.t,e?.t,val].join('/');
 if(o.dupe.has(id)){db.dups++;return}o.dupe.add(id);db.n++;db.counts.set(k,(db.counts.get(k)||0)+1);
 if(k==='sleep'){
 let night=b.clock>=1080?b.d:b.clock<840?shift(b.d,-1):null;
 db.sleep.push({lo:b.t,hi:e.t,z:b.zone,z2:e.zone,d:night,key:val,w:db.src[j].watch});return}
 if(measureKeys.includes(k)){db.weights.push({k,s:b,v:val,w:db.src[j].watch,j});return}
 if(sumKeys.includes(k)){
 let m=o.groups[k]??=new Map();if(!m.has(j))m.set(j,[0,0]);let z=m.get(j);z[0]+=val;z[1]++;if(k==='steps')db.stepSources.add(j);return}
 addAvg(o.avg,k,val);if(onlyKeys.includes(k)&&db.src[j].watch)addAvg(o.avg,k+'Watch',val);
 if(k==='oxy'||k==='breath')db.resp.push({t:b.t,k,v:val})
}
function ring(a){
 let d=a.dateComponents;if(!valid(d)||d<'1900-01-01'||d>'2200-01-01')return;
 if(d<ringStart){db.ringSkipped.push(d);return}
 let q={active:convert('active',a.activeEnergyBurned,a.activeEnergyBurnedUnit),ex:convert('ex',a.appleExerciseTime,'min'),stand:convert('stand',a.appleStandHours,'count')};
 if(!Object.values(q).some(Number.isFinite))return;
 let old=db.rings.get(d);
 if(!old)db.rings.set(d,q);
 else{db.ringsDup++;for(let k in q)if(Number.isFinite(q[k])){if(!Number.isFinite(old[k]))old[k]=q[k];else if(old[k]!==q[k]){const key=d+'|'+k,x=db.ringConf.get(key)??db.ringConf.set(key,new Set([old[k]])).get(key);x.add(q[k]);old[k]=Math.max(old[k],q[k])}}}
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
 db.src.map((s,i)=>[s.key,i]).sort((a,b)=>a[0]<b[0]?-1:1).forEach(([,i],n)=>db.src[i].no=n+1);
 db.idx.clear();normalize()
}
const keys={
 hrv:['HRV · SDNN','ms','heart'],rest:['静息心率','次/分','heart'],walk:['步行平均心率','次/分','heart'],vo2:['VO₂ Max','mL/kg/min','heart'],breathN:['睡眠呼吸频率','次/分','heart'],oxyN:['睡眠血氧','%','heart'],breath:['全天呼吸频率','次/分','heart'],oxy:['全天血氧','%','heart'],
 hrAvg:['心率日均值','次/分','heart'],hrMed:['心率日中位数','次/分','heart'],hrMin:['心率日最低','次/分','heart'],hrMax:['心率日最高','次/分','heart'],hrSleep:['睡眠期心率','次/分','heart'],hrWake:['清醒非训练期心率（估算）','次/分','heart'],hrr:['一分钟心率恢复','次/分','heart'],
 sleep:['睡眠时长','分钟','sleep'],bedtime:['首段睡眠开始','时刻','sleep'],wake:['末段睡眠结束','时刻','sleep'],deep:['深睡','分钟','sleep'],rem:['REM','分钟','sleep'],core:['核心睡眠','分钟','sleep'],unspecified:['未分期睡眠','分钟','sleep'],awake:['睡眠间清醒','分钟','sleep'],
 awakeN:['清醒次数','次','sleep'],bouts:['已睡区间数','段','sleep'],longest:['最长连续已睡','分钟','sleep'],gap:['已睡区间最长间隔','分钟','sleep'],unknown:['无记录间隔','分钟','sleep'],
 kg:['体重','kg','activity'],waist:['腰围','cm','activity'],fat:['体脂率','%','activity'],lean:['瘦体重','kg','activity'],steps:['步数','步','activity'],dist:['步行跑步距离','km','activity'],floors:['爬楼层数','层','activity'],active:['活动能量','kcal','activity'],basal:['静息能量','kcal','activity'],ex:['锻炼分钟','分钟','activity'],
 daylight:['日照时间','分钟','activity'],stand:['站立小时','小时','activity'],wspeed:['步行速度','km/h','activity'],wstep:['步长','cm','activity'],wdouble:['双支撑时间占比','%','activity'],wasym:['步态不对称','%','activity'],steady:['步行稳定性','%','activity'],bike:['骑行距离','km','activity'],swim:['游泳距离','m','activity'],
 sessions:['训练次数','次','sports'],minutes:['训练总时长','分钟','sports'],sessionAvg:['每次训练','分钟','sports'],flag:['待确认训练','次','sports']
};
const names=Object.keys(keys);
const stagesList=['deep','rem','core','unspecified'],clockKeys=['bedtime','wake'],totals=['sessions','flag','minutes'];
const round=(n,p=1)=>Number(n.toFixed(p)),two=n=>String(n).padStart(2,'0');
const pct=(s,p)=>{const x=(s.length-1)*p,i=Math.floor(x),j=Math.ceil(x);return s[i]+(s[j]-s[i])*(x-i)};
function fmt(k,v){
 if(!Number.isFinite(v))return '—';
 let n=Math.round(v);
 if(clockKeys.includes(k)){n=(n%1440+1440)%1440;return two(Math.floor(n/60))+':'+two(n%60)}
 if(['sleep','minutes','longest','gap','unknown'].includes(k))return Math.floor(n/60)+'时'+two(n%60)+'分';
 return ['steps','active','basal','sessions','flag','floors','stand','swim'].includes(k)?n.toLocaleString('en-US'):v.toFixed(['kg','lean','dist','bike'].includes(k)?2:1)
}
function partAt(t,z,d){return (t+z-Date.parse(d)/1000)/60}
function mergeNight(d,list){
 let ev=[],active=new Set(),parts=[],o={};
 for(let r of list){if(r.key==='bed')continue;ev.push([r.lo,1,r],[r.hi,0,r])}
 ev.sort((x,y)=>x[0]-y[0]);let prev=0;
 for(let [t,add,r] of ev){
 if(t>prev&&active.size){
 let top=null,rank=-1;
 let tops=[];for(let p of active){let v=p.key==='awake'?6:(p.key==='unspecified'?0:2)+Number(p.w);if(v>rank){rank=v;tops=[p]}else if(v===rank)tops.push(p)}
 tops.sort((x,y)=>x.key<y.key?-1:x.key>y.key?1:x.lo-y.lo||x.hi-y.hi);top=tops[0];
 const clash=rank>=2&&rank<6&&tops.some(p=>p.key!==top.key);if(clash)o.clash=(o.clash||0)+(t-prev)/60;
 parts.push({a:prev,b:t,d,key:clash?'unspecified':top.key,z:top.zone||top.z,z2:t===top.hi?top.z2:top.z})
 }
 if(add)active.add(r);else active.delete(r);prev=t
 }
 let asleep=parts.filter(p=>p.key!=='awake');
 if(!asleep.length)return;
 intervals.push(...asleep);
 let first=asleep[0],last=asleep[asleep.length-1],specific=false;
 o.bedtime=partAt(first.a,first.z,d);o.wake=partAt(last.b,last.z2,d);
 o.sleep=0;for(let p of asleep){let m=(p.b-p.a)/60;o.sleep+=m;o[p.key]=(o[p.key]||0)+m;if(p.key!=='unspecified')specific=true}
 if(o.clash)specific=true;
 if(specific){for(let k of stagesList)o[k]??=0}
 let ar=parts.filter(p=>p.key==='awake'&&p.a>=first.a&&p.b<=last.b);
 const runs=list=>{let out=[];for(let p of list){let r=out.at(-1);if(r&&r.b===p.a)r.b=p.b;else out.push({a:p.a,b:p.b})}return out};
 let bouts=runs(asleep),known=0;
 o.bouts=bouts.length;o.longest=Math.max(...bouts.map(r=>(r.b-r.a)/60));o.gap=0;
 for(let i=1;i<bouts.length;i++)o.gap=Math.max(o.gap,(bouts[i].a-bouts[i-1].b)/60);
 if(ar.length||specific){o.awake=ar.reduce((v,p)=>v+(p.b-p.a)/60,0);o.awakeN=runs(ar).length;known=o.awake}
 o.unknown=Math.max(0,(last.b-first.a)/60-o.sleep-known);
 if(o.clash){db.stageConflict[0]++;db.stageConflict[1]+=o.clash}delete o.clash;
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
 const runs=list=>{let out=[];for(let p of list.sort((x,y)=>x.a-y.a)){let r=out.at(-1);if(r&&p.a<=r.b)r.b=Math.max(r.b,p.b);else out.push({a:p.a,b:p.b})}return out};
 let ev=[],live=new Set(),asleep=[],from=0;db.sleepDays=new Set();
 for(let r of db.sleep){if(r.key==='bed')continue;ev.push([r.lo,1,r],[r.hi,0,r]);if(r.key!=='awake'){db.sleepDays.add(local(r.lo,r.z).slice(0,10));db.sleepDays.add(local(r.hi,r.z2).slice(0,10))}}
 ev.sort((x,y)=>x[0]-y[0]);
 for(let [t,add,r] of ev){
 if(t>from&&live.size){let top=null,rank=-1;for(let p of live){let v=p.key==='awake'?6:(p.key==='unspecified'?0:2)+Number(p.w);if(v>rank){rank=v;top=p}}if(top.key!=='awake')asleep.push({a:from,b:t})}
 if(add)live.add(r);else live.delete(r);from=t}
 const excl=runs([...asleep,...db.work.filter(w=>w.e.t>w.s.t).map(w=>({a:w.s.t,b:w.e.t}))]);
 const T=db.hrT,V=db.hrV,J=db.hrJ,D=db.hrD,order=Uint32Array.from(T.keys()).sort((a,b)=>T[a]-T[b]||J[a]-J[b]||V[a]-V[b]),nDays=db.hrDay.size;
 const all=Array.from({length:nDays},()=>[]),watch=Array.from({length:nDays},()=>[]),wakeAll=Array.from({length:nDays},()=>[]),wakeWatch=Array.from({length:nDays},()=>[]);
 let prev=-1,kept=0,q=0;j=0;
 for(let x of order){
 if(prev>=0&&T[x]===T[prev]&&J[x]===J[prev]&&V[x]===V[prev]){db.dups++;db.n--;continue}
 prev=x;kept++;const t=T[x],v=V[x],w=db.src[J[x]].watch,d=D[x];
 all[d].push(v);if(w)watch[d].push(v);
 while(j<intervals.length&&intervals[j].b<=t)j++;
 if(j<intervals.length&&intervals[j].a<=t){const o=rawDay(intervals[j].d).avg;addAvg(o,'hrSleep',v);if(w)addAvg(o,'hrSleepWatch',v)}
 while(q<excl.length&&excl[q].b<=t)q++;
 if(!(q<excl.length&&excl[q].a<=t)){wakeAll[d].push(v);if(w)wakeWatch[d].push(v)}}
 if(kept)db.counts.set('hr',kept);
 const sum=list=>{if(!list.length)return null;let s=Float64Array.from(list).sort();return {hrAvg:s.reduce((a,b)=>a+b,0)/s.length,hrMed:pct(s,.5),hrMin:s[0],hrMax:s.at(-1),n:s.length}};
 const med=list=>list.length?{med:pct(Float64Array.from(list).sort(),.5),n:list.length}:{med:null,n:0};
 [...db.hrDay.keys()].forEach((d,i)=>{const o=rawDay(d);o.hrS=sum(all[i]);o.hrSW=sum(watch[i]);o.hrW=med(wakeAll[i]);o.hrWW=med(wakeWatch[i]);all[i]=watch[i]=wakeAll[i]=wakeWatch[i]=null});
 db.hrT=[];db.hrV=[];db.hrJ=[];db.hrD=[];db.hrDay=new Map();db.resp=[];intervals=[];
 let seen=new Set(),last=null,unique=[];
 for(let w of db.work.sort((a,b)=>a.s.t-b.s.t)){
 if(w.d>=db.end)continue;
 let id=[w.name,w.s.t,w.e.t].join('/');if(seen.has(id)){db.dups++;continue}seen.add(id);
 if(last&&last.e.t>w.s.t){for(let row of [w,last])if(!row.flags.includes('训练重叠'))row.flags.push('训练重叠')}
 if(!last||last.e.t<w.e.t)last=w;
 unique.push(w);(rawDay(w.d).work??=[]).push(w)
 }
 db.work=unique;for(let d of db.rings.keys())rawDay(d);
 const atTime=new Map(),first=new Map();
 db.weights.forEach((o,i)=>{const a=o.k+'|'+o.s.t;(atTime.get(a)??atTime.set(a,new Set()).get(a)).add(o.v);if(o.s.d>=db.end)return;const f=o.s.d+'|'+o.k,g=first.get(f);if(!g||o.s.t<g.t)first.set(f,{t:o.s.t,list:[i]});else if(o.s.t===g.t)g.list.push(i)});
 db.weights.forEach(o=>o.c=atTime.get(o.k+'|'+o.s.t).size>1);
 for(let [f,g] of first){const [d,k]=f.split('|'),vals=[...new Set(g.list.map(i=>db.weights[i].v))].sort((a,b)=>a-b),v=pct(vals,.5);
 const hit=g.list.filter(i=>db.weights[i].v===v).sort((a,b)=>db.src[db.weights[a].j].key<db.src[db.weights[b].j].key?-1:1);
 (rawDay(d).meas??={})[k]={v,sel:hit.length?hit[0]:-1,conflict:vals.length>1,n:vals.length}}
 for(let o of db.raw.values())delete o.dupe
}
// ==== 读取部分结束 ====
const methodNotes=[
'日期与均值。可选指标是档案里可能没有的类型，例如心率恢复和游泳，档案中完全没有时不建列；有列但某天为空表示当天没有记录，不等于零；表中的 0 是档案明确记录的零。按档案中每条记录的当地日期统计，排除导出当天，跨时区时可能与手机当前显示不同。每个有记录的日期权重相同，缺失的日期不算入平均值，也不填为零。HRV、静息心率等先取每天的均值。体重、腰围、体脂率和瘦体重取每天最早一次测量；最早那一刻有多条不同读数时，取这些读数的中位数并提示冲突，结果不受记录顺序影响。逐次明细保留全部读数，只有和代表值相同的那一条标为入选，同一时刻读数不同的记录标为同刻冲突。每日最早一次称重不等于空腹晨重。每日明细只列有记录的日期，包括明确的零值。训练按开始日归属。相同来源、指标、起止时间及数值相同的记录去重。',
'活动。步数、距离、爬楼层数、能量、锻炼分钟、日照时间、站立小时、骑行和游泳距离每个日期只选一个来源，不同来源不相加。步数默认按 Apple Watch、iPhone、其他来源的顺序取当天第一个有记录的类别。其他指标先用 Apple Watch，没有手表记录时选样本数最多的来源。同类候选中选样本数最多的一个，样本数相同时按固定顺序选，结果不受档案里记录顺序影响，其他候选列在每日明细的「多来源待核对」中。设备型号无法识别的来源归为其他来源，不当作 iPhone。也可以只用 Apple Watch 或只用 iPhone，这时只有未选来源有步数的日期仍列在每日明细中，见「步数来源状态」。每日明细另列 Apple Watch 和 iPhone 各自的步数，个人基准里有按来源分开的步数，「步数来源概况」列出各来源的日期范围和记录条数。全天活动能量、锻炼分钟和站立小时逐项优先取活动圆环，包括零值，缺少时按单一来源合计。站立小时按「已站立」的小时数计。早于 Apple Watch 发售日 2015-04-24 的活动圆环视为占位数据，不计入。同一日期的重复圆环按指标分别处理：相同数值只算一次，空字段不覆盖已有值，数值不同时取较大值作为累计活动量的估算，不相加。静息能量按单一来源合计，先选手表，再按样本数排序。单次训练的能量不加到全天活动能量。活动与静息能量是设备记录，不能直接当作实际热量缺口。',
'睡眠。按入夜日归属，纳入开始于当天 18:00 至次日 14:00 前的片段，以片段开始时的当地时间判断。合并所有已睡片段，只扣除与明确清醒重叠的部分，不计单纯卧床。重叠时清醒优先，其次取手表的具体阶段，再取其他来源的具体阶段。同一优先级的不同阶段（例如深睡和 REM）在同一时段重叠时，无法判断属于哪一个，这段时间计入未分期睡眠，已睡总时长不变。只有笼统睡眠时不推算深睡和 REM。一晚只有卧床或清醒时，睡眠时长记为缺失。首段睡眠开始和末段睡眠结束是当晚已睡片段的最早和最晚时刻，可能包含午后补睡，不等于上床和起床时间，也不能相减得到睡眠时长。每日明细另列两者的完整当地日期时间。已睡区间数和最长连续已睡按相邻已睡片段合并后计算。清醒次数把相邻的清醒片段合为一次，没有清醒或分期记录的晚上清醒次数为空，表示未知，不等于零。无记录间隔是首末跨度中既没有已睡也没有明确清醒的分钟数，不能视为清醒。时长按绝对时间计算，跨夏令时也准确。晨间导出若睡眠尚未结束，应在醒后重新导出。',
'心肺。HRV 使用 SDNN。睡眠呼吸频率和睡眠血氧只取已睡区间内开始的样本，另列全天呼吸频率和全天血氧。VO₂ Max、步行平均心率和一分钟心率恢复只读现有值。每日明细列出每项的样本数。不同设备、佩戴时长及测量条件会影响比较。',
'心率。读取全部有效心率样本，按样本时间的当地日期归属，不逐条导出。每天给出样本均值、中位数、最低值、最高值和样本数。手表在训练时通常采样更密，这些时段在样本里的比重更大，可能影响全天的均值和中位数，它们不是按时间加权的全天平均。睡眠期心率只取落在当晚实际已睡区间内的样本，按晚归属，不含清醒和卧床时段。默认所有来源的心率一起统计，可以切换为只用 Apple Watch，这个设置同时作用于 HRV 和静息心率。',
'清醒非训练期心率（估算）。每天的心率样本先排除所有已睡时段和已记录的训练时段，再取剩余样本的中位数，并列出样本数。已睡时段按所有已睡片段计算，包括午睡和夜间统计窗口以外的片段，清醒优先于已睡，单纯卧床不排除。训练时段用训练记录的开始和结束时间，跨午夜和重叠的训练先合并。时间区间左闭右开。没有记录为训练的走路等日常活动仍计入。当天没有睡眠记录时，无法排除睡眠时段，日表会标注。周期值是每日中位数的等权平均，个人基准的分位数也基于每日中位数。',
'步态。步行速度、步长、双支撑时间占比、步态不对称和步行稳定性多由 iPhone 在走路时自动测量，按天取样本均值。档案中的百分比以 0 到 1 的小数记录，报告换算为百分数，步态不对称的 0 是有效值。这些数值受口袋位置和走路场景影响，适合看长期趋势。',
'训练。相同类型和起止时刻的重复训练只统计一次。时间重叠的不同训练保留并标记。达到 120 分钟、缺少时长或时长大于起止跨度时标记为待确认，超过两小时也可能是正常训练，统计中仍包含这些记录。缺少时长时用起止时间估算。距离和最高心率只取该次训练自带的统计，不用全天数据补。没有训练记录的日期称为未记录训练日，不能证明当天未运动。',
'个人基准。分别统计全部历史和截至导出日前一天的最近 365、180、90、28、7 个自然日。按日期截取窗口，不用最后 N 条记录代替。每个指标先按天或按晚得到一个值，再计算均值、中位数、P10、P25、P75、P90 和总体标准差。分位数用排序后 (n−1)×p 位置的线性插值。明确记录的零参与计算，缺失不补。有效数为 1 时只列该值，少于 7 时标注样本少。覆盖率是有记录的日期占窗口天数的比例，不会超过 100%。按次统计的训练时长，有效数是训练次数，另列有训练的日期数和每周平均次数。个人分位数只用于和自己比较，不是医疗阈值。简报只含部分表，这里提到的个人基准、步数来源概况等表只在历史分析报告和详细报告中。'];
function daily(){
 let only=$('only').value==='watch',src=$('source').value;
 const tag=id=>({watch:'手表',phone:'iPhone',other:'其他'})[db.src[id].kind]+' #'+db.src[id].no,rank=id=>kindRank[db.src[id].kind],key=id=>db.src[id].key;
 days=[];cache={};
 for(let d of [...db.raw.keys()].sort()){
 if(d>=db.end)continue;
 let o=db.raw.get(d),r={d,v:{...o.night},n:{},from:{},multi:{},conflicts:[],byKind:{},span:o.span,work:o.work||[]};
 const hs=only?o.hrSW:o.hrS,hw=only?o.hrWW:o.hrW;
 if(hs){for(let k of ['hrAvg','hrMed','hrMin','hrMax'])r.v[k]=hs[k];r.n.hrAvg=hs.n}
 if(hw?.n){r.v.hrWake=hw.med;r.n.hrWake=hw.n;if(!db.sleepDays.has(d))r.wakeNoSleep=true}
 if(o.hrS&&(o.hrSW?.n||0)<o.hrS.n)r.hrMixed=true;
 for(let k of names){
 let z=o.avg[only&&onlyKeys.includes(k)?k+'Watch':k];if(z){r.v[k]=z[0]/z[1];r.n[k]=z[1]}
 }
 for(let k of measureKeys)if(o.meas?.[k]){r.v[k]=o.meas[k].v;if(o.meas[k].conflict)r.conflicts.push(k)}
 for(let k of sumKeys){
 let value=db.rings.get(d)?.[k];if(Number.isFinite(value)){r.v[k]=value;r.from[k]='圆环';continue}
 let pool=Array.from(o.groups[k]||[]),all=pool.length;
 if(k==='steps')for(let [id,z] of pool){let kd=db.src[id].kind,x=r.byKind[kd];if(!x||z[1]>x[1]||z[1]===x[1]&&key(id)<key(x[2]))r.byKind[kd]=[z[0],z[1],id]}
 if(k==='steps'&&src!=='auto')pool=pool.filter(([id])=>src==='watch'||src==='phone'?db.src[id].kind===src:id===Number(src));
 if(k==='steps'&&pool.length<all)r.excluded=true;
 if(!pool.length)continue;
 const st=k==='steps';
 pool.sort((a,b)=>(st?rank(a[0])-rank(b[0]):Number(db.src[b[0]].watch)-Number(db.src[a[0]].watch))||b[1][1]-a[1][1]||(key(a[0])<key(b[0])?-1:1));
 let [id,t]=pool[0],peers=pool.filter(([j])=>st?db.src[j].kind===db.src[id].kind:db.src[j].watch===db.src[id].watch);
 r.v[k]=t[0];r.from[k]=tag(id);if(st)r.stepKind=db.src[id].kind;
 if(peers.length>1)r.multi[k]=peers.map(([j,z])=>tag(j)+' '+round(z[0],1)+'（'+z[1]+' 条'+(j===id?'，已选':'，未计入')+'）').join('；')
 }
 r.stepStatus=r.v.steps!=null?kinds[r.stepKind]:r.excluded?'仅未选来源有记录':'无记录';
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
const srcLabel=()=>({auto:'每日单一来源，Apple Watch 优先，其次 iPhone，再其次其他来源',watch:'仅 Apple Watch',phone:'仅 iPhone'})[$('source').value]||'指定的单一来源 #'+db.src[Number($('source').value)]?.no;
const hrScope=()=>$('only').value==='watch'?'仅 Apple Watch':'所有来源';
const cols=()=>names.filter(k=>!sparseKeys.includes(k)||days.some(r=>r.v[k]!=null)),sampleCols=()=>avgKeys.filter(k=>!sparseKeys.includes(k)||days.some(r=>r.n[k]));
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
function qualityNotes(mode){
 const count=k=>days.reduce((n,r)=>n+Number(r.v[k]!=null),0),eff=effective();
 const missing=names.filter(k=>!count(k)&&!sparseKeys.includes(k)).map(k=>keys[k][0]),absent=sparseKeys.filter(k=>!count(k)).map(k=>keys[k][0]);
 const main=['hrv','rest','sleep','kg','steps','active','breathN','oxyN'];
 const multi=days.filter(r=>Object.keys(r.multi).length).length,onlyOther=days.filter(r=>r.stepStatus==='仅未选来源有记录'),flagged=db.work.filter(x=>x.flags.length).length;
 const status={};for(let r of days)status[r.stepStatus]=(status[r.stepStatus]||0)+1;
 const gaps=gapRows().slice(1),gapDays=gaps.reduce((n,g)=>n+g[2],0);
 const q=[eff[0].d+' 至 '+eff.at(-1).d+' 中有记录的天数：'+main.map(k=>keys[k][0]+' '+count(k)+' 天').join('，')+'。',
 '步数来源状态：'+Object.entries(status).map(([k,n])=>k+' '+n+' 天').join('，')+'。'+(onlyOther.length?'只有未选来源有步数的日期仍列在每日明细中，最近一天是 '+onlyOther.at(-1).d+'。':''),
 '活动能量有 '+days.filter(r=>r.from.active==='圆环').length+' 天取自活动圆环，其余有值的日期使用单一来源的样本。'+(db.ringsDup?'同一日期的重复圆环记录 '+db.ringsDup+' 条，相同数值只算一次。':''),
 '训练记录共 '+db.work.length+' 次，其中 '+flagged+' 次请确认结束时间。超过两小时也可能是正常训练，统计中仍包含这些记录。',
 '过滤重复记录 '+db.dups+' 条，跳过无法解析或单位不支持的记录 '+db.skipped+' 条。',
 gaps.length?'档案中有 '+gaps.length+' 段完全没有支持指标记录的日期，共 '+gapDays+' 天，见「无记录区间」。':'档案首末日期之间每天都有支持指标的记录。'];
 const runs=[];for(let r of days){if(r.v.steps==null)continue;let s=r.stepStatus,x=runs.at(-1);if(x&&x.s===s&&diff(x.b,r.d)===1){x.b=r.d;x.n++}else runs.push({s,a:r.d,b:r.d,n:1})}
 if(new Set(runs.map(x=>x.s)).size>1){const long=runs.filter(x=>x.n>=14);q.push('步数来源类别有变化，设备更换前后的步数不宜直接比较，请对照「步数来源概况」和个人基准里按来源分开的步数。'+(long.length?'连续 14 天以上的区段：'+long.slice(-8).map(x=>x.s+' '+x.a+' 至 '+x.b+'（'+x.n+' 天）').join('；')+(long.length>8?'；更早还有 '+(long.length-8)+' 段':'')+'。':''))}
 if(db.ringConf.size){const by={};for(let k of db.ringConf.keys()){const m=k.split('|')[1];by[m]=(by[m]||0)+1}q.push('有 '+new Set([...db.ringConf.keys()].map(k=>k.split('|')[0])).size+' 个日期的重复活动圆环数值不同（'+Object.entries(by).map(([m,n])=>keys[m][0]+' '+n+' 天').join('、')+'），取较大值作为当天累计活动量的估算，不相加。如果较小值是事后向下修正的记录，这种取法无法识别。日期和候选值见「需要确认的日期」。')}
 if(db.stageConflict[0])q.push(db.stageConflict[0]+' 晚有不同的睡眠阶段在同一时段重叠，无法判断属于哪个阶段，共 '+Math.round(db.stageConflict[1])+' 分钟计入未分期睡眠，已睡总时长不变。');
 if(db.ringSkipped.length)q.push('忽略 '+db.ringSkipped.length+' 条活动圆环（日期 '+[...new Set(db.ringSkipped)].sort().slice(0,5).join('、')+'）：早于 Apple Watch 发售日 '+ringStart+'，不可能是真实的圆环记录，属于导出中的占位数据。它们不参与日期范围、覆盖率、个人基准、年月周统计和无记录区间。');
 if(multi)q.push(multi+' 天的同一指标有多个同类来源，已按样本数选一个，未相加。请在每日明细的「多来源待核对」列确认。');
 const conflicts=days.filter(r=>r.conflicts.length).length;
 if(conflicts)q.push(conflicts+' 天当天最早的体重或体成分测量在同一时刻有不同读数，日表取这些读数的中位数，中位数不是某条实际读数时，明细里没有标为入选的记录。');
 if(!count('steps')){
 const ids=[...db.stepSources];
 if(!ids.length)q.unshift('档案中没有步数记录。');
 else if($('source').value==='watch')q.unshift((ids.some(i=>db.src[i].watch)?'所选手表没有步数记录，可以换一个来源查看。':'没有识别为 Apple Watch 的步数来源。档案中另有 '+ids.length+' 个其他来源，可以换一个来源查看。')+changeHint);
 else if($('source').value==='phone')q.unshift('没有识别为 iPhone 的步数记录，可以换一个来源查看。'+changeHint);
 else q.unshift('所选来源没有步数记录，可以换一个来源查看。'+changeHint);
 }
 const sides=[];for(let [name,g] of [['参考期',pre],['近期',recent]]){let m=['hrv','rest','sleep','kg','steps'].filter(k=>!g.n[k]).map(k=>keys[k][0]);if(m.length)sides.push(name+'（'+span(g)+'）缺少'+m.join('、'))}
 if(sides.length)q.unshift(sides.join('；')+'，这些指标不计算变化。'+changeHint);
 if(missing.length)q.push('当前没有可用记录的指标为 '+missing.join('、')+'。');
 if(absent.length)q.push('档案中没有以下可选指标，报告不为它们建列：'+absent.join('、')+'。');
 const mixed=days.filter(r=>r.hrMixed).length,noSleep=days.filter(r=>r.wakeNoSleep).length,longW=db.work.filter(w=>w.flags.includes('≥120 分钟')).length;
 if(mixed)q.push(mixed+' 天的心率除 Apple Watch 外还有其他来源，例如胸带或第三方设备。'+($('only').value==='watch'?'当前只用 Apple Watch 的心率。':'当前所有来源一起统计，可以切换为只用 Apple Watch。'));
 if(noSleep)q.push(noSleep+' 天有清醒非训练期心率，但当天没有睡眠记录，无法排除睡眠时段，这些日期的值可能包含睡眠中的心率，不代表全天清醒。');
 if(longW&&days.some(r=>r.v.hrWake!=null))q.push('有 '+longW+' 次训练达到两小时，若其中有忘记结束的训练，清醒非训练期心率会少算这段时间的样本。');
 q.push('来源按设备类别、来源名称和设备型号区分。名称和型号都相同的两台设备无法区分，会视为同一来源。');
 if(db.unknown.size)q.push('因单位或阶段无法识别而跳过的类型包括 '+[...db.unknown].join('、')+'。');
 return mode==='brief'?q.map(t=>t.replace('，见「无记录区间」','，详见历史分析报告').replace('请对照「步数来源概况」和个人基准里按来源分开的步数','历史分析报告里有步数来源概况和按来源分开的步数基准')):q
}
const csvLine=row=>row.map(x=>{
 let t=String(x??'');
 if(typeof x==='string'&&/^\s*[=+@\-\t\r]/.test(t))t="'"+t;
 return /[",\r\n]|^\s|\s$/.test(t)?'"'+t.replace(/"/g,'""')+'"':t
}).join(',');
const txLabels={day:'每日',week:'每周',month:'每月',year:'每年'};
const cell=(g,k)=>g.v[k]==null?'':clockKeys.includes(k)?fmt(k,g.v[k]):round(g.v[k],3);
function dayRows(list=days){
 const ks=cols(),ss=sampleCols(),fs=sumKeys.filter(k=>ks.includes(k)),kd=Object.keys(kinds).filter(k=>days.some(r=>r.byKind[k]));
 return [['日期',...ks.map(title),...ss.map(k=>(k==='hrAvg'?'心率':keys[k][0])+'样本数'),'首段睡眠开始（当地日期时间）','末段睡眠结束（当地日期时间）',...fs.map(k=>keys[k][0]+'来源'),...kd.map(k=>'步数 · '+kinds[k]),'步数来源状态','多来源待核对','同刻读数冲突',...(ks.includes('hrWake')?['清醒非训练期心率缺少睡眠记录']:[])],
 ...list.map(r=>[r.d,...ks.map(k=>cell(r,k)),...ss.map(k=>r.n[k]||0),r.span?.[0]||'',r.span?.[1]||'',...fs.map(k=>r.from[k]||''),...kd.map(k=>r.byKind[k]?round(r.byKind[k][0],3):''),r.stepStatus,Object.entries(r.multi).map(([k,t])=>keys[k][0]+'：'+t).join(' | '),r.conflicts.map(k=>keys[k][0]).join('、'),...(ks.includes('hrWake')?[r.wakeNoSleep?'是':'']:[])])]
}
function periodRows(p,filtered=false){
 let range=filtered?+$('range').value:0,groups=(p==='day'?days.filter(r=>!range||r.d>=shift(db.end,-range)).map(r=>group(r.d,shift(r.d,1),[r])):series(p).filter(g=>!range||g.hi>shift(db.end,-range)));
 const ks=cols(),ss=sampleCols(),fs=sumKeys.filter(k=>ks.includes(k));
 let rows=[['起始日','结束日','区间天数',...ks.flatMap(k=>[title(k),keys[k][0]+'有效天数']),...ss.map(k=>(k==='hrAvg'?'心率':keys[k][0])+'样本数'),...fs.map(k=>keys[k][0]+'来源'),'训练类型与时长','HRV 与心率来源']];
 for(let g of groups)rows.push([g.lo,shift(g.hi,-1),g.len,...ks.flatMap(k=>[cell(g,k),g.n[k]||0]),...ss.map(k=>g.counts[k]||0),...fs.map(k=>[...(g.sources[k]||[])].join(' / ')),g.work.length?sportText(g):'',hrScope()]);
 return rows
}
function compareRows(){const ks=cols();return [['区间','开始','结束','天数',...ks.flatMap(k=>[title(k),keys[k][0]+'有效天数']),'训练类型与时长'],...[['参考期',pre],['近期',recent],['最近七天',week]].map(([k,g])=>[k,g.lo,shift(g.hi,-1),g.len,...ks.flatMap(n=>[cell(g,n),g.n[n]||0]),sportText(g)])]}
function workRows(){return [['当地开始','当地结束','类型','原始类型','时长分钟','能量kcal','能量类型','平均心率bpm','最高心率bpm','距离km','核对备注','计入统计'],...db.work.map(w=>[local(w.s.t,w.s.zone),local(w.e.t,w.e.zone),w.sport,w.name,w.dur==null?'':round(w.dur,3),Number.isFinite(w.kcal)?round(w.kcal,3):'',w.energyType,Number.isFinite(w.hr)?round(w.hr):'',Number.isFinite(w.hrMax)?round(w.hrMax):'',Number.isFinite(w.km)?round(w.km,3):'',w.flags.join('、'),'是'])]}
function measureRows(only){
 return db.weights.map((o,i)=>[o,i]).filter(([o])=>o.s.d<db.end&&(only?o.k===only:o.k!=='kg')).sort((a,b)=>a[0].s.t-b[0].s.t||(a[0].k<b[0].k?-1:a[0].k>b[0].k?1:0)||(db.src[a[0].j].key<db.src[b[0].j].key?-1:db.src[a[0].j].key>db.src[b[0].j].key?1:0)||a[0].v-b[0].v).map(([o,i])=>{
 const raw=db.raw.get(o.s.d);return [local(o.s.t,o.s.zone),keys[o.k][0],round(o.v,4),keys[o.k][1],o.w?'手表':'其他',raw?.meas?.[o.k]?.sel===i?'是':'否',o.c?'是':'']})
}
function weightRows(){return [['当地时间','体重kg','入选日表','同刻冲突'],...measureRows('kg').map(r=>[r[0],r[2],r[5],r[6]])]}
function bodyRows(){return [['当地时间','指标','数值','单位','来源类别','入选日表','同刻冲突'],...measureRows()]}
function sleepRows(){return [['入夜日','当地开始','当地结束','阶段','分钟','识别为手表','纳入统计窗口'],...db.sleep.filter(r=>r.d?r.d<db.end:local(r.lo,r.z).slice(0,10)<db.end).map(r=>[r.d,local(r.lo,r.z),local(r.hi,r.z2),r.key,round((r.hi-r.lo)/60,3),r.w?'是':'否',r.d&&r.key!=='bed'?'是':'否'])]}
function anomalyRows(lo){
 let rows=[['日期','类型','说明']];
 for(let r of days){if(r.d<lo)continue;
 for(let [k,t] of Object.entries(r.multi))rows.push([r.d,keys[k][0]+'有多个同类来源',t]);
 for(let k of r.conflicts)rows.push([r.d,keys[k][0]+'同刻冲突','当天最早一次测量的同一时刻有不同读数，日表取中位数']);
 if(r.stepStatus==='仅未选来源有记录')rows.push([r.d,'步数只有未选来源','按所选来源不计入步数']);
 for(let [kk,vals] of db.ringConf){const [d,m]=kk.split('|');if(d===r.d)rows.push([r.d,'活动圆环重复且数值不同',keys[m][0]+'：候选 '+[...vals].sort((a,b)=>a-b).map(v=>round(v,1)).join(' / ')+'，取 '+round(Math.max(...vals),1)])}
 for(let w of r.work)if(w.flags.length)rows.push([r.d,'请确认训练结束时间',w.sport+' '+fmt('minutes',w.dur)+'：'+w.flags.join('、')])}
 return rows
}
function stats(values){
 const n=values.length,s=[...values].sort((a,b)=>a-b);if(!n)return {n};
 const mean=s.reduce((a,b)=>a+b,0)/n;
 return {n,mean,median:pct(s,.5),p10:pct(s,.1),p25:pct(s,.25),p75:pct(s,.75),p90:pct(s,.9),sd:Math.sqrt(s.reduce((a,b)=>a+(b-mean)**2,0)/n)}
}
const baselineKeys=['kg','waist','fat','lean','steps','dist','floors','active','basal','ex','stand','daylight','bike','swim','hrv','rest','walk','vo2','hrAvg','hrMed','hrMin','hrMax','hrSleep','hrWake','hrr','sleep','breathN','oxyN','breath','oxy','wspeed','wstep','wdouble','wasym','steady'],coreBaseline=['kg','steps','active','basal','ex','hrv','rest','sleep'];
function baselineRows(){
 const rows=[['指标','单位','粒度','窗口','起始日','结束日','有效数','有效日期数','窗口天数','覆盖率','每周平均次数','均值','中位数','P10','P25','P75','P90','标准差','说明']];
 const first=days[0].d,last=shift(db.end,-1),r2=v=>v==null?'':round(v,2);
 const windows=[['全部历史',first],...[365,180,90,28,7].map(n=>['最近 '+n+' 天',shift(db.end,-n)])];
 const line=(name,unit,grain,win,lo,len,vals,dates)=>{
 const t=stats(vals),dayN=new Set(dates).size,notes=[],per=grain==='按次',one=t.n===1;
 if(lo<first)notes.push('档案只覆盖其中 '+diff(first,db.end)+' 天');
 if(!t.n)notes.push('无记录');else if(one)notes.push('单条记录');else if(t.n<7)notes.push('样本少');
 if(per)notes.push('有效数为次数，覆盖率为有训练的日期占窗口天数的比例');
 rows.push([name,unit,grain,win,lo,last,t.n,dayN,len,len?round(dayN/len*100,1)+'%':'',per&&len?round(t.n/len*7,2):'',r2(t.mean),r2(t.median),one?'':r2(t.p10),one?'':r2(t.p25),one?'':r2(t.p75),one?'':r2(t.p90),one?'':r2(t.sd),notes.join('；')])};
 const perDay=(name,unit,grain,pick)=>{for(let [win,lo] of windows){const list=days.filter(r=>r.d>=lo&&pick(r)!=null);line(name,unit,grain,win,lo,diff(lo,db.end),list.map(pick),list.map(r=>r.d))}};
 for(let k of baselineKeys){
 if(!coreBaseline.includes(k)&&!days.some(r=>r.v[k]!=null))continue;
 perDay(keys[k][0],keys[k][1],k==='sleep'||k==='hrSleep'?'按晚':'按天',r=>r.v[k]);
 if(k==='steps')for(let kind of Object.keys(kinds))if(days.some(r=>r.byKind[kind]))perDay('步数 · '+kinds[kind],'步','按天',r=>r.byKind[kind]?.[0])
 }
 const types=new Map();for(let w of db.work)if(w.dur!=null){let x=types.get(w.sport)??types.set(w.sport,[[],[]]).get(w.sport);x[0].push(w.dur);x[1].push(w.d)}
 for(let [sport,[list,dates]] of types)line('每次训练时长 · '+sport,'分钟','按次','全部历史',first,diff(first,db.end),list,dates);
 return rows
}
function stepSourceRows(){
 const span=archiveDays(),len=span.length?diff(span[0],db.end):0,acc={};
 for(let [d,o] of db.raw){if(d>=db.end||!o.groups.steps)continue;
 for(let [id,z] of o.groups.steps){let a=acc[db.src[id].kind]??={src:new Set(),n:0,days:new Set(),lo:d,hi:d};a.src.add(id);a.n+=z[1];a.days.add(d);if(d<a.lo)a.lo=d;if(d>a.hi)a.hi=d}}
 const used={};for(let r of days)if(r.stepKind)used[r.stepKind]=(used[r.stepKind]||0)+1;
 return [['来源类别','来源数','记录条数','有效日期数','首日','末日','覆盖率（占档案日期跨度）','作为当前步数的天数'],...Object.keys(kinds).filter(k=>acc[k]).map(k=>{const a=acc[k];return [kinds[k],a.src.size,a.n,a.days.size,a.lo,a.hi,len?round(a.days.size/len*100,1)+'%':'',used[k]||0]})]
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
 const head=['[Apple 健康历史 · '+modes[mode][0]+' · 格式 4]',
 '档案导出日 '+db.end+'，导出日不计入日统计。档案中可识别的记录日期 '+arch[0]+' 至 '+arch.at(-1)+'，共 '+arch.length+' 天。按当前来源设置有数据的日期 '+eff[0].d+' 至 '+eff.at(-1).d+'，共 '+eff.length+' 天。',
 '参考期 '+span(pre)+'（'+pre.len+' 天），近期 '+span(recent)+'（'+recent.len+' 天），最近七天 '+span(week)+'。比较起点 '+$('cut').value+'，窗口 '+$('window').value+' 天。'+firstWeightText(),
 '步数来源：'+srcLabel()+'。HRV、静息心率、心率日统计、睡眠期心率和清醒非训练期心率：'+hrScope()+'。步行平均心率、一分钟心率恢复、呼吸频率、血氧和 VO₂ Max 不受这个设置影响，取所有来源。训练表里的平均和最高心率来自该次训练自带的统计。来源编号只在本报告内有效，不含设备名称。',
 '只统计以下指标：'+cols().map(k=>keys[k][0]).join('、')+'。档案中没有记录的可选指标不建列。Apple 健康中的其他数据不在本报告内。',
 omitted,
 '缺失的日期不计入平均值，也不填为零。各表描述同一批记录，不能相加。本文件只包含数据和统计说明。',
 '与格式 3 的区别：默认步数来源改为每日单一来源、Apple Watch 优先、其次 iPhone；新增「步数来源概况」表，每日明细新增 Apple Watch 和 iPhone 各自的步数；新增心率日均值、日中位数、日最低、日最高、睡眠期心率、清醒非训练期心率（估算）、一分钟心率恢复、日照时间、站立小时、步行速度、步长、双支撑时间占比、步态不对称、步行稳定性、骑行和游泳距离，档案中没有的不建列；个人基准新增「有效日期数」和「每周平均次数」两列，覆盖率改为有记录的日期占窗口天数；早于 2015-04-24 的占位活动圆环不再计入；HRV 与心率来源设置同时作用于心率日统计、睡眠期心率和清醒非训练期心率，表头列名改为「HRV 与心率来源」。',
 '格式 3 与格式 2 的区别：新增个人基准、体成分明细和无记录区间。每日明细新增清醒次数、已睡区间数、最长连续已睡、已睡区间最长间隔、无记录间隔、首末睡眠的完整日期时间、腰围、体脂率、瘦体重、步行跑步距离、爬楼层数、全部心肺指标的样本数和步数来源状态，「体重同刻冲突」改为「同刻读数冲突」。训练新增最高心率、距离和是否计入统计，体重明细新增同刻冲突。历史分析报告不再含逐段睡眠，改由详细报告提供。'];
 const onlyFull=t=>mode==='brief'?t.replace(/「(步数来源概况|无记录区间|个人基准|体成分明细)」/g,'历史分析报告中的「$1」'):t;
 const s=[{head:head[0],lines:[...head.slice(1),'[统计方法]',...methodNotes,'[覆盖率与质量]',...qualityNotes(mode)].map(onlyFull)}];
 if(mode==='brief'){
 const lo=shift(db.end,-28),alo=shift(db.end,-365);
 s.push(tableSection('阶段对比',compareRows()),tableSection('每月',periodRows('month')),tableSection('最近 28 天每日 · '+lo+' 至 '+shift(db.end,-1),dayRows(days.filter(r=>r.d>=lo))),tableSection('需要确认的日期 · '+alo+' 至 '+shift(db.end,-1),anomalyRows(alo)));
 }else{
 s.push(tableSection('个人基准',baselineRows()),tableSection('步数来源概况',stepSourceRows()),tableSection('阶段对比',compareRows()),...['year','month','week'].map(p=>tableSection(txLabels[p],periodRows(p))),tableSection('每日',dayRows()),tableSection('全部训练',workRows()),tableSection('体重明细',weightRows()));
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
  if(options.source.value==='watch'&&!days.some(r=>r.v.steps!=null)&&db.stepSources.size)console.error('提示：报告里没有步数。--watch-only 只取 Apple Watch 的步数，这份档案的步数来自其他来源。去掉 --watch-only 即可按每日单一来源统计。');
  console.log(output);
}
const usage=`用法：bash HealthReport.command [--detailed | --brief] [--watch-only] <健康档案.zip 或 export.xml>
不加参数：生成历史分析报告 Health-Report-日期.txt，含全部年份的每日记录、训练、称重和每晚睡眠统计。
--detailed：生成详细报告 Health-Detailed-日期.txt，另含逐段睡眠时间。旧版不加参数时附带的睡眠片段改由这个参数提供。
--brief：生成给 AI 的简报 Health-Brief-日期.txt，仅最近 28 天有逐日记录。
--watch-only：步数只用 Apple Watch，不影响心率等其他指标。默认每天只取一个来源，有手表记录用手表，没有时用 iPhone。
HRV 与心率默认取所有来源。需要只用 Apple Watch 的心率，或指定某一个步数设备时，请用网页。
网页：用 Safari 或 Chrome 打开 history/HealthHistory.html。`;
const args=process.argv.slice(2),flags=args.filter(a=>a.startsWith('-')),files=args.filter(a=>!a.startsWith('-'));
const unknownFlags=flags.filter(a=>!['--brief','--detailed','--watch-only','--help','-h'].includes(a));
if(flags.includes('--watch-only'))options.source.value='watch';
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
