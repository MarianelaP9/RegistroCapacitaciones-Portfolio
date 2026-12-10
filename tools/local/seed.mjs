import {env,root} from './env.mjs';
import {initializeApp} from 'firebase-admin/app';
import {getAuth} from 'firebase-admin/auth';
import {getFirestore,Timestamp} from 'firebase-admin/firestore';
import {execFileSync} from 'node:child_process';
import fs from 'node:fs';
initializeApp({projectId:env.DEMO_PROJECT_ID});
const db=getFirestore(),auth=getAuth();
if(!(await db.doc('salud/demo').get()).exists && !(await db.collection('usuarios').limit(1).get()).empty)throw Error('Refusing a non-demo database.');
const sql=fs.readFileSync(root+'/tools/local/storage-policies.sql','utf8');
execFileSync('docker',['compose','exec','-T','db','psql','-v','ON_ERROR_STOP=1','-U','postgres','-d','registro_portfolio'],{cwd:root,input:sql,stdio:['pipe','ignore','pipe']});
const storage='http://127.0.0.1:'+env.STORAGE_PORT;
const headers={Authorization:'Bearer '+env.SERVICE_KEY,'Content-Type':'application/json'};
let response=await fetch(storage+'/bucket',{method:'POST',headers,body:JSON.stringify({id:'informes_psicologicos',name:'informes_psicologicos',public:false,file_size_limit:5242880,allowed_mime_types:['application/pdf']})});
if(!response.ok && response.status!==400 && response.status!==409)throw Error('Local Storage bucket setup failed: '+response.status);
const now=new Date();
function fictitiousRut(number){let sum=0,multiplier=2;for(const digit of String(number).split('').reverse()){sum+=Number(digit)*multiplier;multiplier=multiplier===7?2:multiplier+1}const dv=11-(sum%11);return String(number)+'-'+(dv===11?'0':dv===10?'K':String(dv))}
for(const [index,role,key] of [[1,'admin','DEMO_ADMIN_PASSWORD'],[2,'rrhh','DEMO_RRHH_PASSWORD'],[3,'psicologo','DEMO_PSICOLOGO_PASSWORD']]){
 const uid='00000000-0000-4000-8000-'+String(index).padStart(12,'0');const email=role+'@empresa.example.test';
 try{await auth.getUser(uid)}catch{await auth.createUser({uid,email,password:env[key],displayName:role.toUpperCase()+' DEMO'})}
 const data={uid,nombre:role.toUpperCase()+' DEMO',email,correo:email,correoPersonal:role+'@portfolio.example.test',telefono:'',rut:fictitiousRut(99000010+index),rol:role,activo:true,estado:'Activo',intentosFallidos:0,bloqueadoHasta:null,fechaCreacion:Timestamp.fromDate(now)};
 for(const name of ['usuarios','trabajadores']){const ref=db.doc(name+'/'+uid);if(!(await ref.get()).exists)await ref.set(data)}
}
const stamp=days=>Timestamp.fromDate(new Date(now.getTime()+days*86400000));
const workers=[['demo-empleado-1',fictitiousRut(99000001),'Trabajador DEMO Uno','Ficticio','Administración'],['demo-empleado-2',fictitiousRut(99000002),'Trabajador DEMO Dos','Ficticio','Operaciones'],['demo-empleado-3',fictitiousRut(99000003),'Trabajador DEMO Tres','Ficticio','Soporte']];
for(let i=0;i<workers.length;i++){
 const [id,rut,nombres,apellidos,cargo]=workers[i];const documentId=rut.replace(/[.\-]/g,'').toUpperCase();const ref=db.doc('empleados/'+documentId);
 if(!(await ref.get()).exists)await ref.set({nombres,apellidos,rut,edad:30+i,cargo,salario:650000+i*100000,fechaIngreso:(()=>{const date=stamp(-90).toDate();return String(date.getDate()).padStart(2,'0')+'/'+String(date.getMonth()+1).padStart(2,'0')+'/'+date.getFullYear()})(),fechaUltimaEdicion:stamp(0),derivado:i<2,psicologoEmail:i<2?'psicologo@empresa.example.test':'',derivacionFecha:stamp(-3),fechaDerivacion:stamp(-3),estado:i===0?'En proceso':i===1?'Pendiente':'activo',motivo:'Caso DEMO ficticio para verificar el flujo; sin antecedentes clínicos.',area:'Demostración',informes:[],fichaPsicologica:''});
}
for(const [id,title,done] of [['demo-cap-1','Capacitación DEMO: inducción',false],['demo-cap-2','Capacitación DEMO: herramientas',true]]){
 const ref=db.doc('capacitaciones/'+id);
 if(!(await ref.get()).exists)await ref.set({titulo:title,nombre:title,descripcion:'Actividad ficticia de demostración.',institucion:'Organización académica DEMO',estado:done?'realizada':'pendiente',fechaInicio:stamp(-7),fechaFin:stamp(7),empleadosAsignados:workers.map(w=>w[1]),empleadosRealizaron:done?workers.map(w=>w[1]):[workers[0][1]],tipo:'Interna',modalidad:'Presencial',lugar:'Sala DEMO'});
}
// Minimal genuine one-page PDF fixture; never a clinical evaluation.
function pdf(){const objects=['<< /Type /Catalog /Pages 2 0 R >>','<< /Type /Pages /Kids [3 0 R] /Count 1 >>','<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>','<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>'];const text='BT /F1 18 Tf 50 700 Td (INFORME DEMO - SIN VALOR CLINICO) Tj 0 -40 Td /F1 11 Tf (Documento ficticio. Sin datos ni antecedentes reales.) Tj ET';objects.push('<< /Length '+Buffer.byteLength(text)+' >>\nstream\n'+text+'\nendstream');let output='%PDF-1.4\n',offsets=[0];for(let i=0;i<objects.length;i++){offsets.push(Buffer.byteLength(output));output+=(i+1)+' 0 obj\n'+objects[i]+'\nendobj\n'}const xref=Buffer.byteLength(output);output+='xref\n0 6\n0000000000 65535 f \n'+offsets.slice(1).map(n=>String(n).padStart(10,'0')+' 00000 n \n').join('')+'trailer\n<< /Size 6 /Root 1 0 R >>\nstartxref\n'+xref+'\n%%EOF';return Buffer.from(output)}
const file='demo-empleado-1/informe-demo.pdf';
response=await fetch(storage+'/object/informes_psicologicos/'+file,{method:'POST',headers:{Authorization:'Bearer '+env.SERVICE_KEY,'Content-Type':'application/pdf','x-upsert':'true'},body:pdf()});
if(!response.ok)throw Error('Demo PDF upload failed: '+response.status+' '+await response.text());
const worker=db.doc('empleados/'+workers[0][1].replace(/[.\-]/g,'').toUpperCase());const data=(await worker.get()).data();
if(!(data.informes||[]).some(i=>i.ruta_archivo===file))await worker.update({fichaPsicologica:'Informe adjunto: Informe DEMO sin valor clínico.pdf',urlPdf:file,informes:[...(data.informes||[]),{nombre_archivo:'Informe DEMO sin valor clínico.pdf',ruta_archivo:file,es_supabase:true,fecha_subida:now.toLocaleDateString('es-CL'),fecha_subida_raw:Timestamp.fromDate(now)}]});
await db.doc('salud/demo').set({status:'ok',fictitious:true,project:env.DEMO_PROJECT_ID});
console.log('Fictitious demo seeded; existing accounts, passwords, records and reports preserved.');
