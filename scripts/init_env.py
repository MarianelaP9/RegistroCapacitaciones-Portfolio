"""Generate local demo secrets; preserve an existing environment."""
from pathlib import Path
import secrets,json,base64,hmac,hashlib,sys
root=Path(__file__).resolve().parents[1]
path=root/'.env'
if path.exists():print('Existing .env preserved.');raise SystemExit(0)
values=dict(line.split('=',1) for line in (root/'.env.example').read_text().splitlines() if '=' in line and not line.startswith('#'))
# Automation-only hex encoding avoids keyboard-layout variation; entropy remains 192 bits.
adb_safe='--adb-safe-passwords' in sys.argv
for key in ('POSTGRES_PASSWORD','JWT_SECRET','DEMO_ADMIN_PASSWORD','DEMO_RRHH_PASSWORD','DEMO_PSICOLOGO_PASSWORD'):
    values[key]=secrets.token_hex(24) if adb_safe and key.startswith('DEMO_') else secrets.token_urlsafe(36)
def b64(data):return base64.urlsafe_b64encode(data).decode().rstrip('=')
def token(role):
    head=b64(json.dumps({'alg':'HS256','typ':'JWT'},separators=(',',':')).encode());body=b64(json.dumps({'role':role,'iss':'local-demo','exp':4102444800},separators=(',',':')).encode());data=head+'.'+body
    return data+'.'+b64(hmac.new(values['JWT_SECRET'].encode(),data.encode(),hashlib.sha256).digest())
values['ANON_KEY']=token('anon');values['SERVICE_KEY']=token('service_role')
with path.open('x',encoding='utf-8',newline='\n') as f:f.write('\n'.join(k+'='+v for k,v in values.items())+'\n')
try:path.chmod(0o600)
except OSError:pass
print('Generated ignored .env; no credentials printed.')
