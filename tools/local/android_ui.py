"""Run the actual demo APK via Android accessibility, without screenshots of credentials."""
from pathlib import Path
import os,subprocess,shutil,time,json,re,sys,xml.etree.ElementTree as ET,urllib.request,signal
root=Path(__file__).resolve().parents[2]
values=dict(line.split('=',1) for line in (root/'.env').read_text().splitlines() if '=' in line)
assert values['DEMO_PROJECT_ID']=='demo-registro-portfolio'
adb=shutil.which('adb') or str(Path(os.environ['ANDROID_HOME'])/'platform-tools/adb')
serial=os.environ.get('ANDROID_SERIAL','emulator-5554')
package='cl.portfolio.registrocapacitaciones'
out=root/'.local/android-ui';out.mkdir(parents=True,exist_ok=True)
steps=[]
def run(*args,timeout=40):
    p=subprocess.run([adb,'-s',serial,*map(str,args)],capture_output=True,timeout=timeout)
    if p.returncode:raise RuntimeError('ADB operation failed: '+str(args[0]))
    return p.stdout
def screen(name):
    (out/(name+'.png')).write_bytes(run('exec-out','screencap','-p'))
def tree():
    for _ in range(5):
        try:
            run('shell','uiautomator','dump','--compressed','/sdcard/registro-ui.xml',timeout=20)
            raw=run('exec-out','cat','/sdcard/registro-ui.xml').decode('utf-8','replace')
            return list(ET.fromstring(raw).iter('node'))
        except (ET.ParseError,RuntimeError,subprocess.TimeoutExpired):time.sleep(1)
    raise RuntimeError('Android accessibility tree unavailable')
def labels(nodes):return [(n.get('text','')+' '+n.get('content-desc','')).strip() for n in nodes if n.get('password')!='true' and 'EditText' not in n.get('class','')]
def bounds(n):
    p=list(map(int,re.findall(r'\d+',n.get('bounds',''))))
    if len(p)!=4 or p[2]<=p[0] or p[3]<=p[1]:return None
    return ((p[0]+p[2])//2,(p[1]+p[3])//2)
def swipe():
    raw=run('shell','wm','size').decode();w,h=map(int,re.findall(r'(\d+)x(\d+)',raw)[-1]);run('shell','input','swipe',w//2,int(h*.78),w//2,int(h*.35),350)
def find_text(text,scroll=False,timeout=35):
    until=time.time()+timeout
    while time.time()<until:
        nodes=tree();matches=[n for n in nodes if text.casefold() in (n.get('text','')+' '+n.get('content-desc','')).casefold() and bounds(n)]
        if matches:return sorted(matches,key=lambda n:len(n.get('text','')+' '+n.get('content-desc','')))[0]
        if scroll:swipe()
        time.sleep(.7)
    safe=labels(nodes)
    (out/'last-visible-labels.json').write_text(json.dumps(safe,ensure_ascii=False,indent=2))
    raise AssertionError('Expected visible Android control: '+text)
def tap(text,scroll=False):
    n=find_text(text,scroll=scroll);run('shell','input','tap',*bounds(n));time.sleep(.6)
def input_field(password,value):
    raw=run('shell','wm','size').decode();width,height=map(int,re.findall(r'(\d+)x(\d+)',raw)[-1])
    for _ in range(9):
        nodes=tree();matches=[n for n in nodes if 'EditText' in n.get('class','') and (n.get('password')=='true')==password and bounds(n) and 100<bounds(n)[1]<height-200]
        if not matches:swipe();continue
        run('shell','input','tap',*bounds(matches[0]));time.sleep(1)
        focused=[n for n in tree() if 'EditText' in n.get('class','') and (n.get('password')=='true')==password and n.get('focused')=='true']
        if not focused:swipe();continue
        # Wait for Flutter's editing connection; never type into an off-screen/unfocused node.
        time.sleep(.6)
        for character in value:
            run('shell','input','text',character);time.sleep(.04)
        time.sleep(.6)
        if not password:
            entered=[n.get('text','') for n in tree() if 'EditText' in n.get('class','') and n.get('password')!='true']
            assert value in entered,'Android email entry did not match the fixture (value not logged)'
        keyboard=run('shell','dumpsys','input_method').decode('utf-8','replace')
        if re.search(r'(?:mInputShown|mIsInputViewShown|isInputViewShown)=true',keyboard):run('shell','input','keyevent','4')
        time.sleep(.4);return
    raise AssertionError('Expected focused original password field' if password else 'Expected focused original email field')

def fresh():
    run('shell','am','force-stop',package);run('shell','pm','clear',package)
    run('shell','monkey','-p',package,'-c','android.intent.category.LAUNCHER','1');time.sleep(4)
def credentials(role):
    data=json.dumps({'email':role+'@empresa.example.test','password':values['DEMO_'+role.upper()+'_PASSWORD']}).encode()
    request=urllib.request.Request('http://127.0.0.1:'+values['GATEWAY_PORT']+'/session/login',data=data,headers={'Content-Type':'application/json'})
    with urllib.request.urlopen(request,timeout=15) as response:assert response.status==200
    check('Local fixture credentials verified for '+role)
    input_field(False,role+'@empresa.example.test');input_field(True,values['DEMO_'+role.upper()+'_PASSWORD'])
def check(name):steps.append({'step':name,'passed':True});print('PASS:',name,flush=True)
def start_adapter():
    log=(root/'.local/adapter-restarted.log').open('ab')
    p=subprocess.Popen(['node',str(root/'tools/local/server.mjs')],cwd=root,stdout=log,stderr=subprocess.STDOUT)
    path=root/'.local/processes.json';pids=json.loads(path.read_text());pids['adapter']=p.pid;path.write_text(json.dumps(pids))
    for _ in range(40):
        try:
            with urllib.request.urlopen('http://127.0.0.1:'+values['GATEWAY_PORT']+'/health',timeout=3) as res:
                if json.load(res).get('status')=='ok':return
        except Exception:pass
        time.sleep(.5)
    raise AssertionError('Local adapter did not recover')
try:
    apk=Path(sys.argv[1] if len(sys.argv)>1 else '.local/artifacts/registro-capacitaciones-apk/app-debug.apk')
    assert apk.is_file(),'Reviewed APK missing'
    run('install','-r',str(apk.resolve()),timeout=180)
    fresh();find_text('Bienvenido');screen('android-acceso')
    tap('Iniciar Sesión',scroll=True);find_text('El correo es obligatorio',scroll=True);check('Android form rejects empty email')
    for role,nav in [('rrhh',['Empleados','Capacitaciones','Perfil']),('psicologo',['Derivaciones','Historial','Perfil']),('admin',['Trabajadores','Auditoría'])]:
        fresh();find_text('Bienvenido');credentials(role);tap('Iniciar Sesión',scroll=True)
        find_text('Inicio',timeout=50);screen('android-'+role+'-inicio');check('Actual Firebase login and original '+role+' dashboard')
        for label in nav:
            tap(label);time.sleep(2);screen('android-'+role+'-'+label.lower().replace('í','i'))
            current=' '.join(labels(tree()))
            assert 'No tienes permisos' not in current and 'Error al cargar' not in current,'Original role screen failed: '+label
            check('Original '+role+' screen: '+label)
    # Prove the original login shows a network error and recovers after the local adapter returns.
    fresh();find_text('Bienvenido');credentials('rrhh')
    pid=json.loads((root/'.local/processes.json').read_text())['adapter']
    if os.name!='nt':
        command=Path('/proc/'+str(pid)+'/cmdline').read_bytes().decode(errors='replace')
        assert str(root/'tools/local/server.mjs') in command,'Refusing to stop another process'
        os.kill(pid,signal.SIGTERM);time.sleep(1)
        try:
            tap('Iniciar Sesión',scroll=True);find_text('Se perdió la conexión',scroll=True,timeout=40);screen('android-desconexion');check('Actual Android login handles local service outage')
        finally:start_adapter()
        tap('Iniciar Sesión',scroll=True);find_text('Inicio',timeout=50);screen('android-recuperacion');check('Actual Android login recovers after service restart')
    (out/'resultados.json').write_text(json.dumps({'platform':'Android emulator, actual APK','mocked_backend':False,'steps':steps,'all_passed':True},ensure_ascii=False,indent=2))
except Exception as e:
    try:
        raw=run('logcat','-d','-v','brief').decode('utf-8','replace')
        diagnostics=re.findall(r'DEMO_AUTH_STAGE [A-Za-z_0-9 /-]+',raw)
        (out/'diagnostico-codigos.json').write_text(json.dumps(diagnostics,indent=2))
        for code in diagnostics:print(code,flush=True)
    except Exception:pass
    try:screen('android-fallo')
    except Exception:pass
    (out/'resultados.json').write_text(json.dumps({'platform':'Android emulator, actual APK','steps':steps,'all_passed':False,'failure':str(e)},ensure_ascii=False,indent=2))
    print('FAILED:',str(e),flush=True);raise SystemExit(1)
