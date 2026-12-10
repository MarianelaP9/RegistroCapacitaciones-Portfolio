import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
export const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../..');
export const env=Object.fromEntries(fs.readFileSync(path.join(root,'.env'),'utf8').split(/\r?\n/).filter(x=>/^[A-Z_]+=/.test(x)).map(x=>{const i=x.indexOf('=');return[x.slice(0,i),x.slice(i+1)]}));
if(env.DEMO_PROJECT_ID!=='demo-registro-portfolio'||env.COMPOSE_PROJECT_NAME!=='registro-portfolio')throw Error('Refusing a non-demo installation.');
process.env.FIREBASE_AUTH_EMULATOR_HOST='127.0.0.1:'+env.AUTH_PORT;
process.env.FIRESTORE_EMULATOR_HOST='127.0.0.1:'+env.FIRESTORE_PORT;
process.env.GCLOUD_PROJECT=env.DEMO_PROJECT_ID;
