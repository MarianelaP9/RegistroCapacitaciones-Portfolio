import {env} from './env.mjs';
import http from 'node:http';
import crypto from 'node:crypto';
import {initializeApp} from 'firebase-admin/app';
import {getAuth} from 'firebase-admin/auth';
import {getFirestore,Timestamp,FieldValue} from 'firebase-admin/firestore';
import nodemailer from 'nodemailer';
initializeApp({projectId:env.DEMO_PROJECT_ID});
const auth=getAuth(),db=getFirestore();
const smtp=nodemailer.createTransport({host:'127.0.0.1',port:Number(env.MAIL_SMTP_PORT),secure:false,ignoreTLS:true});
const b64=x=>Buffer.from(typeof x==='string'?x:JSON.stringify(x)).toString('base64url');
const jwt=(data)=>{const base=b64({alg:'HS256',typ:'JWT'})+'.'+b64(data);return base+'.'+crypto.createHmac('sha256',env.JWT_SECRET).update(base).digest('base64url')};
const error=(status,code)=>Object.assign(Error(code),{status,code});
const attempts=new Map();
function limit(key,max=30){const now=Date.now(),a=(attempts.get(key)||[]).filter(t=>now-t<60000);a.push(now);attempts.set(key,a);if(a.length>max)throw error(429,'TOO_MANY_REQUESTS')}
async function profile(uid){let doc=await db.collection('usuarios').doc(uid).get();if(!doc.exists)doc=await db.collection('trabajadores').doc(uid).get();if(!doc.exists)throw error(403,'PROFILE_NOT_FOUND');const p=doc.data();if(p.activo===false||p.estado==='Inactivo')throw error(403,'ACCOUNT_DISABLED');const role=String(p.rol||p.role||'').toLowerCase();if(!['admin','rrhh','psicologo'].includes(role))throw error(403,'ROLE_REQUIRED');return {uid,role,doc,data:p}}
async function session(req){const token=(req.headers.authorization||'').replace(/^Bearer /,'');if(!token)throw error(401,'AUTH_REQUIRED');let decoded;try{decoded=await auth.verifyIdToken(token)}catch{throw error(401,'INVALID_SESSION')}const p=await profile(decoded.uid);return{...p,email:decoded.email}}
async function body(req,max=6*1024*1024){const chunks=[];let total=0;for await(const c of req){total+=c.length;if(total>max)throw error(413,'BODY_TOO_LARGE');chunks.push(c)}return Buffer.concat(chunks)}
function json(res,status,data){res.writeHead(status,{'Content-Type':'application/json','Cache-Control':'no-store'});res.end(JSON.stringify(data))}
async function login(req,res){limit(req.socket.remoteAddress+':login',30);const input=JSON.parse((await body(req,8192)).toString());const email=String(input.email||'').trim().toLowerCase(),password=String(input.password||'');if(!email.endsWith('.test')||!password)throw error(401,'INVALID_LOGIN_CREDENTIALS');let user;try{user=await auth.getUserByEmail(email)}catch{throw error(401,'INVALID_LOGIN_CREDENTIALS')};const p=await profile(user.uid);let blocked=p.data.bloqueadoHasta?.toMillis?.()||0;if(p.role==='admin'&&blocked>Date.now())throw error(423,'ACCOUNT_LOCKED');const response=await fetch('http://127.0.0.1:'+env.AUTH_PORT+'/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo-emulator-key',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email,password,returnSecureToken:true})});if(!response.ok){if(p.role==='admin'){await db.runTransaction(async tx=>{const snap=await tx.get(p.doc.ref);const a=snap.data();const expired=(a.bloqueadoHasta?.toMillis?.()||0)<=Date.now()&&a.bloqueadoHasta;const count=(expired?0:Number(a.intentosFallidos||0))+1;tx.update(p.doc.ref,{intentosFallidos:count,bloqueadoHasta:count>=5?Timestamp.fromMillis(Date.now()+600000):null})});const updated=(await p.doc.ref.get()).data();if(updated.intentosFallidos>=5){await fetch('http://127.0.0.1:'+env.REST_PORT+'/alertas_seguridad',{method:'POST',headers:{Authorization:'Bearer '+env.SERVICE_KEY,'Content-Type':'application/json'},body:JSON.stringify({correo_afectado:email,tipo_evento:'bloqueo_admin_5_intentos',detalles:'Bloqueo local DEMO por cinco intentos fallidos durante diez minutos.'})});throw error(423,'ACCOUNT_LOCKED')}}throw error(401,'INVALID_LOGIN_CREDENTIALS')};if(p.role==='admin')await p.doc.ref.update({intentosFallidos:0,bloqueadoHasta:null});const now=Math.floor(Date.now()/1000);const customToken=b64({alg:'none',typ:'JWT'})+'.'+b64({iss:'local-demo',sub:'local-demo',aud:'https://identitytoolkit.googleapis.com/google.identity.identitytoolkit.v1.IdentityToolkit',iat:now,exp:now+3600,uid:user.uid})+'.';json(res,200,{customToken,role:p.role})}
const server=http.createServer(async(req,res)=>{
 res.setHeader('Access-Control-Allow-Origin','*');res.setHeader('Access-Control-Allow-Headers','authorization,apikey,content-type,x-client-info,x-upsert,cache-control,prefer,range,x-supabase-api-version');res.setHeader('Access-Control-Allow-Methods','GET,POST,PUT,PATCH,DELETE,OPTIONS');res.setHeader('Access-Control-Expose-Headers','content-range,x-total-count');
 if(req.method==='OPTIONS'){res.writeHead(204);res.end();return}
 try{
  const url=new URL(req.url,'http://127.0.0.1');
  if(url.pathname==='/health'){const [a,f]=await Promise.all([fetch('http://127.0.0.1:'+env.AUTH_PORT+'/',{signal:AbortSignal.timeout(5000)}),db.collection('salud').limit(1).get()]);json(res,200,{status:'ok',project:env.DEMO_PROJECT_ID,auth:a.status<500,firestore:f.size>=0});return}
  if(url.pathname==='/session/login'&&req.method==='POST'){await login(req,res);return}
  const signed=req.method==='GET'&&url.pathname.startsWith('/storage/v1/object/sign/')&&url.searchParams.has('token');
  const current=signed?null:await session(req);
  if(url.pathname==='/admin/accounts'&&req.method==='POST'){
   if(current.role!=='admin')throw error(403,'ADMIN_REQUIRED');const data=JSON.parse((await body(req,16384)).toString());if(!String(data.email||'').endsWith('@empresa.example.test')||!['rrhh','psicologo'].includes(data.role)||String(data.password||'').length<6)throw error(400,'INVALID_ACCOUNT');let user;try{user=await auth.createUser({email:data.email,password:data.password,displayName:data.name||'Cuenta DEMO'})}catch(e){throw error(e.code==='auth/email-already-exists'?409:400,e.code==='auth/email-already-exists'?'EMAIL_EXISTS':'INVALID_ACCOUNT')};await db.collection('usuarios').doc(user.uid).set({uid:user.uid,correo:data.email,email:data.email,nombre:data.name||'Cuenta DEMO',rol:data.role,activo:true,intentosFallidos:0,bloqueadoHasta:null});json(res,200,{localId:user.uid});return
  }
  if(url.pathname==='/mail/send'&&req.method==='POST'){
   limit(current.uid+':mail',20);const data=JSON.parse((await body(req,32768)).toString());const params=data.template_params||{};const recipient=params.to_email||params.correo_personal||params.email||params.user_email||params.correoPersonal||params.correo_destino; if(!recipient||!String(recipient).endsWith('.test'))throw error(400,'LOCAL_TEST_RECIPIENT_REQUIRED');await smtp.sendMail({from:'Registro DEMO <no-reply@portfolio.example.test>',to:recipient,subject:'Notificación de demostración local',text:'Correo de demostración, sin envío externo.\n'+Object.entries(params).map(([k,v])=>k+': '+String(v)).join('\n')});res.writeHead(200,{'Content-Type':'text/plain'});res.end('OK');return
  }
  let upstream;
  if(url.pathname.startsWith('/storage/v1/'))upstream='http://127.0.0.1:'+env.STORAGE_PORT+url.pathname.slice('/storage/v1'.length)+url.search;
  else if(url.pathname==='/rest/v1/alertas_seguridad'){
   if(current.role!=='admin')throw error(403,'ADMIN_REQUIRED');upstream='http://127.0.0.1:'+env.REST_PORT+'/alertas_seguridad'+url.search;
  }else throw error(404,'NOT_FOUND');
  const headers={...req.headers};delete headers.host;delete headers['content-length'];delete headers.connection;delete headers.apikey;
  if(current)headers.authorization='Bearer '+jwt({role:'authenticated',sub:current.uid,email:current.email,app_role:current.role,iss:'local-adapter',exp:Math.floor(Date.now()/1000)+300});
  const payload=['GET','HEAD'].includes(req.method)?undefined:await body(req);
  const upstreamRes=await fetch(upstream,{method:req.method,headers,body:payload});
  res.statusCode=upstreamRes.status;for(const key of ['content-type','content-range','cache-control','etag']){const value=upstreamRes.headers.get(key);if(value)res.setHeader(key,value)}res.end(Buffer.from(await upstreamRes.arrayBuffer()));
 }catch(e){json(res,e.status||(e instanceof SyntaxError?400:503),{error:{code:e.code||'LOCAL_SERVICE_UNAVAILABLE',message:e.code||'Servicio local no disponible'}})}
});
server.listen(Number(env.GATEWAY_PORT),'127.0.0.1',()=>console.log('Local-only demo adapter ready; no cloud services configured.'));
