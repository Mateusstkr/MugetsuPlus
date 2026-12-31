//! First-run, per-user installation. All URLs and SHA-256 digests ship in the executable.
use anyhow::{Context, Result, ensure};
use reqwest::blocking::Client;
use sha2::{Digest, Sha256};
use std::{fs::{self, File}, io::{self, Read, Write}, path::Path, time::Duration};
use zip::ZipArchive;

const PACKAGES: &[(&str, &str, &str)] = &[
    ("python","https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip",
     "4acbed6dd1c744b0376e3b1cf57ce906f9dc9e95e68824584c8099a63025a3c3"),
    ("msvc","https://files.pythonhosted.org/packages/98/33/be9ef68901200813fc174a06758b4ae48ca4eb58fa783280dd879d5fd048/msvc_runtime-14.51.36231-cp312-cp312-win_amd64.whl",
     "89f70d1a37bb64164cdb09d02dd82d6b1400e1310be2995b4ed5a9f23efe2222"),
    ("ctranslate2","https://files.pythonhosted.org/packages/ec/4c/0ecd260233290bee4b2facec4d8e755e57d8781d68f276e1248433993c9f/ctranslate2-4.6.0-cp312-cp312-win_amd64.whl",
     "511cdf810a5bf6a2cec735799e5cd47966e63f8f7688fdee1b97fed621abda00"),
    ("sentencepiece","https://files.pythonhosted.org/packages/2d/81/92df5673c067148c2545b1bfe49adfd775bcc3a169a047f5a0e6575ddaca/sentencepiece-0.2.1-cp312-cp312-win_amd64.whl",
     "4cdc7c36234fda305e85c32949c5211faaf8dd886096c7cea289ddc12a2d02de"),
    ("lingua-language-detector","https://files.pythonhosted.org/packages/af/56/ec90f90afcdf09b3c1ed52f4c65430d5454e5ef2cc101220b91a37bfb719/lingua_language_detector-2.1.1-cp312-cp312-win_amd64.whl",
     "a54d976a1daa8ecb5fd3f36e1ed5d3f9a363beed6edca22e88e49a8af9c4757a"),
    ("numpy","https://files.pythonhosted.org/packages/36/fa/8c9210162ca1b88529ab76b41ba02d433fd54fecaf6feb70ef9f124683f1/numpy-2.2.6-cp312-cp312-win_amd64.whl",
     "c1f9540be57940698ed329904db803cf7a402f3fc200bfe599334c9bd84a40b2"),
    ("setuptools","https://files.pythonhosted.org/packages/a3/dc/17031897dae0efacfea57dfd3a82fdd2a2aeb58e0ff71b77b87e44edc772/setuptools-80.9.0-py3-none-any.whl",
     "062d34222ad13e0cc312a4c02d73f059e86a4acbfbdea8f8f76b28c99f306922"),
    ("pyyaml","https://files.pythonhosted.org/packages/0c/e8/4f648c598b17c3d06e8753d7d13d57542b30d56e6c2dedf9c331ae56312e/PyYAML-6.0.2-cp312-cp312-win_amd64.whl",
     "7e7401d0de89a9a855c839bc697c079a4af81cf878373abd7dc625847d25cbd8"),
    ("en_pt","https://argos-net.com/v1/translate-en_pt-1_9.argosmodel",
     "0c5350a2fa5b923de1346edc0d42e08e38bab2e33cede3a0b9a48eb4281ad8a9"),
    ("pt_en","https://argos-net.com/v1/translate-pt_en-1_9.argosmodel",
     "ae76df6f650895c16f2b582065014fab496755ca846ecb19fae81d51f332a38e"),
    ("en_es","https://argos-net.com/v1/translate-en_es-1_0.argosmodel",
     "d698d0ef87ad70d5d184b7fa6965905bf4368f09a2bb9ffb165a79bac96af0c4"),
    ("es_en","https://argos-net.com/v1/translate-es_en-1_0.argosmodel",
     "1b963aa0e0cb6e5ce874f0aa1a1949a19bc4d762e833532239a8834340f6b378"),
    ("en_fr","https://argos-net.com/v1/translate-en_fr-1_0.argosmodel",
     "c1a69b39280b85aa2a84a35e433c08cbe9bf773997909f3a92e562789be1c3cb"),
    ("fr_en","https://argos-net.com/v1/translate-fr_en-1_0.argosmodel",
     "4119c11587ce1d6b53d87c6c5a6277a815243a1d52699f28ed0ec9cd44efd997"),
    ("en_de","https://argos-net.com/v1/translate-en_de-1_3.argosmodel",
     "6cd847f0c06c9c66013e6b0932e07fd54a6d90894659c02bf6c5247b72fb25b1"),
    ("de_en","https://argos-net.com/v1/translate-de_en-1_3.argosmodel",
     "becc2b0011f8249fcb89be9ecb75ba0d876b1fab93c28ee6ff0420936897d637"),
    ("en_it","https://argos-net.com/v1/translate-en_it-1_0.argosmodel",
     "dde2180001a47904ecbbd688a41e35db8a040e4fd5b52e4f29b4bb499516ab32"),
    ("it_en","https://argos-net.com/v1/translate-it_en-1_0.argosmodel",
     "d2dd23b8b702f612b8127f07c7a0391f5f2a8b93344e6ddc9dd93c81824e85cb"),
];

pub fn start() {
    if let Err(e) = std::thread::Builder::new().name("translator-setup".into()).spawn(|| {
        if let Err(e) = install() {
            tracing::warn!("Translator setup failed, will retry on next launch: {e:#}");
        }
    }) {
        tracing::warn!("Could not start translator setup: {e}");
    }
}

fn install() -> Result<()> {
    let location = ruffle_core::translator_path::directory().context("No local application folder")?;
    if ruffle_core::translator_path::ready(&location) { return Ok(()); }
    let parent = location.parent().context("Invalid translator folder")?;
    fs::create_dir_all(parent)?;
    let guard = File::options().write(true).create(true).truncate(false).open(parent.join("setup.lock"))?;
    match guard.try_lock() {
        Err(std::fs::TryLockError::WouldBlock) => return Ok(()),
        Err(e) => return Err(e.into()),
        Ok(()) => {}
    }
    if ruffle_core::translator_path::ready(&location) { return Ok(()); }
    let staging = parent.join("v1.partial");
    fs::create_dir_all(&staging)?;
    let client = Client::builder().https_only(true).connect_timeout(Duration::from_secs(15))
        .timeout(Duration::from_secs(600)).build()?;
    // Keep completed packages between launches. At most two downloads at once.
    std::thread::scope(|scope| -> Result<()> {
        let mut workers = Vec::new();
        for lane in 0..2 {
            let (client, staging) = (&client, &staging);
            workers.push(scope.spawn(move || -> Result<()> {
                for &(id,url,hash) in PACKAGES.iter().skip(lane).step_by(2) {
                    package(client,staging,id,url,hash).with_context(|| format!("package {id}"))?;
                }
                Ok(())
            }));
        }
        for worker in workers {
            worker.join().map_err(|_| anyhow::anyhow!("download thread failed"))??;
        }
        Ok(())
    })?;
    ensure!(ruffle_core::translator_path::ready(&staging), "incomplete translator");
    for &(id,_,_) in PACKAGES {
        fs::remove_file(staging.join(format!("{id}.done")))?;
    }
    ensure!(staging.join("runtime/msvcp140.dll").is_file(),"missing VC runtime");
    if location.exists() {
        // Repair an incomplete installation without deleting the user's files.
        let previous = parent.join(format!("incomplete-{}",std::process::id()));
        fs::rename(&location, &previous)?;
        if let Err(e) = fs::rename(&staging,&location) {
            fs::rename(previous,&location)?;
            return Err(e.into());
        }
    } else {
        fs::rename(&staging,&location)?;
    }
    tracing::info!("Offline translator installed");
    Ok(())
}

fn package(client:&Client, dir:&Path, id:&str, url:&str, expected:&str) -> Result<()> {
    let mark = dir.join(format!("{id}.done"));
    if fs::read_to_string(&mark).ok().as_deref()==Some(expected) { return Ok(()); }
    let archive = dir.join(format!("{id}.download"));
    for attempt in 0..3 {
        let result = download(client,url,&archive,expected);
        if result.is_ok() { break; }
        if attempt == 2 { return result; }
        std::thread::sleep(Duration::from_secs(1 << attempt));
    }
    unpack(&archive,dir,id)?;
    fs::remove_file(&archive)?;
    fs::write(mark,expected)?;
    Ok(())
}

fn download(client:&Client,url:&str,path:&Path,expected:&str) -> Result<()> {
    let mut response=client.get(url).send()?.error_for_status()?;
    let mut out=File::create(path)?;
    let mut digest=Sha256::new();
    let mut buf=[0u8;65536];
    let mut size=0usize;
    loop {
        let n=response.read(&mut buf)?;
        if n==0 {break;}
        size+=n;
        ensure!(size<=256*1024*1024,"package too large");
        digest.update(&buf[..n]);
        out.write_all(&buf[..n])?;
    }
    out.flush()?;
    ensure!(format!("{:x}",digest.finalize())==expected,"SHA-256 mismatch");
    Ok(())
}

fn unpack(archive:&Path,dir:&Path,id:&str) -> Result<()> {
    let mut zip=ZipArchive::new(File::open(archive)?)?;
    for i in 0..zip.len() {
        let mut entry=zip.by_index(i)?;
        if entry.is_dir() { continue; }
        let relative=entry.enclosed_name().context("invalid package path")?;
        let destination=if id.contains('_') {
            let mut parts=relative.components();
            parts.next();
            let part=parts.as_path();
            if !(part.starts_with("model") || matches!(part.to_str(),Some("sentencepiece.model"|"metadata.json"|"README.md"))) { continue; }
            dir.join(id).join(part)
        } else if id=="msvc" {
            if !entry.name()?.ends_with(".data/data/msvcp140.dll") {continue;}
            dir.join("runtime/msvcp140.dll")
        } else {
            dir.join("runtime").join(relative)
        };
        fs::create_dir_all(destination.parent().context("missing folder")?)?;
        io::copy(&mut entry,&mut File::create(destination)?)?;
    }
    Ok(())
}


