use std::path::{Path,PathBuf};

pub fn directory() -> Option<PathBuf> {
    let bundled = std::env::current_exe().ok()?.parent()?.join("Core/Translator");
    if ready(&bundled) {return Some(bundled);}
    Some(PathBuf::from(std::env::var_os("LOCALAPPDATA")?).join("Ruffle/Translator/v1"))
}

pub fn ready(root:&Path) -> bool {
    ["runtime/python.exe","runtime/python312.zip","runtime/ctranslate2/ctranslate2.dll",
     "runtime/sentencepiece/__init__.py","runtime/lingua/__init__.py","runtime/numpy/__init__.py",
     "runtime/pkg_resources/__init__.py","runtime/yaml/__init__.py"]
        .iter().all(|file|root.join(file).is_file()) &&
    ["en_pt","pt_en","en_es","es_en","en_fr","fr_en","en_it","it_en","en_de","de_en"]
        .iter().all(|pair|root.join(pair).join("model/model.bin").is_file()
            && root.join(pair).join("sentencepiece.model").is_file())
}

