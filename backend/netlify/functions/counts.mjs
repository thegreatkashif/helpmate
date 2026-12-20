import {getStore} from '@netlify/blobs';

export const config={schedule:'0 1 * * *'};
export default async function counts(){
 const db=getStore('registrations');
 const now=Date.now();
 const result={registered:0,reporting:0,active7:0,active30:0};
 for await (const page of db.list({paginate:true})){
   for(let i=0;i<page.blobs.length;i+=10){
     await Promise.all(page.blobs.slice(i,i+10).map(async ({key})=>{
       const row=await db.get(key,{type:'json'});
       if(!row)return;
       result.registered++;
       if(!row.active)return;
       result.reporting++;
       const age=(now-Date.parse(row.active))/86400000;
       if(age<7)result.active7++;
       if(age<30)result.active30++;
     }));
   }
 }
 const date=new Date(now).toISOString().slice(0,10);
 await getStore("counts-backup").setJSON(date,result);
 await getStore('daily-counts').setJSON(date,result);
 console.log(JSON.stringify(result));
}
