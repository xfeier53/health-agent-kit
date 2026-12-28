#!/bin/bash
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.volta/bin:$PATH"
lang=en
has_file=no
other_flags=no
prev=
for arg in "$@"; do
  if [[ $prev == --lang ]]; then lang=$arg
  elif [[ $arg == --lang=* ]]; then lang=${arg#--lang=}
  elif [[ $arg == --lang ]]; then :
  elif [[ $arg == -* ]]; then other_flags=yes
  else has_file=yes
  fi
  prev=$arg
done
if [[ $prev == --lang ]]; then lang=; fi
if ! command -v node >/dev/null && [[ -s "$HOME/.nvm/nvm.sh" ]]; then
  set +u
  . "$HOME/.nvm/nvm.sh"
  set -u
fi
if ! command -v node >/dev/null || ! node -e 'process.exit(Number(process.versions.node.split(".")[0])>=22?0:1)'; then
  if [[ $lang == zh-CN ]]; then
    echo '需要 Node.js 22 或更高版本。可从 https://nodejs.org 安装 LTS 版，也可以直接用浏览器打开 history/HealthHistory.html。' >&2
  else
    echo 'Node.js 22 or later is required. Install the LTS version from https://nodejs.org, or open history/HealthHistory.html in a browser instead.' >&2
  fi
  exit 1
fi
interactive=no
if [[ $has_file == no && $other_flags == no && ( $lang == en || $lang == zh-CN ) ]]; then
  interactive=yes
  if [[ $lang == zh-CN ]]; then prompt='选择 Apple 健康导出的 ZIP 或 XML 文件'; else prompt='Choose the Apple Health export ZIP or XML file'; fi
  input=$(osascript -e "POSIX path of (choose file with prompt \"$prompt\")") || exit 0
  set -- "$@" "$input"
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
const unzipHint=()=>['无法读取健康 ZIP。请先解压，再用这个脚本选择 export.xml 或导出.xml。','Cannot read this health ZIP. Unzip it first, then choose export.xml (or 导出.xml) with this script.'];
const changeHint=()=>tx('如需调整，用 Safari 或 Chrome 打开 history/HealthHistory.html，选择同一个档案，再修改「比较起点」或「步数来源」。','To adjust this, open history/HealthHistory.html in Safari or Chrome, choose the same export, then change "Comparison start" or "Step source".');
// ==== Shared core start: keep this section byte-identical in HealthHistory.html and HealthReport.command ====
let lang='en';
const tx=(zh,en)=>lang==='zh-CN'?zh:en;
const fail=(zh,en)=>{throw Object.assign(Error(tx(zh,en)),{ours:true,zh,en})}, enc=new TextDecoder(),DAY=86400000;
const iso=t=>new Date(t).toISOString().slice(0,10),shift=(d,n)=>iso(Date.parse(d)+n*DAY),diff=(a,b)=>Math.round((Date.parse(b)-Date.parse(a))/DAY);
const today=()=>{let d=new Date();return iso(d.getTime()-d.getTimezoneOffset()*60000)};
const valid=d=>/^\d{4}-\d\d-\d\d$/.test(d)&&Number.isFinite(Date.parse(d))&&iso(Date.parse(d))===d;
async function xmlStream(file){
 const read=async(p,n)=>new DataView(await file.slice(p,p+n).arrayBuffer()),u=(d,i)=>d.getUint32(i,true),w=(d,i)=>d.getUint16(i,true),big=(d,i)=>Number(d.getBigUint64(i,true));
 let tail=await read(Math.max(0,file.size-65600),65600),p=tail.byteLength-22;
 if(file.size<4)fail('文件为空或内容不完整。','The file is empty or incomplete.');
 if(w(await read(0,4),0)!==0x4b50)return [file.stream(),file.size];
 while(p>=0&&u(tail,p)!==0x06054b50)p--;
 if(p<0)fail('ZIP 不完整，请重新传输或解压后选 XML。','The ZIP file is incomplete. Copy it again, or unzip it and choose the XML file.');
 let len=u(tail,p+12),at=u(tail,p+16);
 if(at===4294967295||len===4294967295||w(tail,p+10)===65535){
 let pos=file.size-tail.byteLength+p-20,loc=await read(pos,20);
 if(u(loc,0)!==0x07064b50)fail('请在 Mac 上解压后选择 XML。','Unzip the file on your Mac, then choose the XML file.');
 let z=await read(big(loc,8),56);at=big(z,48);len=big(z,40)}
 if(len>50000000||at+len>file.size)fail('请先解压并选择健康数据 XML。','Unzip the file first, then choose the health data XML file.');
 let cd=await read(at,len),best;
 for(let i=0;i+46<=len&&u(cd,i)===0x02014b50;){
 let nameLen=w(cd,i+28),ex=w(cd,i+30),q=i+46+nameLen,next=q+ex+w(cd,i+32),name=enc.decode(new Uint8Array(cd.buffer,i+46,nameLen)).toLowerCase(),base=name.split('/').pop();
 if(base.endsWith('.xml')&&!base.includes('cda')&&!name.includes('__macosx')&&!base.startsWith('.')){
 let v=[u(cd,i+24),u(cd,i+20),u(cd,i+42)];
 for(let j=q;j+4<=q+ex;j+=4+w(cd,j+2))if(w(cd,j)===1){let k=j+4;v=v.map(n=>{if(n!==4294967295)return n;let a=big(cd,k);k+=8;return a});break}
 let rank=['export.xml','导出.xml','匯出.xml'].includes(base)?1:0;
 if(!best||rank>best.rank||rank===best.rank&&v[0]>best.v[0])best={v,rank,method:w(cd,i+10)};
 }i=next}
 if(!best)fail('未找到健康记录 XML。请使用健康 App 导出的完整档案。','No health records XML found. Use the complete export from the Health app.');
 let [size,compressed,offset]=best.v,h=await read(offset,30);
 if(u(h,0)!==0x04034b50||w(h,6)&1)fail('请解压后直接选择 XML。','Unzip the file and choose the XML file directly.');
 let start=offset+30+w(h,26)+w(h,28),st=file.slice(start,start+compressed).stream();
 if(best.method===0)return [st,size];
 try{if(best.method===8)return [st.pipeThrough(new DecompressionStream('deflate-raw')),size]}catch{}
 fail(...unzipHint())
}
const fields={HeartRateVariabilitySDNN:'hrv',RestingHeartRate:'rest',WalkingHeartRateAverage:'walk',VO2Max:'vo2',OxygenSaturation:'oxy',RespiratoryRate:'breath',BodyMass:'kg',WaistCircumference:'waist',BodyFatPercentage:'fat',LeanBodyMass:'lean',StepCount:'steps',DistanceWalkingRunning:'dist',FlightsClimbed:'floors',ActiveEnergyBurned:'active',BasalEnergyBurned:'basal',AppleExerciseTime:'ex',SleepAnalysis:'sleep',HeartRate:'hr',HeartRateRecoveryOneMinute:'hrr',TimeInDaylight:'daylight',AppleStandHour:'stand',WalkingSpeed:'wspeed',WalkingStepLength:'wstep',WalkingDoubleSupportPercentage:'wdouble',WalkingAsymmetryPercentage:'wasym',AppleWalkingSteadiness:'steady',DistanceCycling:'bike',DistanceSwimming:'swim'};
const sumKeys=['steps','active','basal','ex','dist','floors','daylight','stand','bike','swim'],onlyKeys=['hrv','rest','hrSleep'],measureKeys=['kg','waist','fat','lean'],zeroOk=[...sumKeys,'wasym'];
const avgKeys=['hrv','rest','walk','vo2','breathN','oxyN','breath','oxy','hrAvg','hrSleep','hrWake','hrr','wspeed','wstep','wdouble','wasym','steady'];
const sparseKeys=['hrAvg','hrMed','hrMin','hrMax','hrSleep','hrWake','hrr','daylight','stand','wspeed','wstep','wdouble','wasym','steady','bike','swim'];
const kindRank={watch:0,phone:1,other:2},kindName=k=>({watch:'Apple Watch',phone:'iPhone'})[k]||tx('其他来源','Other sources'),ringStart='2015-04-24';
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
const sportNames={TraditionalStrengthTraining:['传统力量','Traditional strength training'],FunctionalStrengthTraining:['功能性力量','Functional strength training'],Running:['跑步','Running'],Tennis:['网球','Tennis'],Walking:['步行','Walking'],Cycling:['骑行','Cycling'],Swimming:['游泳','Swimming'],HighIntensityIntervalTraining:['间歇训练','High-intensity interval training'],Hiking:['徒步','Hiking'],CoreTraining:['核心训练','Core training'],Yoga:['瑜伽','Yoga'],Elliptical:['椭圆机','Elliptical'],Badminton:['羽毛球','Badminton'],Basketball:['篮球','Basketball'],Rowing:['划船','Rowing'],MixedCardio:['混合有氧','Mixed cardio'],Pilates:['普拉提','Pilates'],Other:['其他','Other']};
const sportName=n=>sportNames[n]?.[lang==='zh-CN'?0:1]||n;
const flagText=f=>({noDur:tx('缺时长','no duration'),long:tx('≥120 分钟','≥120 min'),span:tx('时长大于起止跨度','duration longer than start–end span'),overlap:tx('训练重叠','overlaps another workout')})[f];
const energyText=e=>({total:tx('训练总能量','total workout energy'),active:tx('活动能量','active energy')})[e]||'';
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
 if(!(dur>0)){dur=elapsed||null;flags.push('noDur')}
 if(dur>=120)flags.push('long');
 if(dur>elapsed+2)flags.push('span');
 let kcal=convert('active',a.totalEnergyBurned,a.totalEnergyBurnedUnit),km=convert('dist',a.totalDistance,a.totalDistanceUnit);
 let obj={s,e,d:s.d,name,dur,flags,kcal,energyType:Number.isFinite(kcal)?'total':'',km:Number.isFinite(km)?km:NaN,source:source(a)};
 db.work.push(obj);db.n++;return obj
}
async function parse(file){
 let [stream,size]=await xmlStream(file),reader=stream.getReader(),dec=new TextDecoder(),buf='',n=0,last=0,root=false,closed=false,work=null;
 const tags=/<(?:Record|ExportDate|ActivitySummary|Workout|WorkoutStatistics|HealthData)(?=[\s>])[^>]*>|<\/(?:HealthData|Workout)\s*>/g;
 const relevant=new RegExp('\\btype\\s*=\\s*"HK(?:Quantity|Category)TypeIdentifier('+Object.keys(fields).join('|')+')"'),typeOf=/\btype\s*=\s*"([^"]+)"/;
 while(true){
 let {done,value}=await reader.read();if(done)break;n+=value.length;buf+=dec.decode(value,{stream:true});
 let i=buf.lastIndexOf('>');if(i<0){if(buf.length>16000000)fail('XML 标签过长，请检查文件。','An XML tag is too long. Check the file.');continue}
 let part=buf.slice(0,i+1);buf=buf.slice(i+1);
 for(let m of part.matchAll(tags)){
 let s=m[0];
 if(s.startsWith('<Record')){let hit=relevant.exec(s);if(hit)ingest(attrs(s),fields[hit[1]]);else{let t=(typeOf.exec(s)||[])[1]||'';t=t.replace(/^HK(?:Quantity|Category|Correlation|Data)TypeIdentifier/,'');db.other.set(t,(db.other.get(t)||0)+1)}continue}
 if(s.startsWith('<ActivitySummary')){ring(attrs(s));continue}
 if(s.startsWith('<WorkoutStatistics')){
 if(work&&s.includes('HKQuantityTypeIdentifierHeartRate"')){let a=attrs(s);work.hr=convert('rest',a.average,a.unit);let x=convert('rest',a.maximum,a.unit);if(Number.isFinite(x))work.hrMax=x}
 if(work&&s.includes('HKQuantityTypeIdentifierActiveEnergyBurned')){let a=attrs(s),v=convert('active',a.sum,a.unit);if(Number.isFinite(v)){work.kcal=v;work.energyType='active'}}
 if(work&&/HKQuantityTypeIdentifierDistance\w+"/.test(s)){let a=attrs(s),v=convert('dist',a.sum,a.unit);if(Number.isFinite(v))work.km=v}
 continue}
 if(s.startsWith('</Workout')){work=null;continue}
 if(s.startsWith('<Workout')){work=workout(attrs(s));if(s.endsWith('/>'))work=null;continue}
 if(s.startsWith('<HealthData'))root=true;
 if(s.startsWith('</HealthData'))closed=true;
 if(s.startsWith('<ExportDate'))db.end=(attrs(s).value||'').slice(0,10)
 }
 if(performance.now()-last>55){$('progress').value=n/size;$('state').textContent=tx('正在本机读取 ','Reading on this device ')+Math.min(100,Math.floor(n/size*100))+'% · '+db.n.toLocaleString()+tx(' 条相关记录',' relevant records');await new Promise(r=>setTimeout(r,0));last=performance.now()}
 }
 if(!root||!closed||size!==n)fail('未找到完整的 Apple 健康档案。请检查 ZIP 或导出的 XML。','This is not a complete Apple Health export. Check the ZIP file or the exported XML.');
 if(!db.n)fail('没有可用的相关记录。请检查文件内容和指标单位。','No usable records found. Check the file contents and units.');
 if(!valid(db.end)||db.end>'2200-01-01'||db.end<'1900-01-01')db.end=today();
 for(let o of db.raw.values())delete o.dupe;
 db.src.map((s,i)=>[s.key,i]).sort((a,b)=>a[0]<b[0]?-1:1).forEach(([,i],n)=>db.src[i].no=n+1);
 db.idx.clear();normalize()
}
const keys={
 hrv:['HRV · SDNN','ms','heart','HRV · SDNN','ms'],rest:['静息心率','次/分','heart','Resting heart rate','bpm'],walk:['步行平均心率','次/分','heart','Walking heart rate average','bpm'],vo2:['VO₂ Max','mL/kg/min','heart','VO₂ Max','mL/kg/min'],breathN:['睡眠呼吸频率','次/分','heart','Respiratory rate during sleep','breaths/min'],oxyN:['睡眠血氧','%','heart','Blood oxygen during sleep','%'],breath:['全天呼吸频率','次/分','heart','Respiratory rate (all day)','breaths/min'],oxy:['全天血氧','%','heart','Blood oxygen (all day)','%'],
 hrAvg:['心率日均值','次/分','heart','Daily mean heart rate','bpm'],hrMed:['心率日中位数','次/分','heart','Daily median heart rate','bpm'],hrMin:['心率日最低','次/分','heart','Daily lowest heart rate','bpm'],hrMax:['心率日最高','次/分','heart','Daily highest heart rate','bpm'],hrSleep:['睡眠期心率','次/分','heart','Heart rate during sleep','bpm'],hrWake:['清醒非训练期心率（估算）','次/分','heart','Awake non-workout heart rate (estimated)','bpm'],hrr:['一分钟心率恢复','次/分','heart','Heart rate recovery (1 min)','bpm'],
 sleep:['睡眠时长','分钟','sleep','Sleep duration','min'],bedtime:['首段睡眠开始','时刻','sleep','First sleep start','time'],wake:['末段睡眠结束','时刻','sleep','Last sleep end','time'],deep:['深睡','分钟','sleep','Deep sleep','min'],rem:['REM','分钟','sleep','REM sleep','min'],core:['核心睡眠','分钟','sleep','Core sleep','min'],unspecified:['未分期睡眠','分钟','sleep','Unspecified sleep','min'],awake:['睡眠间清醒','分钟','sleep','Awake during sleep','min'],
 awakeN:['清醒次数','次','sleep','Awakenings','times'],bouts:['已睡区间数','段','sleep','Sleep bouts','bouts'],longest:['最长连续已睡','分钟','sleep','Longest continuous sleep','min'],gap:['已睡区间最长间隔','分钟','sleep','Longest gap between sleep bouts','min'],unknown:['无记录间隔','分钟','sleep','Unrecorded time','min'],
 kg:['体重','kg','activity','Weight','kg'],waist:['腰围','cm','activity','Waist','cm'],fat:['体脂率','%','activity','Body fat','%'],lean:['瘦体重','kg','activity','Lean body mass','kg'],steps:['步数','步','activity','Steps','steps'],dist:['步行跑步距离','km','activity','Walking + running distance','km'],floors:['爬楼层数','层','activity','Flights climbed','floors'],active:['活动能量','kcal','activity','Active energy','kcal'],basal:['静息能量','kcal','activity','Resting energy','kcal'],ex:['锻炼分钟','分钟','activity','Exercise minutes','min'],
 daylight:['日照时间','分钟','activity','Time in daylight','min'],stand:['站立小时','小时','activity','Stand hours','h'],wspeed:['步行速度','km/h','activity','Walking speed','km/h'],wstep:['步长','cm','activity','Step length','cm'],wdouble:['双支撑时间占比','%','activity','Double support time','%'],wasym:['步态不对称','%','activity','Walking asymmetry','%'],steady:['步行稳定性','%','activity','Walking steadiness','%'],bike:['骑行距离','km','activity','Cycling distance','km'],swim:['游泳距离','m','activity','Swimming distance','m'],
 sessions:['训练次数','次','sports','Workouts','workouts'],minutes:['训练总时长','分钟','sports','Workout time','min'],sessionAvg:['每次训练','分钟','sports','Time per workout','min'],flag:['待确认训练','次','sports','Workouts to check','workouts']
};
const names=Object.keys(keys),lab=k=>keys[k][lang==='zh-CN'?0:3],unitOf=k=>keys[k][lang==='zh-CN'?1:4];
const stagesList=['deep','rem','core','unspecified'],clockKeys=['bedtime','wake'],totals=['sessions','flag','minutes'];
const round=(n,p=1)=>Number(n.toFixed(p)),two=n=>String(n).padStart(2,'0');
const pct=(s,p)=>{const x=(s.length-1)*p,i=Math.floor(x),j=Math.ceil(x);return s[i]+(s[j]-s[i])*(x-i)};
function fmt(k,v){
 if(!Number.isFinite(v))return '—';
 let n=Math.round(v);
 if(clockKeys.includes(k)){n=(n%1440+1440)%1440;return two(Math.floor(n/60))+':'+two(n%60)}
 if(['sleep','minutes','longest','gap','unknown'].includes(k))return Math.floor(n/60)+tx('时','h ')+two(n%60)+tx('分','m');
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
 if(last&&last.e.t>w.s.t){for(let row of [w,last])if(!row.flags.includes('overlap'))row.flags.push('overlap')}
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
// ==== End of parsing section ====
const methodNotes=()=>lang==='zh-CN'?[
'日期与均值。部分可选指标（例如心率恢复、游泳）在当前设置下没有可用值时不建列，其他指标可能保留空列。空白或 — 表示没有可用值，不等于零。0 可能是记录值，也可能是计算结果，例如没有匹配的样本。按档案中每条记录的当地日期统计，排除导出当天，跨时区时可能与手机当前显示不同。每个有记录的日期权重相同，缺失的日期不算入平均值，也不填为零。HRV、静息心率等先取每天的均值。体重、腰围、体脂率和瘦体重取每天最早一次测量；最早那一刻有多条不同读数时，取这些读数的中位数并提示冲突，结果不受记录顺序影响。逐次明细保留全部读数，只有和代表值相同的那一条标为入选，同一时刻读数不同的记录标为同刻冲突。每日最早一次称重不等于空腹晨重。每日明细只列有记录的日期，包括明确的零值。训练按开始日归属。相同来源、指标、起止时间及数值相同的记录去重。',
'活动。步数、距离、爬楼层数、能量、锻炼分钟、日照时间、站立小时、骑行和游泳距离每个日期只选一个来源，不同来源不相加。步数默认按 Apple Watch、iPhone、其他来源的顺序取当天第一个有记录的类别。其他指标先用 Apple Watch，没有手表记录时选样本数最多的来源。同类候选中选样本数最多的一个，样本数相同时按固定顺序选，结果不受档案里记录顺序影响，其他候选列在每日明细的「多来源待核对」中。设备型号无法识别的来源归为其他来源，不当作 iPhone。也可以只用 Apple Watch 或只用 iPhone，这时只有未选来源有步数的日期仍列在每日明细中，见「步数来源状态」。每日明细另列 Apple Watch 和 iPhone 各自的步数，个人基准里有按来源分开的步数，「步数来源概况」列出各来源的日期范围和记录条数。全天活动能量、锻炼分钟和站立小时逐项优先取活动圆环，包括零值，缺少时按单一来源合计。站立小时按「已站立」的小时数计。早于 Apple Watch 发售日 2015-04-24 的活动圆环视为占位数据，不计入。同一日期的重复圆环按指标分别处理：相同数值只算一次，空字段不覆盖已有值，数值不同时取较大值作为累计活动量的估算，不相加。静息能量按单一来源合计，先选手表，再按样本数排序。单次训练的能量不加到全天活动能量。活动与静息能量是设备记录，不能直接当作实际热量缺口。',
'睡眠。按入夜日归属，纳入开始于当天 18:00 至次日 14:00 前的片段，以片段开始时的当地时间判断。合并所有已睡片段，只扣除与明确清醒重叠的部分，不计单纯卧床。重叠时清醒优先，其次取手表的具体阶段，再取其他来源的具体阶段。同一优先级的不同阶段（例如深睡和 REM）在同一时段重叠时，无法判断属于哪一个，这段时间计入未分期睡眠，已睡总时长不变。只有笼统睡眠时不推算深睡和 REM。一晚只有卧床或清醒时，睡眠时长记为缺失。首段睡眠开始和末段睡眠结束是当晚已睡片段的最早和最晚时刻，可能包含午后补睡，不等于上床和起床时间，也不能相减得到睡眠时长。每日明细另列两者的完整当地日期时间。已睡区间数和最长连续已睡按相邻已睡片段合并后计算。清醒次数把相邻的清醒片段合为一次，没有清醒或分期记录的晚上清醒次数为空，表示未知，不等于零。无记录间隔是首末跨度中既没有已睡也没有明确清醒的分钟数，不能视为清醒。时长按绝对时间计算，跨夏令时也准确。晨间导出若睡眠尚未结束，应在醒后重新导出。',
'心肺。HRV 使用 SDNN。睡眠呼吸频率和睡眠血氧只取已睡区间内开始的样本，另列全天呼吸频率和全天血氧。VO₂ Max、步行平均心率和一分钟心率恢复只读现有值。每日明细列出每项的样本数。不同设备、佩戴时长及测量条件会影响比较。',
'心率。读取全部有效心率样本，按样本时间的当地日期归属，不逐条导出。每天给出样本均值、中位数、最低值、最高值和样本数。手表在训练时通常采样更密，这些时段在样本里的比重更大，可能影响全天的均值和中位数，它们不是按时间加权的全天平均。睡眠期心率只取落在当晚实际已睡区间内的样本，按晚归属，不含清醒和卧床时段。默认所有来源的心率一起统计，可以切换为只用 Apple Watch，这个设置同时作用于 HRV 和静息心率。',
'清醒非训练期心率（估算）。每天的心率样本先排除所有已睡时段和已记录的训练时段，再取剩余样本的中位数，并列出样本数。已睡时段按所有已睡片段计算，包括午睡和夜间统计窗口以外的片段，清醒优先于已睡，单纯卧床不排除。训练时段用训练记录的开始和结束时间，跨午夜和重叠的训练先合并。时间区间左闭右开。没有记录为训练的走路等日常活动仍计入。当天没有睡眠记录时，无法排除睡眠时段，日表会标注。周期值是每日中位数的等权平均，个人基准的分位数也基于每日中位数。',
'步态。步行速度、步长、双支撑时间占比、步态不对称和步行稳定性多由 iPhone 在走路时自动测量，按天取样本均值。档案中的百分比以 0 到 1 的小数记录，报告换算为百分数，步态不对称的 0 是有效值。这些数值受口袋位置和走路场景影响，适合看长期趋势。',
'训练。相同类型和起止时刻的重复训练只统计一次。时间重叠的不同训练保留并标记。达到 120 分钟、缺少时长或时长明显超过起止跨度时标记为待确认，超过两小时也可能是正常训练，统计中仍包含这些记录。缺少时长时用起止时间估算。距离和最高心率只取该次训练自带的统计，不用全天数据补。没有训练记录的日期称为未记录训练日，不能证明当天未运动。',
'个人基准。分别统计全部历史和截至导出日前一天的最近 365、180、90、28、7 个自然日。按日期截取窗口，不用最后 N 条记录代替。每个指标先按天或按晚得到一个值，再计算均值、中位数、P10、P25、P75、P90 和总体标准差。分位数用排序后 (n−1)×p 位置的线性插值。明确记录的零参与计算，缺失不补。有效数为 1 时只列该值，少于 7 时标注样本少。覆盖率是有记录的日期占窗口天数的比例，不会超过 100%。按次统计的训练时长，有效数是训练次数，另列有训练的日期数和每周平均次数。个人分位数只用于和自己比较，不是医疗阈值。简报只含部分表，这里提到的个人基准、步数来源概况等表只在历史分析报告和详细报告中。']:[
'Dates and averages. Some optional metrics (such as heart rate recovery or swimming) get no column when they have no values under the current settings; other metrics may keep an empty column. A blank or — means no value is available, which is not the same as zero. A zero can be a recorded value or a calculated result, such as a count of zero matching samples. Each record is counted on its local date in the export, and the export day is excluded, so results can differ from what the phone shows now if you crossed time zones. Every date with records has the same weight; dates without records are left out of averages and are not filled with zero. HRV, resting heart rate and similar metrics are first averaged per day. Weight, waist, body fat and lean body mass use the earliest measurement of each day; if that moment has several different readings, their median is used and the conflict is flagged, so the result does not depend on record order. The measurement details keep every reading; only the reading equal to the daily value is marked as used, and different readings at the same moment are marked as same-time conflicts. The earliest weigh-in of a day is not necessarily a fasting morning weight. The daily table lists only dates with records, including explicit zeros. Workouts count on their start date. Records with the same source, metric, start and end time and value count once.',
'Activity. Steps, distance, flights climbed, energy, exercise minutes, time in daylight, stand hours, cycling and swimming distance use one source per date; different sources are never added together. By default, steps come from the first category with records that day, in the order Apple Watch, iPhone, other sources. Other metrics use Apple Watch first and, without watch records, the source with the most samples. Among candidates of the same kind, the one with the most samples is chosen, with a fixed order for ties, so the result does not depend on record order in the export; the other candidates are listed in the "Multiple sources to check" column of the daily table. Sources whose device model cannot be recognised count as other sources, not as iPhone. You can also use only Apple Watch or only iPhone; dates where only an unselected source has steps still appear in the daily table, see "Step source status". The daily table also lists Apple Watch and iPhone steps separately, the personal baselines include steps per source, and "Step source overview" lists each source\'s date range and record count. Daily active energy, exercise minutes and stand hours come from the activity rings first, including zeros, and otherwise from a single source. Stand hours count the hours marked as stood. Activity rings dated before the Apple Watch release on 2015-04-24 are placeholders and are ignored. Duplicate rings for the same date are handled per metric: identical values count once, empty fields do not overwrite existing values, and different values use the larger one as an estimate of the day\'s total, never the sum. Resting energy is summed from a single source, watch first, then by sample count. Energy from individual workouts is not added to daily active energy. Active and resting energy are device estimates and cannot be used directly as an actual calorie deficit.',
'Sleep. Sleep belongs to the night it starts: segments that begin from 18:00 until 14:00 the next day, by local time at the start of each segment. All asleep segments are merged; only time that overlaps explicit awake segments is removed, and time only in bed is not counted. When segments overlap, awake comes first, then watch sleep stages, then stages from other sources. When different stages with the same priority (for example deep and REM) overlap, the time cannot be assigned to either and counts as unspecified sleep; total sleep stays the same. Deep and REM sleep are not estimated when only generic sleep is recorded. A night with only in-bed or awake records has no sleep duration. First sleep start and last sleep end are the earliest and latest asleep moments of the night; they can include an afternoon nap, are not bedtime or wake-up time, and cannot be subtracted to get sleep duration. The daily table also lists both as full local date-times. Sleep bouts and longest continuous sleep are calculated after merging adjacent asleep segments. Adjacent awake segments count as one awakening; nights without awake or stage records have a blank awakening count, which means unknown, not zero. Unrecorded time is the minutes between the first and last segment that are neither asleep nor explicitly awake; it cannot be treated as awake. Durations use absolute time and stay correct across daylight saving changes. If you export in the morning before sleep has ended, export again after waking.',
'Cardio and breathing. HRV uses SDNN. Respiratory rate and blood oxygen during sleep use only samples that start inside asleep intervals; all-day respiratory rate and blood oxygen are listed separately. VO₂ Max, walking heart rate average and heart rate recovery are read as recorded. The daily table lists the sample count for each. Different devices, wearing time and measurement conditions affect comparisons.',
'Heart rate. All valid heart rate samples are read and assigned to the local date of each sample; they are not exported one by one. Each day has the sample mean, median, lowest, highest and sample count. The watch usually samples more often during workouts, so those periods carry more weight and can affect the daily mean and median; these are not time-weighted daily averages. Heart rate during sleep uses only samples inside the night\'s actual asleep intervals, assigned to that night, excluding awake and in-bed time. By default, heart rate from all sources is counted together; you can switch to Apple Watch only, which also applies to HRV and resting heart rate.',
'Awake non-workout heart rate (estimated). For each day, samples during all asleep periods and recorded workouts are removed, and the median of the remaining samples is used, with its sample count. Asleep periods include all asleep segments, including naps and segments outside the night window; awake comes before asleep, and time only in bed is not removed. Workout periods use the recorded start and end times; workouts that cross midnight or overlap are merged first. Intervals include their start and exclude their end. Everyday activity such as walking that was not recorded as a workout is still included. Days without sleep records cannot remove sleep time and are flagged in the daily table. Period values are equal-weight averages of the daily medians, and personal baseline percentiles are also based on daily medians.',
'Walking. Walking speed, step length, double support time, walking asymmetry and walking steadiness are mostly measured automatically by iPhone while you walk and are averaged per day. The export stores these percentages as decimals from 0 to 1, and the report shows them as percentages; a walking asymmetry of 0 is a valid value. These values depend on where the phone is carried and how you walk, so they suit long-term trends.',
'Workouts. Duplicate workouts with the same type, start and end time count once. Different workouts that overlap in time are kept and flagged. Workouts of 120 minutes or more, without a duration, or with a duration clearly longer than the start–end span are flagged for checking; more than two hours can also be a normal workout, and these records stay in the statistics. A missing duration is estimated from the start and end time. Distance and highest heart rate come only from the workout\'s own statistics and are not filled in from all-day data. A date without workout records is a day with no recorded workout; it does not prove you did no exercise.',
'Personal baselines. Statistics cover all history and the last 365, 180, 90, 28 and 7 calendar days up to the day before the export. Windows are cut by date, not by the last N records. Each metric first gets one value per day or per night; then the mean, median, P10, P25, P75, P90 and population standard deviation are calculated. Percentiles use linear interpolation at position (n−1)×p of the sorted values. Recorded zeros are included; missing values are not filled in. With one value, only that value is listed; with fewer than 7, the row is marked as a small sample. Coverage is the share of window days with records and never exceeds 100%. Workout duration is counted per workout: the count is the number of workouts, and the number of workout dates and the average per week are listed too. Personal percentiles are only for comparing with yourself and are not medical thresholds. The AI brief includes only some tables; the personal baselines, step source overview and other tables mentioned here are only in the health history report and the detailed report.'];
function daily(){
 let only=$('only').value==='watch',src=$('source').value;
 const rank=id=>kindRank[db.src[id].kind],key=id=>db.src[id].key;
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
 let value=db.rings.get(d)?.[k];if(Number.isFinite(value)){r.v[k]=value;r.from[k]='ring';continue}
 let pool=Array.from(o.groups[k]||[]),all=pool.length;
 if(k==='steps')for(let [id,z] of pool){let kd=db.src[id].kind,x=r.byKind[kd];if(!x||z[1]>x[1]||z[1]===x[1]&&key(id)<key(x[2]))r.byKind[kd]=[z[0],z[1],id]}
 if(k==='steps'&&src!=='auto')pool=pool.filter(([id])=>src==='watch'||src==='phone'?db.src[id].kind===src:id===Number(src));
 if(k==='steps'&&pool.length<all)r.excluded=true;
 if(!pool.length)continue;
 const st=k==='steps';
 pool.sort((a,b)=>(st?rank(a[0])-rank(b[0]):Number(db.src[b[0]].watch)-Number(db.src[a[0]].watch))||b[1][1]-a[1][1]||(key(a[0])<key(b[0])?-1:1));
 let [id,t]=pool[0],peers=pool.filter(([j])=>st?db.src[j].kind===db.src[id].kind:db.src[j].watch===db.src[id].watch);
 r.v[k]=t[0];r.from[k]=id;if(st)r.stepKind=db.src[id].kind;
 if(peers.length>1)r.multi[k]=peers.map(([j,z])=>tag(j)+' '+round(z[0],1)+tx('（'+z[1]+' 条'+(j===id?'，已选':'，未计入')+'）',' ('+nEn(z[1],'record','records')+', '+(j===id?'selected':'not counted')+')')).join(tx('；','; '))
 }
 r.stepStatus=r.v.steps!=null?r.stepKind:r.excluded?'excluded':'none';
 if(r.work.length){
 r.v.sessions=r.work.length;r.v.flag=r.work.filter(w=>w.flags.length).length;
 const durations=r.work.filter(x=>x.dur!=null);if(durations.length){r.v.minutes=durations.reduce((n,w)=>n+w.dur,0);r.v.sessionAvg=r.v.minutes/durations.length}
 }
 if(Object.keys(r.v).length||r.excluded)days.push(r)
 }
}
const nEn=(n,one,many)=>n+' '+(n===1?one:many);
const tag=id=>({watch:tx('手表','Watch'),phone:'iPhone',other:tx('其他','Other')})[db.src[id].kind]+' #'+db.src[id].no;
const fromText=v=>v==='ring'?tx('圆环','Activity rings'):tag(v);
const stepText=s=>s==='excluded'?tx('仅未选来源有记录','Only unselected sources'):s==='none'?tx('无记录','No records'):kindName(s);
function group(lo,hi,subset){
 let list=subset||days.filter(r=>r.d>=lo&&r.d<hi),g={lo,hi,len:diff(lo,hi),n:{},v:{},counts:{},work:[],sources:{},types:new Map()};
 for(let r of list){
 for(let [k,v] of Object.entries(r.v)){g.v[k]=(g.v[k]||0)+v;g.n[k]=(g.n[k]||0)+1}
 for(let [k,v] of Object.entries(r.n))g.counts[k]=(g.counts[k]||0)+v;
 for(let [k,v] of Object.entries(r.from))(g.sources[k]??=new Set()).add(v);
 for(let w of r.work){g.work.push(w);const sp=sportName(w.name);let a=g.types.get(sp)||[0,0,0];a[0]++;if(w.dur!=null){a[1]+=w.dur;a[2]++}g.types.set(sp,a)}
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
function rangeGroups(p,range){
 const lo=range?shift(db.end,-range):'';
 return series(p).filter(g=>g.hi>lo).map(g=>g.lo>=lo?g:Object.assign(group(lo,g.hi),{part:true}))
}
const span=g=>g.lo+tx(' 至 ',' to ')+shift(g.hi,-1);
const label=(g,p)=>p==='day'?g.lo:p==='week'||g.part?g.lo+' – '+shift(g.hi,-1).slice(g.lo.slice(0,4)===shift(g.hi,-1).slice(0,4)?5:0):g.lo.slice(0,p==='month'?7:4);
function sportText(g){return [...g.types.entries()].map(([k,[n,t,c]])=>tx(k+' '+n+'次'+(c?' / '+Math.round(t)+'分钟':''),k+' ×'+n+(c?' / '+Math.round(t)+' min':''))).join(tx('、','; '))||tx('无训练记录','No workouts recorded')}
const title=k=>lab(k)+' · '+unitOf(k);
const srcLabel=()=>({auto:tx('每日单一来源，Apple Watch 优先，其次 iPhone，再其次其他来源','one source per day: Apple Watch first, then iPhone, then other sources'),watch:tx('仅 Apple Watch','Apple Watch only'),phone:tx('仅 iPhone','iPhone only')})[$('source').value]||tx('指定的单一来源 #','one selected source #')+db.src[Number($('source').value)]?.no;
const hrScope=()=>$('only').value==='watch'?tx('仅 Apple Watch','Apple Watch only'):tx('所有来源','all sources');
const cols=()=>names.filter(k=>!sparseKeys.includes(k)||days.some(r=>r.v[k]!=null)),sampleCols=()=>avgKeys.filter(k=>!sparseKeys.includes(k)||days.some(r=>r.n[k]));
function firstWeightText(){let r=days.find(r=>r.v.kg!=null);return r?tx('首次称重 '+r.d+'，'+fmt('kg',r.v.kg)+' kg。','First weigh-in '+r.d+', '+fmt('kg',r.v.kg)+' kg.'):tx('档案中没有可用的称重记录。','The export has no usable weigh-ins.')}
function noDaysReason(){
 if(![...db.raw.keys()].some(d=>d<db.end))return tx('档案中只有导出当天（'+db.end+'）的记录。导出当天不计入统计，至少需要一个完整日期。','The export only has records from the export day ('+db.end+'). The export day is not counted; at least one full date is needed.');
 if(days.length&&!effective().length)return tx('按当前步数来源没有可用数据：档案里只有未选来源的步数记录。','No data for the current step source: the export only has steps from unselected sources. ')+changeHint();
 return tx('当前来源设置下没有可用日期。','No dates have data with the current source settings. ')+changeHint()
}
const effective=()=>days.filter(r=>Object.keys(r.v).length);
const archiveDays=()=>[...db.raw.keys()].filter(d=>d<db.end).sort();
function gapRows(){
 let rows=[tx(['开始','结束','天数'],['Start','End','Days'])],a=archiveDays();
 for(let i=1;i<a.length;i++){let n=diff(a[i-1],a[i])-1;if(n>0)rows.push([shift(a[i-1],1),shift(a[i],-1),n])}
 return rows
}
function qualityNotes(mode){
 const count=k=>days.reduce((n,r)=>n+Number(r.v[k]!=null),0),eff=effective(),brief=mode==='brief';
 const missing=names.filter(k=>!count(k)&&!sparseKeys.includes(k)).map(k=>lab(k)),absent=sparseKeys.filter(k=>!count(k)).map(k=>lab(k));
 const main=['hrv','rest','sleep','kg','steps','active','breathN','oxyN'],list=a=>a.join(tx('、',', '));
 const multi=days.filter(r=>Object.keys(r.multi).length).length,onlyOther=days.filter(r=>r.stepStatus==='excluded'),flagged=db.work.filter(x=>x.flags.length).length;
 const status={};for(let r of days)status[r.stepStatus]=(status[r.stepStatus]||0)+1;
 const gaps=gapRows().slice(1),gapDays=gaps.reduce((n,g)=>n+g[2],0);
 const q=[tx(eff[0].d+' 至 '+eff.at(-1).d+' 中有记录的天数：'+main.map(k=>lab(k)+' '+count(k)+' 天').join('，')+'。','Days with records from '+eff[0].d+' to '+eff.at(-1).d+': '+main.map(k=>lab(k)+' '+nEn(count(k),'day','days')).join(', ')+'.'),
 tx('步数来源状态：'+Object.entries(status).map(([k,n])=>stepText(k)+' '+n+' 天').join('，')+'。'+(onlyOther.length?'只有未选来源有步数的日期仍列在每日明细中，最近一天是 '+onlyOther.at(-1).d+'。':''),'Step source status: '+Object.entries(status).map(([k,n])=>stepText(k)+' '+nEn(n,'day','days')).join(', ')+'.'+(onlyOther.length?' Dates where only unselected sources have steps are still listed in the daily table; the latest is '+onlyOther.at(-1).d+'.':'')),
 tx('活动能量有 '+days.filter(r=>r.from.active==='ring').length+' 天取自活动圆环，其余有值的日期使用单一来源的样本。'+(db.ringsDup?'同一日期的重复圆环记录 '+db.ringsDup+' 条，相同数值只算一次。':''),(days.some(r=>r.from.active==='ring')?'Active energy comes from the activity rings on '+nEn(days.filter(r=>r.from.active==='ring').length,'day','days')+'; other dates with values use samples from a single source.':'No active energy comes from the activity rings; dates with values use samples from a single source.')+(db.ringsDup?' '+nEn(db.ringsDup,'duplicate ring record','duplicate ring records')+' for the same date; identical values count once.':'')),
 !db.work.length?tx('档案中没有训练记录。','The export has no workout records.'):!flagged?tx('训练记录共 '+db.work.length+' 次。',nEn(db.work.length,'workout','workouts')+' recorded.'):tx('训练记录共 '+db.work.length+' 次，其中 '+flagged+' 次请确认结束时间。超过两小时也可能是正常训练，统计中仍包含这些记录。',nEn(db.work.length,'workout','workouts')+' recorded; '+(flagged===1?'1 needs its':flagged+' need their')+' end time checked. More than two hours can also be a normal workout, and these records stay in the statistics.'),
 tx('过滤重复记录 '+db.dups+' 条，跳过无法解析或单位不支持的记录 '+db.skipped+' 条。',nEn(db.dups,'duplicate record','duplicate records')+' removed; '+nEn(db.skipped,'record','records')+' skipped (unreadable or in an unsupported unit).'),
 gaps.length?tx('档案中有 '+gaps.length+' 段完全没有支持指标记录的日期，共 '+gapDays+' 天'+(brief?'，详见历史分析报告':'，见「无记录区间」')+'。','The export has '+nEn(gaps.length,'stretch','stretches')+' of dates with no records for any supported metric, '+nEn(gapDays,'day','days')+' in total'+(brief?' (details in the health history report)':' (see "Gaps without records")')+'.'):tx('档案首末日期之间每天都有支持指标的记录。','Every date between the first and last date of the export has records for supported metrics.')];
 const runs=[];for(let r of days){if(r.v.steps==null)continue;let s=r.stepStatus,x=runs.at(-1);if(x&&x.s===s&&diff(x.b,r.d)===1){x.b=r.d;x.n++}else runs.push({s,a:r.d,b:r.d,n:1})}
 if(new Set(runs.map(x=>x.s)).size>1){const long=runs.filter(x=>x.n>=14);q.push(tx('步数来源类别有变化，设备更换前后的步数不宜直接比较，'+(brief?'历史分析报告里有步数来源概况和按来源分开的步数基准':'请对照「步数来源概况」和个人基准里按来源分开的步数')+'。'+(long.length?'连续 14 天以上的区段：'+long.slice(-8).map(x=>stepText(x.s)+' '+x.a+' 至 '+x.b+'（'+x.n+' 天）').join('；')+(long.length>8?'；更早还有 '+(long.length-8)+' 段':'')+'。':''),'The step source category changes over time, so steps before and after a device change are not directly comparable; '+(brief?'the health history report has the step source overview and per-source step baselines':'compare with "Step source overview" and the per-source steps in the personal baselines')+'.'+(long.length?' Stretches of 14 days or more: '+long.slice(-8).map(x=>stepText(x.s)+' '+x.a+' to '+x.b+' ('+nEn(x.n,'day','days')+')').join('; ')+(long.length>8?'; '+nEn(long.length-8,'earlier stretch','earlier stretches'):'')+'.':'')))}
 if(db.ringConf.size){const by={};for(let k of db.ringConf.keys()){const m=k.split('|')[1];by[m]=(by[m]||0)+1}const nd=new Set([...db.ringConf.keys()].map(k=>k.split('|')[0])).size;q.push(tx('有 '+nd+' 个日期的重复活动圆环数值不同（'+Object.entries(by).map(([m,n])=>lab(m)+' '+n+' 天').join('、')+'），取较大值作为当天累计活动量的估算，不相加。如果较小值是事后向下修正的记录，这种取法无法识别。日期和候选值见「需要确认的日期」。',nEn(nd,'date has','dates have')+' duplicate activity rings with different values ('+Object.entries(by).map(([m,n])=>lab(m)+' '+nEn(n,'day','days')).join(', ')+'). The larger value is used as an estimate of the day\'s total, never the sum. If the smaller value was a later downward correction, this cannot be detected. Dates and candidate values are in "Dates to check".'))}
 if(db.stageConflict[0])q.push(tx(db.stageConflict[0]+' 晚有不同的睡眠阶段在同一时段重叠，无法判断属于哪个阶段，共 '+Math.round(db.stageConflict[1])+' 分钟计入未分期睡眠，已睡总时长不变。','On '+nEn(db.stageConflict[0],'night','nights')+', different sleep stages overlap in the same period and cannot be assigned; '+Math.round(db.stageConflict[1])+' minutes count as unspecified sleep, and total sleep is unchanged.'));
 if(db.ringSkipped.length)q.push(tx('忽略 '+db.ringSkipped.length+' 条活动圆环（日期 '+[...new Set(db.ringSkipped)].sort().slice(0,5).join('、')+'）：早于 Apple Watch 发售日 '+ringStart+'，不可能是真实的圆环记录，属于导出中的占位数据。它们不参与日期范围、覆盖率、个人基准、年月周统计和无记录区间。',nEn(db.ringSkipped.length,'activity ring','activity rings')+' ignored ('+(new Set(db.ringSkipped).size===1?'date ':'dates ')+[...new Set(db.ringSkipped)].sort().slice(0,5).join(', ')+'): '+(db.ringSkipped.length===1?'it is dated before the Apple Watch release on '+ringStart+', so it cannot be a real ring record and is a placeholder in the export. It is left out':'they are dated before the Apple Watch release on '+ringStart+', so they cannot be real ring records and are placeholders in the export. They are left out')+' of date ranges, coverage, personal baselines, yearly, monthly and weekly statistics and gaps.'));
 if(multi)q.push(tx(multi+' 天的同一指标有多个同类来源，已按样本数选一个，未相加。请在每日明细的「多来源待核对」列确认。','On '+nEn(multi,'day','days')+' a metric has several sources of the same kind; one was chosen by sample count, not added together. Check the "Multiple sources to check" column of the daily table.'));
 const conflicts=days.filter(r=>r.conflicts.length).length;
 if(conflicts)q.push(tx(conflicts+' 天当天最早的体重或体成分测量在同一时刻有不同读数，日表取这些读数的中位数，中位数不是某条实际读数时，明细里没有标为入选的记录。','On '+nEn(conflicts,'day','days')+' the earliest weight or body composition measurement has different readings at the same moment. The daily table uses their median; when the median is not an actual reading, no reading is marked as selected in the details.'));
 if(!count('steps')){
 const ids=[...db.stepSources];
 if(!ids.length)q.unshift(tx('档案中没有步数记录。','The export has no step records.'));
 else if($('source').value==='watch')q.unshift((ids.some(i=>db.src[i].watch)?tx('所选手表没有步数记录，可以换一个来源查看。','The selected watch has no step records; try another source. '):tx('没有识别为 Apple Watch 的步数来源。档案中另有 '+ids.length+' 个其他来源，可以换一个来源查看。','No step source was recognised as Apple Watch. The export has '+nEn(ids.length,'other source','other sources')+'; try another source. '))+changeHint());
 else if($('source').value==='phone')q.unshift(tx('没有识别为 iPhone 的步数记录，可以换一个来源查看。','No step records were recognised as iPhone; try another source. ')+changeHint());
 else q.unshift(tx('所选来源没有步数记录，可以换一个来源查看。','The selected source has no step records; try another source. ')+changeHint());
 }
 const sides=[];for(let [name,g] of [[tx('参考期','Reference period'),pre],[tx('近期','Recent period'),recent]]){let m=['hrv','rest','sleep','kg','steps'].filter(k=>!g.n[k]).map(k=>lab(k));if(m.length)sides.push(tx(name+'（'+span(g)+'）缺少'+m.join('、'),name+' ('+span(g)+') has no '+m.join(', ')))}
 if(sides.length)q.unshift(sides.join(tx('；','; '))+tx('，这些指标不计算变化。','. No change is calculated for these metrics. ')+changeHint());
 if(missing.length)q.push(tx('当前设置下没有可用值的指标：','Metrics with no values under the current settings: ')+list(missing)+tx('。','.'));
 if(absent.length)q.push(tx('当前设置下没有可用值的可选指标，报告不为它们建列：','Optional metrics with no values under the current settings, so the report has no column for them: ')+list(absent)+tx('。','.'));
 const mixed=[...db.raw].filter(([d,o])=>d<db.end&&o.hrS&&(o.hrSW?.n||0)<o.hrS.n).length,noSleep=days.filter(r=>r.wakeNoSleep).length,longW=db.work.filter(w=>w.flags.includes('long')).length;
 if(mixed)q.push(tx('有 '+mixed+' 天包含非 Apple Watch 的心率样本。','On '+nEn(mixed,'day','days')+' there are heart rate samples not from Apple Watch. ')+($('only').value==='watch'?tx('当前只用 Apple Watch 的心率，这些样本未计入。','Only Apple Watch heart rate is used now, so these samples are not counted.'):tx('当前所有来源一起统计，可以切换为只用 Apple Watch。','All sources are counted together now; you can switch to Apple Watch only.')));
 if(noSleep)q.push(tx(noSleep+' 天有清醒非训练期心率，但当天没有睡眠记录，无法排除睡眠时段，这些日期的值可能包含睡眠中的心率，不代表全天清醒。','On '+nEn(noSleep,'day','days')+' there is an awake non-workout heart rate but no sleep record, so sleep time cannot be removed; these values may include heart rate during sleep and do not represent being awake all day.'));
 if(longW&&days.some(r=>r.v.hrWake!=null))q.push(tx('有 '+longW+' 次训练达到两小时，若其中有忘记结束的训练，清醒非训练期心率会少算这段时间的样本。',nEn(longW,'workout lasts','workouts last')+' two hours or more. If a workout was not ended on time, awake non-workout heart rate misses the samples from that period.'));
 q.push(tx('来源按设备类别、来源名称和设备型号区分。名称和型号都相同的两台设备无法区分，会视为同一来源。','Sources are told apart by device category, source name and device model. Two devices with the same name and model cannot be told apart and count as one source.'));
 if(db.unknown.size)q.push(tx('因单位或阶段无法识别而跳过的类型包括 ','Types skipped because the unit or stage was not recognised include ')+list([...db.unknown])+tx('。','.'));
 return q
}
const csvLine=row=>row.map(x=>{
 let t=String(x??'');
 if(typeof x==='string'&&/^\s*[=+@\-\t\r]/.test(t))t="'"+t;
 return /[",\r\n]|^\s|\s$/.test(t)?'"'+t.replace(/"/g,'""')+'"':t
}).join(',');
const txLabels=()=>({day:tx('每日','Daily'),week:tx('每周','Weekly'),month:tx('每月','Monthly'),year:tx('每年','Yearly')});
const cell=(g,k)=>g.v[k]==null?'':clockKeys.includes(k)?fmt(k,g.v[k]):round(g.v[k],3);
const yes=()=>tx('是','yes'),no=()=>tx('否','no');
const samplesHead=k=>tx((k==='hrAvg'?'心率':lab(k))+'样本数',(k==='hrAvg'?'Heart rate':lab(k))+' samples'),validHead=k=>lab(k)+tx('有效天数',' valid days'),sourceHead=k=>lab(k)+tx('来源',' source');
function dayRows(list=days){
 const ks=cols(),ss=sampleCols(),fs=sumKeys.filter(k=>ks.includes(k)),kd=Object.keys(kindRank).filter(k=>days.some(r=>r.byKind[k]));
 return [[tx('日期','Date'),...ks.map(title),...ss.map(samplesHead),tx('首段睡眠开始（当地日期时间）','First sleep start (local date-time)'),tx('末段睡眠结束（当地日期时间）','Last sleep end (local date-time)'),...fs.map(sourceHead),...kd.map(k=>tx('步数 · ','Steps · ')+kindName(k)),tx('步数来源状态','Step source status'),tx('多来源待核对','Multiple sources to check'),tx('同刻读数冲突','Same-time reading conflicts'),...(ks.includes('hrWake')?[tx('清醒非训练期心率缺少睡眠记录','Awake non-workout heart rate without sleep record')]:[])],
 ...list.map(r=>[r.d,...ks.map(k=>cell(r,k)),...ss.map(k=>r.n[k]||0),r.span?.[0]||'',r.span?.[1]||'',...fs.map(k=>r.from[k]!=null?fromText(r.from[k]):''),...kd.map(k=>r.byKind[k]?round(r.byKind[k][0],3):''),stepText(r.stepStatus),Object.entries(r.multi).map(([k,t])=>lab(k)+tx('：',': ')+t).join(' | '),r.conflicts.map(k=>lab(k)).join(tx('、',', ')),...(ks.includes('hrWake')?[r.wakeNoSleep?yes():'']:[])])]
}
function periodRows(p,filtered=false){
 let range=filtered?+$('range').value:0,groups=p==='day'?days.filter(r=>!range||r.d>=shift(db.end,-range)).map(r=>group(r.d,shift(r.d,1),[r])):rangeGroups(p,range);
 const ks=cols(),ss=sampleCols(),fs=sumKeys.filter(k=>ks.includes(k));
 let rows=[[tx('起始日','Start'),tx('结束日','End'),tx('区间天数','Days'),...ks.flatMap(k=>[title(k),validHead(k)]),...ss.map(samplesHead),...fs.map(sourceHead),tx('训练类型与时长','Workout types and time'),tx('HRV 与心率来源','HRV and heart rate sources')]];
 for(let g of groups)rows.push([g.lo,shift(g.hi,-1),g.len,...ks.flatMap(k=>[cell(g,k),g.n[k]||0]),...ss.map(k=>g.counts[k]||0),...fs.map(k=>[...(g.sources[k]||[])].map(fromText).join(' / ')),g.work.length?sportText(g):'',hrScope()]);
 return rows
}
function compareRows(){const ks=cols();return [[tx('区间','Period'),tx('开始','Start'),tx('结束','End'),tx('天数','Days'),...ks.flatMap(k=>[title(k),validHead(k)]),tx('训练类型与时长','Workout types and time')],...[[tx('参考期','Reference period'),pre],[tx('近期','Recent period'),recent],[tx('最近七天','Last 7 days'),week]].map(([k,g])=>[k,g.lo,shift(g.hi,-1),g.len,...ks.flatMap(n=>[cell(g,n),g.n[n]||0]),sportText(g)])]}
function workRows(){return [tx(['当地开始','当地结束','类型','原始类型','时长分钟','能量kcal','能量类型','平均心率bpm','最高心率bpm','距离km','核对备注','计入统计'],['Local start','Local end','Type','Raw type','Duration min','Energy kcal','Energy type','Average HR bpm','Highest HR bpm','Distance km','Check notes','Counted']),...db.work.map(w=>[local(w.s.t,w.s.zone),local(w.e.t,w.e.zone),sportName(w.name),w.name,w.dur==null?'':round(w.dur,3),Number.isFinite(w.kcal)?round(w.kcal,3):'',energyText(w.energyType),Number.isFinite(w.hr)?round(w.hr):'',Number.isFinite(w.hrMax)?round(w.hrMax):'',Number.isFinite(w.km)?round(w.km,3):'',w.flags.map(flagText).join(tx('、','; ')),yes()])]}
function measureRows(only){
 return db.weights.map((o,i)=>[o,i]).filter(([o])=>o.s.d<db.end&&(only?o.k===only:o.k!=='kg')).sort((a,b)=>a[0].s.t-b[0].s.t||(a[0].k<b[0].k?-1:a[0].k>b[0].k?1:0)||(db.src[a[0].j].key<db.src[b[0].j].key?-1:db.src[a[0].j].key>db.src[b[0].j].key?1:0)||a[0].v-b[0].v).map(([o,i])=>{
 const raw=db.raw.get(o.s.d);return [local(o.s.t,o.s.zone),lab(o.k),round(o.v,4),unitOf(o.k),o.w?tx('手表','Watch'):tx('其他','Other'),raw?.meas?.[o.k]?.sel===i?yes():no(),o.c?yes():'']})
}
function weightRows(){return [tx(['当地时间','体重kg','入选日表','同刻冲突'],['Local time','Weight kg','Used in daily table','Same-time conflict']),...measureRows('kg').map(r=>[r[0],r[2],r[5],r[6]])]}
function bodyRows(){return [tx(['当地时间','指标','数值','单位','来源类别','入选日表','同刻冲突'],['Local time','Metric','Value','Unit','Source category','Used in daily table','Same-time conflict']),...measureRows()]}
function sleepRows(){return [tx(['入夜日','当地开始','当地结束','阶段','分钟','识别为手表','纳入统计窗口'],['Night of','Local start','Local end','Stage','Minutes','From watch','In night window']),...db.sleep.filter(r=>r.d?r.d<db.end:local(r.lo,r.z).slice(0,10)<db.end).map(r=>[r.d,local(r.lo,r.z),local(r.hi,r.z2),r.key,round((r.hi-r.lo)/60,3),r.w?yes():no(),r.d&&r.key!=='bed'?yes():no()])]}
function anomalyRows(lo){
 let rows=[tx(['日期','类型','说明'],['Date','Type','Details'])];
 for(let r of days){if(r.d<lo)continue;
 for(let [k,t] of Object.entries(r.multi))rows.push([r.d,tx(lab(k)+'有多个同类来源',lab(k)+': several sources of the same kind'),t]);
 for(let k of r.conflicts)rows.push([r.d,tx(lab(k)+'同刻冲突',lab(k)+': same-time conflict'),tx('当天最早一次测量的同一时刻有不同读数，日表取中位数','The earliest measurement of the day has different readings at the same moment; the daily table uses the median')]);
 if(r.stepStatus==='excluded')rows.push([r.d,tx('步数只有未选来源','Steps only from unselected sources'),tx('按所选来源不计入步数','Not counted as steps with the selected source')]);
 for(let [kk,vals] of db.ringConf){const [d,m]=kk.split('|');if(d===r.d)rows.push([r.d,tx('活动圆环重复且数值不同','Duplicate activity rings with different values'),lab(m)+tx('：候选 ',': candidates ')+[...vals].sort((a,b)=>a-b).map(v=>round(v,1)).join(' / ')+tx('，取 ',', using ')+round(Math.max(...vals),1)])}
 for(let w of r.work)if(w.flags.length)rows.push([r.d,tx('请确认训练结束时间','Check workout end time'),sportName(w.name)+' '+fmt('minutes',w.dur)+tx('：',': ')+w.flags.map(flagText).join(tx('、',', '))])}
 return rows
}
function stats(values){
 const n=values.length,s=[...values].sort((a,b)=>a-b);if(!n)return {n};
 const mean=s.reduce((a,b)=>a+b,0)/n;
 return {n,mean,median:pct(s,.5),p10:pct(s,.1),p25:pct(s,.25),p75:pct(s,.75),p90:pct(s,.9),sd:Math.sqrt(s.reduce((a,b)=>a+(b-mean)**2,0)/n)}
}
const baselineKeys=['kg','waist','fat','lean','steps','dist','floors','active','basal','ex','stand','daylight','bike','swim','hrv','rest','walk','vo2','hrAvg','hrMed','hrMin','hrMax','hrSleep','hrWake','hrr','sleep','breathN','oxyN','breath','oxy','wspeed','wstep','wdouble','wasym','steady'],coreBaseline=['kg','steps','active','basal','ex','hrv','rest','sleep'];
function baselineRows(){
 const rows=[tx(['指标','单位','粒度','窗口','起始日','结束日','有效数','有效日期数','窗口天数','覆盖率','每周平均次数','均值','中位数','P10','P25','P75','P90','标准差','说明'],['Metric','Unit','Grain','Window','Start','End','Count','Dates with values','Window days','Coverage','Average per week','Mean','Median','P10','P25','P75','P90','Standard deviation','Notes'])];
 const first=days[0].d,last=shift(db.end,-1),r2=v=>v==null?'':round(v,2),grains={night:tx('按晚','per night'),day:tx('按天','per day'),session:tx('按次','per workout')};
 const windows=[[tx('全部历史','All history'),first],...[365,180,90,28,7].map(n=>[tx('最近 '+n+' 天','Last '+n+' days'),shift(db.end,-n)])];
 const line=(name,unit,grain,win,lo,len,vals,dates)=>{
 const t=stats(vals),dayN=new Set(dates).size,notes=[],per=grain==='session',one=t.n===1;
 if(lo<first)notes.push(tx('档案只覆盖其中 '+diff(first,db.end)+' 天','the export covers only '+diff(first,db.end)+' of these days'));
 if(!t.n)notes.push(tx('无记录','no records'));else if(one)notes.push(tx('单条记录','single record'));else if(t.n<7)notes.push(tx('样本少','small sample'));
 if(per)notes.push(tx('有效数为次数，覆盖率为有训练的日期占窗口天数的比例','count is the number of workouts; coverage is the share of window days with a workout'));
 rows.push([name,unit,grains[grain],win,lo,last,t.n,dayN,len,len?round(dayN/len*100,1)+'%':'',per&&len?round(t.n/len*7,2):'',r2(t.mean),r2(t.median),one?'':r2(t.p10),one?'':r2(t.p25),one?'':r2(t.p75),one?'':r2(t.p90),one?'':r2(t.sd),notes.join(tx('；','; '))])};
 const perDay=(name,unit,grain,pick)=>{for(let [win,lo] of windows){const list=days.filter(r=>r.d>=lo&&pick(r)!=null);line(name,unit,grain,win,lo,diff(lo,db.end),list.map(pick),list.map(r=>r.d))}};
 for(let k of baselineKeys){
 if(!coreBaseline.includes(k)&&!days.some(r=>r.v[k]!=null))continue;
 perDay(lab(k),unitOf(k),k==='sleep'||k==='hrSleep'?'night':'day',r=>r.v[k]);
 if(k==='steps')for(let kind of Object.keys(kindRank))if(days.some(r=>r.byKind[kind]))perDay(tx('步数 · ','Steps · ')+kindName(kind),unitOf('steps'),'day',r=>r.byKind[kind]?.[0])
 }
 const types=new Map();for(let w of db.work)if(w.dur!=null){const sp=sportName(w.name);let x=types.get(sp)??types.set(sp,[[],[]]).get(sp);x[0].push(w.dur);x[1].push(w.d)}
 for(let [sport,[list,dates]] of types)line(tx('每次训练时长 · ','Workout duration · ')+sport,unitOf('minutes'),'session',tx('全部历史','All history'),first,diff(first,db.end),list,dates);
 return rows
}
function stepSourceRows(){
 const span=archiveDays(),len=span.length?diff(span[0],db.end):0,acc={};
 for(let [d,o] of db.raw){if(d>=db.end||!o.groups.steps)continue;
 for(let [id,z] of o.groups.steps){let a=acc[db.src[id].kind]??={src:new Set(),n:0,days:new Set(),lo:d,hi:d};a.src.add(id);a.n+=z[1];a.days.add(d);if(d<a.lo)a.lo=d;if(d>a.hi)a.hi=d}}
 const used={};for(let r of days)if(r.stepKind)used[r.stepKind]=(used[r.stepKind]||0)+1;
 return [tx(['来源类别','来源数','记录条数','有效日期数','首日','末日','覆盖率（占档案日期跨度）','作为当前步数的天数'],['Source category','Sources','Records','Dates with values','First date','Last date','Coverage (of export date span)','Days used as steps']),...Object.keys(kindRank).filter(k=>acc[k]).map(k=>{const a=acc[k];return [kindName(k),a.src.size,a.n,a.days.size,a.lo,a.hi,len?round(a.days.size/len*100,1)+'%':'',used[k]||0]})]
}
function setPeriods(date,n){
 const end=db.end;
 pre=group(shift(date,-n),date);recent=group([date,shift(end,-n)].sort()[1],end);week=group(shift(end,-7),end);
}
function initialDate(){
 const first=db.weights.filter(o=>o.k==='kg').reduce((v,o)=>o.s.d<v?o.s.d:v,db.end);
 return first<db.end&&valid(first)?first:null
}
const modes={brief:'Health-Brief-',history:'Health-Report-',detailed:'Health-Detailed-'},modeName=m=>({brief:tx('给 AI 的简报','AI brief'),history:tx('历史分析报告','Health history report'),detailed:tx('详细报告','Detailed report')})[m];
const reportName=mode=>modes[mode]+db.end;
function reportSections(mode){
 const tableSection=(name,rows)=>({head:'['+name+' · '+tx((rows.length-1)+' 行]',nEn(rows.length-1,'row]','rows]'))+'\r\n'+csvLine(rows[0]),lines:rows.slice(1).map(csvLine)});
 const eff=effective(),arch=archiveDays(),segs=db.sleep.filter(r=>r.d?r.d<db.end:local(r.lo,r.z).slice(0,10)<db.end).length,end=tx('【报告结束】','[END OF REPORT]');
 const omitted={brief:tx('简报包含最近 28 天的逐日数据，也保留历史月度汇总、阶段对比、近一年的待确认日期，以及有记录时的首次称重日期和数值。不含个人基准、步数来源概况、每年和每周汇总、更早的逐日明细、训练和称重明细以及逐段睡眠。','The AI brief has daily data for the last 28 days, plus monthly history, the period comparison, dates to check from the last year and, when recorded, the date and value of the first weigh-in. It does not include personal baselines, the step source overview, yearly and weekly summaries, earlier daily data, workout and weigh-in details or sleep segments.'),
 history:tx('省略的明细：逐段睡眠片段共 '+segs+' 段，只在详细报告中列出。逐条步数、心率和能量样本只做按天汇总，任何报告都不逐条列出。','Details left out: '+nEn(segs,'sleep segment is','sleep segments are')+' listed only in the detailed report. Individual step, heart rate and energy samples are summarised per day and are not listed in any report.'),
 detailed:tx('省略的明细：逐条步数、心率和能量样本只做按天汇总，不逐条列出。','Details left out: individual step, heart rate and energy samples are summarised per day and are not listed.')}[mode];
 const head=[tx('[Apple 健康历史 · '+modeName(mode)+' · 格式 4]','[Apple Health history · '+modeName(mode)+' · Format 4 · English]'),
 tx('档案导出日 '+db.end+'，导出日不计入日统计。档案中可识别的记录日期 '+arch[0]+' 至 '+arch.at(-1)+'，共 '+arch.length+' 天。按当前来源设置有数据的日期 '+eff[0].d+' 至 '+eff.at(-1).d+'，共 '+eff.length+' 天。','Export date '+db.end+'; the export day is not included in daily statistics. Recognised record dates in the export: '+arch[0]+' to '+arch.at(-1)+', '+nEn(arch.length,'day','days')+'. Dates with data under the current source settings: '+eff[0].d+' to '+eff.at(-1).d+', '+nEn(eff.length,'day','days')+'.'),
 tx('参考期 '+span(pre)+'（'+pre.len+' 天），近期 '+span(recent)+'（'+recent.len+' 天），最近七天 '+span(week)+'。比较起点 '+$('cut').value+'，窗口 '+$('window').value+' 天。比较起点默认是首次称重日期，没有称重时是导出日前 28 天；参考期是起点之前的一段时间，不一定代表计划开始前。','Reference period '+span(pre)+' ('+pre.len+' days), recent period '+span(recent)+' ('+recent.len+' days), last 7 days '+span(week)+'. Comparison start '+$('cut').value+', window '+$('window').value+' days. By default the comparison start is the first weigh-in date, or 28 days before the export date if there are no weigh-ins; the reference period is the stretch before the start and does not necessarily mean before a plan began. ')+firstWeightText(),
 tx('步数来源：'+srcLabel()+'。所选来源决定主步数，分来源明细仍可能包含其他设备的步数，分享前请检查。HRV、静息心率、心率日统计、睡眠期心率和清醒非训练期心率：'+hrScope()+'。步行平均心率、一分钟心率恢复、呼吸频率、血氧和 VO₂ Max 不受这个设置影响，取所有来源。训练表里的平均和最高心率来自该次训练自带的统计。来源编号只在本报告内有效，不含设备名称。','Step source: '+srcLabel()+'. It determines the main step count; breakdowns may still include steps from other devices, so check the file before sharing. HRV, resting heart rate, daily heart rate statistics, heart rate during sleep and awake non-workout heart rate: '+hrScope()+'. Walking heart rate average, heart rate recovery, respiratory rate, blood oxygen and VO₂ Max are not affected by this setting and use all sources. Average and highest heart rate in the workout table come from each workout\'s own statistics. Source numbers are only valid within this report and do not include device names.'),
 tx('只统计以下指标：','Only these metrics are included: ')+cols().map(k=>lab(k)).join(tx('、',', '))+tx('。部分可选指标在当前设置下没有可用值时不建列，其他指标可能保留空列。Apple 健康中的其他数据不在本报告内。','. Some optional metrics get no column when they have no values under the current settings; other metrics may keep an empty column. Other Apple Health data is not in this report.'),
 omitted,
 tx('缺失的日期不计入平均值，也不填为零。各表描述同一批记录，不能相加。本文件只包含数据和统计说明。','Missing dates are left out of averages and are not filled with zero. The tables describe the same records and must not be added together. This file contains only data and notes on the statistics.')];
 const onlyFull=t=>mode==='brief'?t.replace(/「(步数来源概况|无记录区间|个人基准|体成分明细)」/g,'历史分析报告中的「$1」').replace(/"(Step source overview|Gaps without records|Personal baselines|Body composition details)"/g,'"$1" in the health history report'):t;
 const s=[{head:head[0],lines:[...head.slice(1),tx('[统计方法]','[Methods]'),...methodNotes(),tx('[覆盖率与质量]','[Coverage and quality]'),...qualityNotes(mode)].map(onlyFull)}];
 if(mode==='brief'){
 const lo=shift(db.end,-28),alo=shift(db.end,-365);
 s.push(tableSection(tx('阶段对比','Period comparison'),compareRows()),tableSection(txLabels().month,periodRows('month')),tableSection(tx('最近 28 天每日 · ','Last 28 days, daily · ')+lo+tx(' 至 ',' to ')+shift(db.end,-1),dayRows(days.filter(r=>r.d>=lo))),tableSection(tx('需要确认的日期 · ','Dates to check · ')+alo+tx(' 至 ',' to ')+shift(db.end,-1),anomalyRows(alo)));
 }else{
 s.push(tableSection(tx('个人基准','Personal baselines'),baselineRows()),tableSection(tx('步数来源概况','Step source overview'),stepSourceRows()),tableSection(tx('阶段对比','Period comparison'),compareRows()),...['year','month','week'].map(p=>tableSection(txLabels()[p],periodRows(p))),tableSection(txLabels().day,dayRows()),tableSection(tx('全部训练','All workouts'),workRows()),tableSection(tx('体重明细','Weight details'),weightRows()));
 const body=bodyRows();if(body.length>1)s.push(tableSection(tx('体成分明细','Body composition details'),body));
 s.push(tableSection(tx('需要确认的日期 · 全部历史','Dates to check · all history'),anomalyRows(days[0].d)),tableSection(tx('无记录区间','Gaps without records'),gapRows()));
 if(mode==='detailed')s.push(tableSection(tx('睡眠片段','Sleep segments'),sleepRows()));
 }
 const tables=s.length-1,rowsTotal=s.slice(1).reduce((n,x)=>n+x.lines.length,0);
 s[0].lines.splice(1,0,tx('本文件共 '+tables+' 个表、'+rowsTotal+' 个数据行（不含表头），各表标题注明行数，文末有独立一行'+end+'。','This file has '+nEn(tables,'table','tables')+' and '+nEn(rowsTotal,'data row','data rows')+' (excluding headers). Each table title gives its row count, and the file ends with a separate line '+end+'.'));
 s.at(-1).lines.push(end);
 return s
}
// ==== Shared core end ====


async function convertFile(input, mode) {
  if (!(await stat(input)).isFile()) throw Error(tx('请选择 Apple 健康 ZIP 或 XML 文件。','Choose an Apple Health ZIP or XML file.'));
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
  if(options.source.value==='watch'&&!days.some(r=>r.v.steps!=null)&&db.stepSources.size)console.error(tx('提示：报告里没有步数。--watch-only 只取 Apple Watch 的步数，这份档案的步数来自其他来源。去掉 --watch-only 即可按每日单一来源统计。','Note: the report has no steps. --watch-only uses Apple Watch steps only, and the steps in this export come from other sources. Remove --watch-only to use one source per day.'));
  console.log(output);
}
const usage=()=>tx(`用法：bash HealthReport.command [--detailed | --brief] [--watch-only] [--lang en | --lang zh-CN] <健康档案.zip 或 export.xml>
不加参数：生成历史分析报告 Health-Report-日期.txt，含全部年份的每日记录、训练、称重和每晚睡眠统计。
--detailed：生成详细报告 Health-Detailed-日期.txt，另含逐段睡眠时间。旧版不加参数时附带的睡眠片段改由这个参数提供。
--brief：生成给 AI 的简报 Health-Brief-日期.txt：最近 28 天的逐日数据，另含历史月度汇总、阶段对比、近一年的待确认日期和首次称重。
--watch-only：主步数只用 Apple Watch，不影响心率等其他指标。分来源明细仍可能包含其他设备的步数，分享前请检查。默认每天只取一个来源，有手表记录用手表，没有时依次用 iPhone 和其他来源。
--lang zh-CN：生成简体中文报告。默认 --lang en，生成英文报告。只加 --lang、不给文件时会弹出文件选择窗口。
HRV 与心率默认取所有来源。需要只用 Apple Watch 的心率，或指定某一个步数设备时，请用网页。
网页：用 Safari 或 Chrome 打开 history/HealthHistory.html。`,`Usage: bash HealthReport.command [--detailed | --brief] [--watch-only] [--lang en | --lang zh-CN] <export.zip or export.xml>
No option: creates the health history report Health-Report-<date>.txt, with daily records, workouts, weigh-ins and nightly sleep statistics for all years.
--detailed: creates the detailed report Health-Detailed-<date>.txt, which also lists every sleep segment.
--brief: creates the AI brief Health-Brief-<date>.txt: daily data for the last 28 days, plus monthly history, the period comparison, dates to check from the last year and the first weigh-in.
--watch-only: uses Apple Watch steps only for the main step count; heart rate and other metrics are not affected. Breakdowns may still include steps from other devices, so check the file before sharing. By default each day uses one source: the watch if it has records, otherwise iPhone, then other sources.
--lang zh-CN: creates the report in Simplified Chinese. The default is --lang en (English). With only --lang and no file, a file picker opens.
HRV and heart rate use all sources by default. To use Apple Watch heart rate only, or one specific step device, use the web page.
Web page: open history/HealthHistory.html in Safari or Chrome.`);
const args=[],flags=[];let langArg=null;
for(let i=2;i<process.argv.length;i++){
  const a=process.argv[i];
  if(a==='--lang'){langArg=process.argv[++i]??'';continue}
  if(a.startsWith('--lang=')){langArg=a.slice(7);continue}
  (a.startsWith('-')?flags:args).push(a);
}
const files=args;
const badLang=langArg!=null&&!['en','zh-CN'].includes(langArg);
if(langArg==='zh-CN')lang='zh-CN';
const unknownFlags=flags.filter(a=>!['--brief','--detailed','--watch-only','--help','-h'].includes(a));
if(flags.includes('--watch-only'))options.source.value='watch';
if(badLang){
  console.error('Unsupported language: '+langArg+'. Use --lang en or --lang zh-CN.\n不支持的语言：'+langArg+'。请用 --lang en 或 --lang zh-CN。');
  process.exitCode=2;
}else if(flags.includes('--help')||flags.includes('-h')){
  console.error(usage());
}else if(unknownFlags.length||flags.includes('--brief')&&flags.includes('--detailed')||files.length!==1){
  console.error((unknownFlags.length?tx('不认识的参数：','Unknown option: ')+unknownFlags.join(' ')+'\n':flags.includes('--brief')&&flags.includes('--detailed')?tx('--brief 和 --detailed 只能选一个。\n','Use only one of --brief and --detailed.\n'):'')+usage());
  process.exitCode=2;
}else{
  try{await convertFile(path.resolve(files[0]),flags.includes('--detailed')?'detailed':flags.includes('--brief')?'brief':'history')}
  catch(e){console.error(tx('\n转换失败：','\nConversion failed: ')+(e.code==='EACCES'?tx('请确认输入文件可读且所在目录可写。','Check that the input file is readable and its folder is writable.'):e.code==='ENOENT'?tx('找不到这个文件，请检查路径。','File not found. Check the path.'):e.message));process.exitCode=1}
}

HEALTH_REPORT_JS
report=$(<"$result")
if [[ -n "$report" ]]; then
  echo "$report"
  if [[ $interactive == yes ]]; then open -R "$report"; fi
fi
