"""Start only the independent local demo and save logs/PIDs in ignored .local."""
from pathlib import Path
import os,subprocess,sys,shutil,json,time,urllib.request,socket
root=Path(__file__).resolve().parents[1]
subprocess.run([sys.executable,str(root/'scripts/init_env.py')],check=True,cwd=root)
local=root/'.local';local.mkdir(exist_ok=True)
values=dict(line.split('=',1) for line in (root/'.env').read_text().splitlines() if '=' in line)
if values['DEMO_PROJECT_ID']!='demo-registro-portfolio' or values['COMPOSE_PROJECT_NAME']!='registro-portfolio':raise SystemExit('Refusing a different project.')
environ=os.environ.copy()
for key in ['FIREBASE_TOKEN','GOOGLE_APPLICATION_CREDENTIALS','GCLOUD_PROJECT','GOOGLE_CLOUD_PROJECT']:environ.pop(key,None)
jbr=Path(r'C:\Program Files\Android\Android Studio\jbr')
if os.name=='nt' and (jbr/'bin/java.exe').is_file():
    environ['JAVA_HOME']=str(jbr);environ['PATH']=str(jbr/'bin')+os.pathsep+environ['PATH']
environ.update(CI='true',FIREBASE_CLI_DISABLE_UPDATE_CHECK='1',NO_UPDATE_NOTIFIER='1',FLUTTER_SUPPRESS_ANALYTICS='true')
subprocess.run(['docker','compose','up','-d'],cwd=root,check=True,env=environ)
pids={}
def openport(port):
    with socket.socket() as s:return s.connect_ex(('127.0.0.1',int(port)))==0
def launch(label,cmd):
    log=(local/(label+'.log')).open('ab');p=subprocess.Popen(cmd,cwd=root,env=environ,stdout=log,stderr=subprocess.STDOUT,creationflags=subprocess.CREATE_NO_WINDOW if os.name=='nt' else 0);pids[label]=p.pid;return p
if not openport(values['AUTH_PORT']):
    firebase=shutil.which('firebase.cmd') or shutil.which('firebase')
    if not firebase:raise SystemExit('Firebase CLI is required; npm install -g firebase-tools@15.18.0')
    args=[firebase,'emulators:start','--only','auth,firestore','--project','demo-registro-portfolio','--config',str(root/'firebase.json')]
    if os.name=='nt':args=['cmd.exe','/d','/s','/c',subprocess.list2cmdline(args)]
    launch('emulators',args)
if not openport(values['GATEWAY_PORT']):launch('adapter',[shutil.which('node'),str(root/'tools/local/server.mjs')])
(local/'processes.json').write_text(json.dumps(pids,indent=2))
for _ in range(120):
    try:
        with urllib.request.urlopen('http://127.0.0.1:'+values['GATEWAY_PORT']+'/health',timeout=3) as res:
            data=json.load(res)
            if data.get('status')=='ok' and data.get('project')==values['DEMO_PROJECT_ID'] and data.get('auth'):break
    except Exception:pass
    time.sleep(1)
else:raise SystemExit('Local services not ready; inspect ignored .local logs. No cloud fallback was attempted.')
print('Independent local emulators and adapter ready. Credentials remain in ignored .env.')
