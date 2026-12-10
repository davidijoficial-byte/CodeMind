let pyodide=null;
self.onmessage=async event=>{
 const {type,code}=event.data||{};
 if(type==='init'){
  try{
   self.postMessage({type:'loading'});
   importScripts('https://cdn.jsdelivr.net/pyodide/v0.27.7/full/pyodide.js');
   pyodide=await loadPyodide({indexURL:'https://cdn.jsdelivr.net/pyodide/v0.27.7/full/'});
   pyodide.setStdout({batched:s=>self.postMessage({type:'stdout',text:s+'\n'})});
   pyodide.setStderr({batched:s=>self.postMessage({type:'stderr',text:s+'\n'})});
   self.postMessage({type:'ready'});
  }catch(error){self.postMessage({type:'error',text:String(error)})}
 }
 if(type==='run'){
  try{await pyodide.runPythonAsync(code);self.postMessage({type:'done'})}
  catch(error){self.postMessage({type:'error',text:String(error)})}
 }
};