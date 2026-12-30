/// 电脑端网页（单页 HTML+JS）。
/// 由 FileServer 在 GET / 时返回。
String webTransferPage() {
  return '''
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>文件传输助手</title>
<style>
  :root { --accent:#ff6a3d; --bg:#f6f7fb; --card:#fff; --text:#1f1a15; --hint:#8a8f98; --border:#ececf2; }
  * { box-sizing:border-box; }
  body { margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,"PingFang SC","Microsoft YaHei",sans-serif; background:var(--bg); color:var(--text); }
  .wrap { max-width:960px; margin:0 auto; padding:24px 20px 60px; }
  header h1 { font-size:22px; margin:0 0 4px; }
  header p { margin:0 0 20px; color:var(--hint); font-size:13px; }
  .card { background:var(--card); border:1px solid var(--border); border-radius:16px; padding:18px; margin-bottom:18px; box-shadow:0 1px 3px rgba(0,0,0,.04); }
  .drop { border:2px dashed #d7d9e2; border-radius:14px; padding:34px 20px; text-align:center; color:var(--hint); transition:.15s; cursor:pointer; }
  .drop.drag { border-color:var(--accent); background:#fff5f1; color:var(--accent); }
  .drop b { color:var(--text); font-size:15px; }
  .drop .sub { font-size:12px; margin-top:6px; }
  .row { display:flex; gap:12px; align-items:center; flex-wrap:wrap; }
  button { cursor:pointer; border:none; border-radius:10px; font-size:14px; padding:9px 16px; transition:.15s; }
  .btn-primary { background:var(--accent); color:#fff; }
  .btn-primary:disabled { opacity:.45; cursor:not-allowed; }
  .btn-ghost { background:#eef0f5; color:#3a3f4b; }
  table { width:100%; border-collapse:collapse; }
  th,td { text-align:left; padding:10px 8px; border-bottom:1px solid var(--border); font-size:14px; }
  th { color:var(--hint); font-weight:600; font-size:12px; }
  td .name { font-weight:500; }
  td .meta { color:var(--hint); font-size:12px; }
  .icon { width:28px; height:28px; border-radius:8px; display:inline-flex; align-items:center; justify-content:center; background:#f0f1f5; margin-right:10px; font-size:14px; vertical-align:middle; }
  .dl { color:var(--accent); background:transparent; padding:6px 12px; font-size:13px; text-decoration:none; }
  .dl:disabled { color:#bbb; }
  .spacer { flex:1; }
  .progress { height:6px; background:#eee; border-radius:6px; overflow:hidden; width:120px; display:inline-block; vertical-align:middle; }
  .progress > i { display:block; height:100%; width:0; background:var(--accent); transition:.2s; }
  .status { font-size:12px; color:var(--hint); }
  .empty { text-align:center; color:var(--hint); padding:30px 0; font-size:14px; }
  .chk { width:16px; height:16px; accent-color:var(--accent); }
  .bar { position:sticky; bottom:0; background:var(--card); border-top:1px solid var(--border); padding:12px 20px; display:flex; gap:12px; align-items:center; }
  .bar .sel { color:var(--hint); font-size:13px; }
</style>
</head>
<body>
<div class="wrap">
  <header>
    <h1>文件传输助手</h1>
    <p>从电脑向手机上传文件，或从手机下载文件到电脑。支持批量与大文件续传。</p>
  </header>

  <div class="card">
    <div class="drop" id="drop">
      <b>把文件拖到这里，或点击选择文件</b>
      <div class="sub">电脑 → 手机 · 支持多选 · 大文件自动续传</div>
      <input type="file" id="fileInput" multiple style="display:none">
    </div>
    <div class="row" style="margin-top:14px;">
      <div class="progress"><i id="upBar"></i></div>
      <span class="status" id="upStatus">就绪</span>
      <div class="spacer"></div>
      <button class="btn-ghost" id="clearDone">清除已完成</button>
    </div>
  </div>

  <div class="card">
    <div class="row" style="margin-bottom:10px;">
      <b style="font-size:15px;">手机发送区（电脑 → 下载到电脑）</b>
      <div class="spacer"></div>
      <button class="btn-primary" id="dlAll">下载全部</button>
    </div>
    <table>
      <thead><tr><th style="width:36px;"><input type="checkbox" class="chk" id="chkAll"></th><th>文件名</th><th>大小</th><th>时间</th><th>操作</th></tr></thead>
      <tbody id="fileBody"><tr><td colspan="5" class="empty">手机还没有放入文件</td></tr></tbody>
    </table>
    <div class="bar">
      <span class="sel" id="selInfo">已选 0 项</span>
      <div class="spacer"></div>
      <button class="btn-primary" id="dlSel">下载所选</button>
      <button class="btn-ghost" id="refreshBtn">刷新</button>
    </div>
  </div>
</div>

<script>
const CHUNK = 4 * 1024 * 1024;
const drop = document.getElementById('drop');
const fileInput = document.getElementById('fileInput');
const fileBody = document.getElementById('fileBody');
const upBar = document.getElementById('upBar');
const upStatus = document.getElementById('upStatus');
const chkAll = document.getElementById('chkAll');
const selInfo = document.getElementById('selInfo');
const dlAllBtn = document.getElementById('dlAll');
const dlSelBtn = document.getElementById('dlSel');
const refreshBtn = document.getElementById('refreshBtn');
const clearDoneBtn = document.getElementById('clearDone');

drop.addEventListener('click', () => fileInput.click());
fileInput.addEventListener('change', () => { uploadFiles(fileInput.files); fileInput.value=''; });
['dragenter','dragover'].forEach(ev => drop.addEventListener(ev, e => { e.preventDefault(); drop.classList.add('drag'); }));
['dragleave','drop'].forEach(ev => drop.addEventListener(ev, e => { e.preventDefault(); drop.classList.remove('drag'); }));
drop.addEventListener('drop', e => { if (e.dataTransfer.files.length) uploadFiles(e.dataTransfer.files); });
chkAll.addEventListener('change', () => { document.querySelectorAll('.row-chk').forEach(c => c.checked = chkAll.checked); updateSel(); });
refreshBtn.addEventListener('click', loadFiles);
clearDoneBtn.addEventListener('click', () => { document.querySelectorAll('.tr-done').forEach(r => r.remove()); });
dlAllBtn.addEventListener('click', () => downloadAll());
dlSelBtn.addEventListener('click', () => downloadSelected());

function fmtSize(b){ if(b<1024)return b+' B'; if(b<1048576)return (b/1024).toFixed(1)+' KB'; if(b<1073741824)return (b/1048576).toFixed(1)+' MB'; return (b/1073741824).toFixed(2)+' GB'; }
function fmtTime(ms){ const d=new Date(ms); return d.toLocaleString(); }
function iconFor(name){
  const ext=(name.split('.').pop()||'').toLowerCase();
  if(['jpg','jpeg','png','gif','webp','bmp','svg'].includes(ext))return '🖼';
  if(['mp4','mov','avi','mkv','wmv'].includes(ext))return '🎬';
  if(['mp3','wav','flac','aac','ogg'].includes(ext))return '🎵';
  if(['pdf'].includes(ext))return '📕';
  if(['doc','docx','txt','md','xls','xlsx','ppt','pptx'].includes(ext))return '📄';
  if(['zip','rar','7z','tar','gz'].includes(ext))return '🗜';
  return '📁';
}

async function uploadFiles(files){
  const list=[...files];
  if(!list.length) return;
  upStatus.textContent='上传中 0/'+list.length;
  upBar.style.width='0%';
  let done=0;
  await Promise.all(list.map(f=>uploadOne(f, ()=>{
    done++;
    upStatus.textContent='上传中 '+done+'/'+list.length;
    upBar.style.width=(done/list.length*100)+'%';
  })));
  upStatus.textContent='上传完成';
  upBar.style.width='0%';
  loadFiles();
}

async function uploadOne(file, onProgress){
  if(onProgress) onProgress();
  const start = await fetch('/api/upload/start',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({name:file.name,size:file.size})}).then(r=>r.json());
  let offset = start.received || 0;
  if (start.error){ if(onProgress) onProgress(); return; }
  while (offset < file.size){
    const end = Math.min(offset+CHUNK, file.size);
    const blob = file.slice(offset, end);
    let ok=false, tries=0;
    while(!ok && tries<5){
      try{
        const res = await fetch('/api/upload/chunk?uploadId='+start.uploadId+'&start='+offset,{method:'POST',body:blob});
        if(res.ok){ ok=true; }
        else { tries++; await new Promise(r=>setTimeout(r,500)); }
      }catch(e){ tries++; await new Promise(r=>setTimeout(r,500)); }
    }
    if(!ok){ if(onProgress) onProgress(); return; }
    offset = end;
    if(onProgress && offset%CHUNK===0) onProgress();
  }
  await fetch('/api/upload/complete?uploadId='+start.uploadId,{method:'POST'});
  if(onProgress) onProgress();
}

async function loadFiles(){
  const data = await fetch('/api/files').then(r=>r.json());
  const files = data.files||[];
  fileBody.innerHTML='';
  if(files.length===0){ fileBody.innerHTML='<tr><td colspan="5" class="empty">手机还没有放入文件</td></tr>'; chkAll.checked=false; updateSel(); return; }
  files.forEach(f=>{
    const tr=document.createElement('tr');
    tr.className='tr-done';
    tr.innerHTML='<td style="text-align:center;"><input type="checkbox" class="chk row-chk"></td>'
      +'<td><span class="icon">'+iconFor(f.name)+'</span><span class="name">'+f.name+'</span></td>'
      +'<td class="meta">'+fmtSize(f.size)+'</td>'
      +'<td class="meta">'+fmtTime(f.mtime)+'</td>'
      +'<td><a class="dl" href="/download/'+encodeURIComponent(f.name)+'" download>下载</a></td>';
    tr.querySelector('.row-chk').addEventListener('change', updateSel);
    fileBody.appendChild(tr);
  });
  chkAll.checked = Array.from(fileBody.querySelectorAll('.row-chk')).every(c=>c.checked) && files.length>0;
  updateSel();
}

function selectedRows(){ return Array.from(fileBody.querySelectorAll('.row-chk:checked')).map(c=>c.closest('tr')); }
function updateSel(){ const n=selectedRows().length; selInfo.textContent='已选 '+n+' 项'; }

function downloadRow(tr){
  const a = tr.querySelector('.dl'); if(a) a.click();
}
function downloadSelected(){ selectedRows().forEach(downloadRow); }
function downloadAll(){ fileBody.querySelectorAll('.tr-done').forEach(downloadRow); }

loadFiles();
</script>
</body>
</html>
''';
}
