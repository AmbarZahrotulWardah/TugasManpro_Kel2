
import re
import unicodedata

def clean_text(text):
    # Case folding, normalisasi Unicode, cleaning tanda baca, dan spasi.
    if text is None:
        text = ""
    text = str(text)
    text = unicodedata.normalize("NFKC", text)
    text = text.casefold()
    text = re.sub(r"[^\w\s]", " ", text, flags=re.UNICODE)
    text = re.sub(r"_+", " ", text)
    text = re.sub(r"\s+", " ", text).strip()
    return text

def clean_texts(texts):
    return [clean_text(text) for text in texts]
