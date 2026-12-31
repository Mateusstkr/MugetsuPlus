"""Offline chat translation. Only stdin/stdout are used. No history on disk."""
from functools import lru_cache
import sys
import re

import ctranslate2
import sentencepiece
from lingua import Language, LanguageDetectorBuilder

languages = dict(pt=Language.PORTUGUESE, en=Language.ENGLISH, es=Language.SPANISH,
                 fr=Language.FRENCH, it=Language.ITALIAN, de=Language.GERMAN)
@lru_cache(maxsize=1)
def detector():
    return LanguageDetectorBuilder.from_languages(*languages.values()).build()


# The Portuguese model also uses European forms. Prefer Brazilian chat terms.
terms = {
    "onde estás": "onde você está", "o que estás a fazer": "o que você está fazendo",
    "como estás": "como você está", "estás pronto": "você está pronto",
    "estás pronta": "você está pronta", "queres": "você quer",
    "equipa": "equipe", "equipas": "equipes", "utilizador": "usuário",
    "ecrã": "tela", "ficheiro": "arquivo",
    "podes ajudar-me": "pode me ajudar", "pode ajudar-me": "pode me ajudar",
    "ajuda-me": "me ajuda", "podes": "você pode", "estou a tentar": "estou tentando",
    "estou a jogar": "estou jogando", "estou a procurar": "estou procurando",
    "estou a fazer": "estou fazendo", "estou a esperar": "estou esperando",
}
pt_pattern = re.compile(r"\b(" + "|".join(map(re.escape, terms)) + r")\b", re.I)


def brazilian(match):
    word = match.group()
    result = terms.get(word.lower(), word)
    return result.capitalize() if word[0].isupper() else result


@lru_cache(maxsize=2)
def engine(pair):
    tokenizer = sentencepiece.SentencePieceProcessor(model_file=pair + "/sentencepiece.model")
    model = ctranslate2.Translator(pair + "/model", device="cpu", compute_type="int8",
                                  inter_threads=1, intra_threads=1)
    return tokenizer, model


def translate(source, target, text):
    if target not in languages:
        raise ValueError()
    if source == "auto":
        detected = detector().detect_language_of(text)
        if detected is None:
            return text
        source = detected.iso_code_639_1.name.lower()
    if source not in languages:
        raise ValueError()
    if source == target:
        return text
    if "en" not in (source, target):
        text = translate(source, "en", text)
        source = "en"
    tokenizer, model = engine(source + "_" + target)
    tokens = tokenizer.encode(text, out_type=str)
    result = model.translate_batch([tokens], beam_size=2, max_decoding_length=256,
                                   repetition_penalty=1.05)[0]
    decoded = "".join(result.hypotheses[0]).replace("▁", " ").strip()
    return pt_pattern.sub(brazilian, decoded) if target == "pt" else decoded


for line in sys.stdin.buffer:
    try:
        source, target, text = line.decode("utf-8").strip().split("\t", 2)
        result = " ".join(translate(source, target, text).split())
        response = "=" + result if result else "!"
    except Exception:
        response = "!"
    sys.stdout.buffer.write((response + "\n").encode("utf-8"))

