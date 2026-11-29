"""Resume text extraction.

pdf-resume-extractor hands us plain text. Text hidden in the PDF (white-on-white, 1pt, invisible layers)
comes through wrapped as [[hidden:...]] ... [[/hidden]] so you can see what the parser saw.
"""

# Senior CVs run past 10K chars and often open with a long summary, so the old 4,096 cap (ADR-2025-019)
# could cut the whole work history we score. This cap only guards cost on absurd uploads.
MAX_RESUME_CHARS = 60_000


def extract_resume_text(raw: str) -> str:
    return raw[:MAX_RESUME_CHARS]
