//! Single local translator. No listening socket, network requests or chat logs.
use crate::avm2::function::FunctionArgs;
use crate::avm2::parameters::ParametersExt;
use crate::avm2::{Activation, AvmString, Error, Value};
use std::cell::RefCell;
use std::io::{BufRead, BufReader, Write};
use std::process::{Command, Stdio};
use std::sync::mpsc::{channel, Receiver, Sender, TryRecvError};
use std::time::Duration;

struct Worker {
    input: Sender<String>,
    output: Receiver<String>,
    busy: bool,
    owner: String,
}

thread_local! {
    static WORKER: RefCell<Option<Worker>> = const { RefCell::new(None) };
}

fn run(input: Receiver<String>, output: Sender<String>) -> Option<()> {
    let script = std::env::current_exe().ok()?.parent()?.join("Core/Translator/translate.py");
    let path = crate::translator_path::directory()?;
    if !crate::translator_path::ready(&path) {return None;}
    let mut cmd = Command::new(path.join("runtime/python.exe"));
    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        cmd.creation_flags(0x08004000); // CREATE_NO_WINDOW | BELOW_NORMAL_PRIORITY_CLASS
    }
    let mut child = cmd.current_dir(path).args(["-I","-B","-u"]).arg(script)
        .env("OMP_NUM_THREADS","1").env("OPENBLAS_NUM_THREADS","1")
        .stdin(Stdio::piped()).stdout(Stdio::piped()).stderr(Stdio::null()).spawn().ok()?;
    let mut stdin = child.stdin.take()?;
    let mut stdout = BufReader::new(child.stdout.take()?);
    while let Ok(line) = input.recv_timeout(Duration::from_secs(10)) {
        let mut answer = String::new();
        if writeln!(stdin, "{line}").is_err() || stdout.read_line(&mut answer).unwrap_or(0)==0
            || output.send(answer.trim().to_owned()).is_err() { break; }
    }
    drop(stdin);
    let _ = child.kill();
    let _ = child.wait();
    None
}

pub fn exchange<'gc>(
    activation: &mut Activation<'_, 'gc>, _: Value<'gc>, args: FunctionArgs<'_, 'gc>,
) -> Result<Value<'gc>, Error<'gc>> {
    let movie = activation.caller_movie_or_root();
    let owner = movie.url();
    if !crate::show_all_apis() || !(owner.starts_with("https://game.aq.com/") ||
        owner.starts_with("https://www.aq.com/") || owner.starts_with("file:")) {
        return Ok(Value::Null);
    }
    let request = args.get_string(activation, 0).to_utf8_lossy().into_owned();
    if request=="ready" {
        let ready=crate::translator_path::directory().is_some_and(|p|crate::translator_path::ready(&p));
        return Ok(AvmString::new_utf8(activation.gc(),if ready {"yes"} else {"no"}).into());
    }
    if request.len()>1600 || request.contains(['\r','\n','\0']) { return Ok(Value::Null); }
    let reply = WORKER.with(|cell| {
        let mut slot = cell.borrow_mut();
        if slot.as_ref().is_some_and(|w| w.owner != owner) { return None; }
        if request == "stop" { *slot=None; return None; }
        if request.is_empty() {
            let w = slot.as_mut()?;
            return match w.output.try_recv() {
                Ok(s) => {w.busy=false;Some(s)}
                Err(TryRecvError::Empty) => Some(String::new()),
                Err(_) => {*slot=None;None}
            };
        }
        if let Some(w) = slot.as_mut() {
            if w.busy {return None;}
            if w.input.send(request.clone()).is_ok() {w.busy=true;return Some(String::new());}
        }
        let (tx,rx)=channel();
        let (out,answers)=channel();
        tx.send(request).ok()?;
        std::thread::Builder::new().name("chat-local".into()).spawn(move || {run(rx,out);}).ok()?;
        *slot=Some(Worker{input:tx,output:answers,busy:true,owner:owner.to_string()});
        Some(String::new())
    });
    Ok(reply.map_or(Value::Null, |s| AvmString::new_utf8(activation.gc(), s).into()))
}

