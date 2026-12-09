const E=require('../dashboard/js/engine.js'),fs=require('fs');
const [,,csv,algo,d,q]=process.argv;
process.stdout.write(E.toText(E.simulate(E.parseCSV(fs.readFileSync(csv,'utf8')),algo,{doctors:+d,quantum:+q,aging:5})));
