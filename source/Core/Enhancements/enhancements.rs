//! Use AQW's own header layout, btnMoreInfo and rollover handlers.
//! Resolve the class members by name at load time. No changes to item data.
use swf::avm2::{types::*, write::Writer};

type Name = Index<Multiname>;

fn named(pool: &ConstantPool, index: Name, expected: &[u8]) -> bool {
    let Some(Multiname::QName { name, .. }) = pool.multinames.get(index.0.wrapping_sub(1) as usize) else {
        return false;
    };
    pool.strings.get(name.0.wrapping_sub(1) as usize).is_some_and(|s| s == expected)
}

fn member<'a>(pool: &ConstantPool, class: &'a Instance, name: &[u8]) -> Option<&'a Trait> {
    class.traits.iter().find(|t| named(pool, t.name, name))
}

fn method_body(abc: &AbcFile, class: &Instance, name: &[u8], args: usize) -> Option<usize> {
    let TraitKind::Method { method, .. } = member(&abc.constant_pool, class, name)?.kind else {
        return None;
    };
    let m = abc.methods.get(method.0 as usize)?;
    let i = m.body?.0 as usize;
    (m.params.len() == args && i < abc.method_bodies.len()).then_some(i)
}

fn method(abc: &AbcFile, class: &Instance, name: &[u8], args: usize) -> Option<usize> {
    let i = method_body(abc, class, name, args)?;
    abc.method_bodies[i].exceptions.is_empty().then_some(i)
}

fn string(pool: &mut ConstantPool, s: &str) -> Index<String> {
    pool.strings.push(s.as_bytes().to_vec());
    Index::new(pool.strings.len() as u32)
}

fn qname(pool: &mut ConstantPool, namespace: Index<Namespace>, s: &str) -> Name {
    let name = string(pool, s);
    pool.multinames.push(Multiname::QName { namespace, name });
    Index::new(pool.multinames.len() as u32)
}

fn code(ops: &[Op]) -> Vec<u8> {
    let mut bytes = Vec::new();
    let mut writer = Writer::new(&mut bytes);
    for op in ops {
        writer.write_op(op).expect("writing to Vec");
    }
    bytes
}

pub(super) fn install(abc: &mut AbcFile) -> Option<()> {
    use Op::*;
    let pool = &abc.constant_pool;
    let find = |name: &[u8]| abc.instances.iter().find(|c| named(pool, c.name, name));
    let frame = find(b"LPFFrameEnhText")?;
    let game = find(b"Game")?;
    let login = find(b"World").and_then(|w| method(abc, w, b"initAchievements", 0));
    let daily_menu = find(b"interfaceMenu").and_then(|menu| {
        let ctor = abc.methods.get(menu.init_method.0 as usize)?;
        let init = ctor.body?.0 as usize;
        let click = method(abc, menu, b"onClick", 1)?;
        let root = member(pool, menu, b"rootClass")?.name;
        (ctor.params.len() == 3 && abc.method_bodies.get(init)?.exceptions.is_empty())
            .then_some((init, click, root))
    });
    let icon = find(b"LPFElementInvAQRow")
        .and_then(|row| method_body(abc, row, b"resolveLinkage", 1));
    let info = method_body(abc, game, b"getItemInfoStringB", 1);
    let overview = find(b"statsPanel");
    let overview_methods = [
        (b"updateBase".as_slice(), b"tCat".as_slice(), "overviewCategory"),
        (b"update", b"tCore", "overviewGear"),
    ].map(|(name, field, formatter)| {
        let class = overview?;
        let index = method(abc, class, name, 0)?;
        Some((index, member(pool, class, field)?.name, formatter))
    });
    let draw = method(abc, frame, b"fDraw", 0);
    let header = method(abc, frame, b"buildHeaderLine", 5)?;
    let tooltip = method(abc, game, b"procTipText", 1)?;
    method(abc, frame, b"addProcTip", 2)?;
    let add = member(pool, frame, b"addProcTip")?.name;
    let pattern = member(pool, frame, b"iEnh")?.name;
    let item = member(pool, frame, b"iSel")?.name;
    let preview = member(pool, frame, b"eSel")?.name;
    let procs = member(pool, game, b"procInfo")?.name;
    let body = &abc.method_bodies[header];
    if !body.code.ends_with(&code(&[ReturnValue])) || body.num_locals < 6 {
        return None;
    }

    let pool = &mut abc.constant_pool;
    let package = string(pool, "mugetsu");
    pool.namespaces.push(Namespace::Package(package));
    let ns = Index::new(pool.namespaces.len() as u32);
    let helper = qname(pool, ns, "EnhancementTips");
    pool.namespaces.push(Namespace::Package(Index::new(0)));
    let public = Index::new(pool.namespaces.len() as u32);
    // Translate only the finished display values, never the class or equipment data.
    for (index, field, formatter) in overview_methods.into_iter().flatten() {
        let body = &mut abc.method_bodies[index];
        if body.code.ends_with(&code(&[ReturnVoid])) {
            let format = qname(pool, public, formatter);
            body.max_stack = body.max_stack.max(2);
            body.code.pop();
            body.code.extend(code(&[
                GetLex { index: helper }, GetLocal { index: 0 }, GetProperty { index: field },
                CallPropVoid { index: format, num_args: 1 }, ReturnVoid,
            ]));
        }
    }
    let passive = qname(pool, public, "passive");
    let describe = qname(pool, public, "describe");

    // Give the stock constructor one extra entry. AQW still builds the
    // symbol, label, hit area, hover state and layout for every row.
    if let Some((init, click, root)) = daily_menu {
        let panel = qname(pool, ns, "DailyPanel");
        if let Some(index) = login {
            let body = &mut abc.method_bodies[index];
            if body.code.ends_with(&code(&[ReturnVoid])) {
                let load = qname(pool, public, "onLogin");
                body.code.pop();
                body.max_stack = body.max_stack.max(2);
                body.code.extend(code(&[
                    GetLex { index: panel }, GetLocal { index: 0 },
                    CallPropVoid { index: load, num_args: 1 }, ReturnVoid,
                ]));
            }
        }
        let entries = qname(pool, public, "menuEntries");
        let handle = qname(pool, public, "handleMenu");
        let ctor = &mut abc.method_bodies[init];
        let mut prefix = code(&[
            GetLex { index: panel }, GetLocal { index: 1 },
            CallProperty { index: entries, num_args: 1 }, SetLocal { index: 1 },
        ]);
        prefix.append(&mut ctor.code);
        ctor.code = prefix;
        ctor.max_stack = ctor.max_stack.max(2);

        let handler = &mut abc.method_bodies[click];
        let mut prefix = code(&[
            GetLex { index: panel }, GetLocal { index: 0 }, GetProperty { index: root },
            GetLocal { index: 1 }, CallProperty { index: handle, num_args: 2 },
            IfFalse { offset: 1 }, ReturnVoid,
        ]);
        prefix.append(&mut handler.code);
        handler.code = prefix;
        handler.max_stack = handler.max_stack.max(3);
    }

    // Adapt only the argument of the two display methods. The row keeps
    // its original item for selection, quantity, use and other actions.
    let consumables = qname(pool, ns, "Consumables");
    for (target, adapter) in [(icon, "iconView"), (info, "descriptionView")] {
        let Some(index) = target else { continue };
        let body = &mut abc.method_bodies[index];
        let adapter = qname(pool, public, adapter);
        let mut prefix = code(&[
            GetLex { index: consumables }, GetLocal { index: 1 },
            CallProperty { index: adapter, num_args: 1 }, SetLocal { index: 1 },
        ]);
        // Branches are relative, but exception handlers use absolute offsets.
        let shift = prefix.len() as u32;
        for handler in &mut body.exceptions {
            handler.from_offset += shift;
            handler.to_offset += shift;
            handler.target_offset += shift;
        }
        body.max_stack = body.max_stack.max(2);
        prefix.append(&mut body.code);
        body.code = prefix;
    }

    // fDraw ends after showStats, including the paths with boost icons and
    // early returns inside showStats. Keep every existing branch target.
    if let Some(draw) = draw {
        let body = &mut abc.method_bodies[draw];
        if body.code.last() == code(&[ReturnVoid]).first() {
            let format = qname(pool, public, "formatStats");
            body.max_stack = body.max_stack.max(3);
            body.code.pop();
            body.code.extend(code(&[
                GetLex { index: helper }, GetLocal { index: 0 },
                GetLocal { index: 0 }, GetProperty { index: item },
                CallPropVoid { index: format, num_args: 2 }, ReturnVoid,
            ]));
        }
    }

    // Reserve the same 34 pixels as the weapon path before AQW measures the text.
    let body = &mut abc.method_bodies[header];
    let id = body.num_locals;
    let field = id + 1;
    body.num_locals += 2;
    body.max_stack = body.max_stack.max(5);
    let reserve = code(&[GetLocal { index: 5 }, PushByte { value: 34 }, SubtractI, SetLocal { index: 5 }]);
    let mut start = code(&[
        GetLex { index: helper }, GetLocal { index: 1 },
        GetLocal { index: 0 }, GetProperty { index: pattern },
        GetLocal { index: 0 }, GetProperty { index: item },
        GetLocal { index: 0 }, GetProperty { index: preview },
        CallProperty { index: passive, num_args: 4 }, ConvertI, Dup, SetLocal { index: id },
        IfFalse { offset: reserve.len() as i32 },
    ]);
    start.extend(reserve);
    body.code.pop();
    start.append(&mut body.code);
    let attach = code(&[
        GetLocal { index: 0 }, GetLocal { index: field }, GetLocal { index: id },
        CallPropVoid { index: add, num_args: 2 },
    ]);
    start.extend(code(&[Dup, SetLocal { index: field }, GetLocal { index: id },
        IfFalse { offset: attach.len() as i32 }]));
    start.extend(attach);
    start.extend(code(&[ReturnValue]));
    body.code = start;

    // Null means an unknown trait. Execute the unmodified game method in that case.
    let body = &mut abc.method_bodies[tooltip];
    body.max_stack = body.max_stack.max(3);
    let mut start = code(&[
        GetLex { index: helper }, GetLocal { index: 1 },
        GetLocal { index: 0 }, GetProperty { index: procs },
        CallProperty { index: describe, num_args: 2 }, Dup,
        IfFalse { offset: 1 }, ReturnValue, Pop,
    ]);
    start.append(&mut body.code);
    body.code = start;
    for modern in [false, true] {
        let _ = install_chat(abc, ns, public, modern);
    }
    Some(())
}

// The Book is a separate movie. Keep its own tab selection, Q/E and closePage lifecycle.
pub(super) fn install_book(abc: &mut AbcFile) -> Option<()> {
    use Op::*;
    let pool = &abc.constant_pool;
    let pos = abc.instances.iter().position(|c| named(pool, c.name, b"BolBook"))?;
    let book = &abc.instances[pos];
    let show = method(abc, book, b"showTab", 1)?;
    let page = member(pool, book, b"page")?.name;
    let select = member(pool, book, b"showTab")?.name;
    let class = book.name;
    let labels = abc.classes.get(pos)?.traits.iter().find(|t| named(pool,t.name,b"LABELS"))?.name;
    member(pool, book, b"ui")?;
    member(pool, book, b"closePage")?;
    let body = &mut abc.method_bodies[show];
    if !body.code.ends_with(&code(&[ReturnVoid])) { return None; }
    let pool = &mut abc.constant_pool;
    let package = string(pool, "mugetsu");
    pool.namespaces.push(Namespace::Package(package));
    let ns = Index::new(pool.namespaces.len() as u32);
    let helper = qname(pool, ns, "Ultras");
    pool.namespaces.push(Namespace::Package(Index::new(0)));
    let public = Index::new(pool.namespaces.len() as u32);
    let render = qname(pool, public, "render");
    body.max_stack = body.max_stack.max(7);
    body.code.pop();
    body.code.extend(code(&[
        GetLocal { index: 0 }, GetLex { index: helper }, GetLocal { index: 0 },
        GetLocal { index: 1 }, GetLocal { index: 0 }, GetProperty { index: page },
        GetLex { index: class }, GetProperty { index: labels },
        GetLocal { index: 0 }, GetProperty { index: select },
        CallProperty { index: render, num_args: 5 }, SetProperty { index: page }, ReturnVoid,
    ]));
    Some(())
}


// Use AQW's validated message and the already filtered chat history.
fn install_chat(abc: &mut AbcFile, ns: Index<Namespace>, public: Index<Namespace>, modern: bool) -> Option<()> {
    use Op::*;
    let p = &abc.constant_pool;
    let class = abc.instances.iter().find(|c| named(p,c.name,if modern {b"Chat2"} else {b"Chat"}))?;
    let init = method(abc,class,b"init",0)?;
    let update = method(abc,class,b"updateMsgEntry",0)?;
    let receive = method(abc,class,b"pushMsg",6)?;
    let submit = method_body(abc,class,b"submitMsg",4)?;
    let mut hooks = vec![(update,"resize",vec![])];
    if modern {
        hooks.push((init,"attachModern",vec![]));
        hooks.push((method(abc,class,b"setMinimalMode",1)?,"resize",vec![]));
        hooks.push((receive,"receivedModern",vec![member(p,class,b"messages")?.name,member(p,class,b"setScrollForBottom")?.name]));
    } else {
        hooks.push((init,"attach",vec![]));
        hooks.push((receive,"received",vec![member(p,class,b"chatArray")?.name,
            member(p,class,b"t1Arr")?.name,member(p,class,b"fmtLine")?.name,
            member(p,class,b"t1Ts")?.name,member(p,class,b"clearLines")?.name]));
    }
    for &(i,_,_) in &hooks {
        if !abc.method_bodies[i].code.ends_with(&code(&[ReturnVoid])) { return None; }
    }
    // Boundary after the built-in safety checks, before the history/command block.
    let marker = code(&[ReturnVoid, GetScopeObject{index:1}, PushByte{value:0},
        SetSlot{index:14},GetScopeObject{index:1},GetLocal{index:0}]);
    let body=&abc.method_bodies[submit];
    let mut positions=body.code.windows(marker.len()).enumerate().filter(|(_,b)| *b==marker);
    let start=positions.next()?.0+1;
    if positions.next().is_some() {return None;}
    let p=&mut abc.constant_pool;
    let ui=qname(p,ns,"ChatTranslator");
    for (i,name,fields) in hooks {
        let body=&mut abc.method_bodies[i];
        let mut ops=vec![GetLex{index:ui},GetLocal{index:0}];
        let count=1+fields.len() as u32;
        for field in fields {ops.extend([GetLocal{index:0},GetProperty{index:field}]);}
        ops.extend([CallPropVoid{index:qname(p,public,name),num_args:count},ReturnVoid]);
        body.max_stack=body.max_stack.max(count+1);
        body.code.pop();
        body.code.extend(code(&ops));
    }
    let body=&mut abc.method_bodies[submit];
    let insertion=code(&[GetLex{index:ui},GetLocal{index:0},GetScopeObject{index:1},GetSlot{index:1},
        GetLocal{index:2},GetLocal{index:3},GetLocal{index:4},
        CallProperty{index:qname(p,public,"outgoing"),num_args:5},IfFalse{offset:1},ReturnVoid]);
    for e in &mut body.exceptions {
        for off in [&mut e.from_offset,&mut e.to_offset,&mut e.target_offset] {
            if *off > start as u32 {*off+=insertion.len() as u32;}
        }
    }
    body.max_stack=body.max_stack.max(6);
    body.code.splice(start..start,insertion);
    Some(())
}
