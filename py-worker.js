let pyodide=null;
let nextInputId=1;
const pendingInputs=new Map();
let running=false;

function requestInput(promptText){
 const id=nextInputId++;
 self.postMessage({type:'input_request',id,prompt:String(promptText||'')});
 return new Promise((resolve,reject)=>pendingInputs.set(id,{resolve,reject}));
}

self.onmessage=async event=>{
 const message=event.data||{};
 const {type,code,id,value,cancelled}=message;
 if(type==='input_response'){
  const pending=pendingInputs.get(id);
  if(!pending)return;
  pendingInputs.delete(id);
  if(cancelled)pending.reject(new Error('Entrada cancelada por el usuario.'));
  else pending.resolve(String(value??''));
  return;
 }
 if(type==='init'){
  if(pyodide)return;
  try{
   self.postMessage({type:'loading'});
   importScripts('https://cdn.jsdelivr.net/pyodide/v0.27.7/full/pyodide.js');
   pyodide=await loadPyodide({indexURL:'https://cdn.jsdelivr.net/pyodide/v0.27.7/full/'});
   pyodide.setStdout({batched:text=>self.postMessage({type:'stdout',text:text+'\n'})});
   pyodide.setStderr({batched:text=>self.postMessage({type:'stderr',text:text+'\n'})});
   pyodide.globals.set('__codemind_input_js',promptText=>requestInput(promptText));
   await pyodide.runPythonAsync(`
async def __codemind_input(prompt=""):
    return await __codemind_input_js(str(prompt))
`);
   self.postMessage({type:'ready'});
  }catch(error){self.postMessage({type:'error',text:String(error)})}
  return;
 }
 if(type==='run'){
  if(!pyodide){self.postMessage({type:'error',text:'El motor Python todavía no está preparado.'});return}
  if(running){self.postMessage({type:'error',text:'Ya hay un programa en ejecución.'});return}
  running=true;
  try{
   pyodide.globals.set('__codemind_source',String(code??''));
   await pyodide.runPythonAsync(`
import ast as __cm_ast

class __CodeMindInputTransformer(__cm_ast.NodeTransformer):
    def __init__(self, async_names):
        self.async_names = async_names

    def visit_FunctionDef(self, node):
        self.generic_visit(node)
        if node.name in self.async_names:
            return __cm_ast.copy_location(
                __cm_ast.AsyncFunctionDef(
                    name=node.name,
                    args=node.args,
                    body=node.body,
                    decorator_list=node.decorator_list,
                    returns=node.returns,
                    type_comment=node.type_comment,
                    type_params=getattr(node, "type_params", [])
                ),
                node
            )
        return node

    def visit_Call(self, node):
        self.generic_visit(node)
        if isinstance(node.func, __cm_ast.Name) and node.func.id == "input":
            return __cm_ast.copy_location(
                __cm_ast.Await(
                    __cm_ast.Call(
                        func=__cm_ast.Name(id="__codemind_input", ctx=__cm_ast.Load()),
                        args=node.args,
                        keywords=node.keywords
                    )
                ),
                node
            )
        if isinstance(node.func, __cm_ast.Name) and node.func.id in self.async_names:
            return __cm_ast.copy_location(__cm_ast.Await(node), node)
        if isinstance(node.func, __cm_ast.Attribute) and node.func.attr in self.async_names:
            return __cm_ast.copy_location(__cm_ast.Await(node), node)
        return node

async def __codemind_execute(source):
    tree = __cm_ast.parse(source, filename="<CodeMind>")
    function_nodes = [node for node in __cm_ast.walk(tree) if isinstance(node, (__cm_ast.FunctionDef, __cm_ast.AsyncFunctionDef))]
    async_names = set()
    dependencies = {}
    for function in function_nodes:
        calls = set()
        has_input = False
        for child in __cm_ast.walk(function):
            if isinstance(child, __cm_ast.Call) and isinstance(child.func, __cm_ast.Name):
                if child.func.id == "input":
                    has_input = True
                else:
                    calls.add(child.func.id)
            elif isinstance(child, __cm_ast.Call) and isinstance(child.func, __cm_ast.Attribute):
                calls.add(child.func.attr)
        dependencies[function.name] = calls
        if has_input:
            async_names.add(function.name)
    changed = True
    while changed:
        changed = False
        for name, calls in dependencies.items():
            if name not in async_names and calls.intersection(async_names):
                async_names.add(name)
                changed = True
    transformed = __CodeMindInputTransformer(async_names).visit(tree)
    __cm_ast.fix_missing_locations(transformed)
    compiled = compile(transformed, "<CodeMind>", "exec", flags=__cm_ast.PyCF_ALLOW_TOP_LEVEL_AWAIT)
    result = eval(compiled, globals())
    if result is not None:
        await result

await __codemind_execute(__codemind_source)
`);
   self.postMessage({type:'done'});
  }catch(error){self.postMessage({type:'error',text:String(error)})}
  finally{running=false;pyodide.globals.delete('__codemind_source')}
 }
};
