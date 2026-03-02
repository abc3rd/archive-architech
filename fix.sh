#!/bin/bash
echo "Enhancing file uploads..."
python3 << 'PY'
import sys
file = sys.argv[1] if len(sys.argv) > 1 else "index.html"
with open(file, 'r') as f: content = f.read()

# Apply fixes
content = content.replace('accept=".zip,.tar,.gz"', 'accept=".zip,.tar,.gz,.pdf,.js,.html,.css,.json,.py,.java,.cpp,.c,.h,.php,.rb,.go,.rs,.ts,.jsx,.tsx,.vue,.sql,.xml,.yaml,.yml,.md,.txt,.csv,.xlsx,.xls,.doc,.docx"')
content = content.replace("Supports: .zip, .tar, .gz (Max 500MB per file)", "Supports: ZIP, PDF, Code files, Spreadsheets, Documents (Max 500MB per file)")
content = content.replace('if (file.name.match(/\\.(zip|tar|gz)$/)) {', 'if (isValidFileType(file.name)) {')
content = content.replace("showToast('Only .zip, .tar, .gz files allowed', 'error');", "showToast('File type not supported: ' + file.name, 'error');")

# Add functions
funcs = '''
const SUPPORTED_EXTENSIONS = ['zip','tar','gz','pdf','js','html','css','json','py','java','cpp','c','h','php','rb','go','rs','ts','jsx','tsx','vue','sql','xml','yaml','yml','md','txt','csv','xlsx','xls','doc','docx'];
function getFileIcon(fn){const e=fn.split('.').pop().toLowerCase();const i={pdf:{icon:'fa-file-pdf',color:'text-rose-400'},js:{icon:'fa-file-code',color:'text-yellow-400'},html:{icon:'fa-file-code',color:'text-orange-400'},py:{icon:'fa-file-code',color:'text-green-400'},java:{icon:'fa-file-code',color:'text-red-400'},cpp:{icon:'fa-file-code',color:'text-purple-400'},csv:{icon:'fa-file-csv',color:'text-green-500'},xlsx:{icon:'fa-file-excel',color:'text-green-600'},zip:{icon:'fa-file-archive',color:'text-emerald-400'}};return i[e]||{icon:'fa-file',color:'text-slate-400'};}
function isValidFileType(fn){return SUPPORTED_EXTENSIONS.includes(fn.split('.').pop().toLowerCase());}
'''
content = content.replace('function handleFileSelect(event)', funcs + 'function handleFileSelect(event)')

# Update handlers
content = content.replace('for (let file of files) {\n        uploadFile(file);\n    }', 'for (let file of files) { if(isValidFileType(file.name)){uploadFile(file);}else{showToast("File type not supported: "+file.name,"error");} }')
content = content.replace('function addArchiveToGrid(filename) {', 'function addArchiveToGrid(filename, url=null, meta=null) {')
content = content.replace('const div = document.createElement(\'div\');\n    div.className = \'zip-item processed\';\n    div.innerHTML = `\n        <i class=\"fas fa-file-archive text-3xl text-emerald-400 mb-2\"></i>\n        <span class=\"text-xs text-slate-300 text-center truncate w-full\">${filename}</span>\n        <i class=\"fas fa-check-circle text-emerald-400 text-xs mt-2\"></i>\n    `;', 'const icon=getFileIcon(filename); const val=meta?"$"+meta.value:""; const div=document.createElement("div"); div.className="zip-item processed"; div.innerHTML=`<i class="fas ${icon.icon} text-3xl ${icon.color} mb-2"></i><span class="text-xs text-slate-300 text-center truncate w-full px-2">${filename}</span>${val?`<span class="text-xs text-emerald-400 font-bold mt-1">${val}</span>`:""}${url?`<a href="${url}" target="_blank" class="text-xs text-indigo-400 mt-1">View →</a>`:"<i class=\\"fas fa-check-circle text-emerald-400 text-xs mt-2\\"></i>"}`;')

with open(file, 'w') as f: f.write(content)
print("✅ Done!")
PY
echo "Deploy with: firebase deploy --only hosting"
