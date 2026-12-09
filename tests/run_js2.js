const E=require('../dashboard/js/engine.js'),fs=require('fs'),a=process.argv.slice(2);
if(a[0]==='deadlock')process.stdout.write(E.deadlock(fs.readFileSync(a[1],'utf8')));
else{const P=E.parseCSV(fs.readFileSync(a[1],'utf8'));
 process.stdout.write(a[0]==='mem'?E.memory(P,a[2],a[3]):E.banker(P,[+a[2],+a[3],+a[4]],+a[5]))}
