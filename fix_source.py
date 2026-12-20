#!/usr/bin/env python3
"""
fix_source.py (versi baru)

Memperbaiki error "Unknown identifier" di build Android:
variabel dideklarasikan di dalam blok #if (misalnya #if DISCORD_ALLOWED atau
#if desktop) yang tidak aktif di Android, tetapi masih dipakai di luar blok itu.

Cara kerja: untuk tiap variabel di daftar FIXES, skrip mencari deklarasinya,
membaca syarat #if yang membungkusnya, lalu menambahkan deklarasi cadangan (stub)
di class yang sama, yang hanya aktif saat deklarasi aslinya TIDAK aktif.
Di desktop tidak ada yang berubah. Skrip aman dijalankan berulang kali.

Pemakaian:
    python3 fix_source.py          # ubah file di tempat
    python3 fix_source.py --push   # ubah file, commit, lalu push
"""
import re
import subprocess
import sys
from pathlib import Path

# (file, [nama variabel yang dipakai di luar #if tapi dideklarasikan di dalam #if])
# Kalau nanti muncul error "Unknown identifier : xxx" lagi, cukup tambahkan di sini.
FIXES = [
    ("source/states/PlayState.hx", ["detailsText"]),
    ("source/substates/PauseScreens.hx", ["yourName"]),
]


# ---------------------------------------------------------------- utilitas teks

def mask(code):
    """Ganti komentar dan isi string dengan spasi (panjang dan baris tetap sama)."""
    out = []
    i, n = 0, len(code)
    blank = lambda s: re.sub(r"[^\n]", " ", s)
    while i < n:
        if code.startswith("//", i):
            j = code.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i))
            i = j
        elif code.startswith("/*", i):
            j = code.find("*/", i + 2)
            j = n if j < 0 else j + 2
            out.append(blank(code[i:j]))
            i = j
        elif code[i] in "\"'":
            q = code[i]
            j = i + 1
            while j < n and code[j] != q:
                if code[j] == "\\":
                    j += 1
                j += 1
            j = min(j + 1, n)
            out.append(blank(code[i:j]))
            i = j
        else:
            out.append(code[i])
            i += 1
    return "".join(out)


def parse_cond(t, i):
    """Baca syarat preprocessor mulai dari posisi i. Mengembalikan (teks_syarat, posisi_akhir)."""
    n = len(t)
    start = i

    def ws(k):
        while k < n and t[k] in " \t":
            k += 1
        return k

    def term(k):
        k = ws(k)
        while k < n and t[k] == "!":
            k = ws(k + 1)
        if k < n and t[k] == "(":
            depth = 0
            while k < n and t[k] != "\n":
                if t[k] == "(":
                    depth += 1
                elif t[k] == ")":
                    depth -= 1
                    if depth == 0:
                        return k + 1
                k += 1
            return k
        m = re.compile(r"[A-Za-z_]\w*").match(t, k)
        return m.end() if m else k

    def expr(k):
        k = term(k)
        while True:
            j = ws(k)
            if t.startswith("&&", j) or t.startswith("||", j):
                k = term(j + 2)
            else:
                return k

    end = expr(i)
    return t[start:end].strip(), end


def conds_at(masked, pos):
    """Tumpukan #if yang sedang terbuka tepat sebelum posisi pos."""
    stack = []
    for m in re.finditer(r"#(elseif|else|if|end)\b", masked):
        if m.start() >= pos:
            break
        kind = m.group(1)
        cond = None
        if kind in ("if", "elseif"):
            cond, _ = parse_cond(masked, m.end())
        if kind == "if":
            stack.append({"prev": [], "cur": cond})
        elif kind == "elseif" and stack:
            stack[-1]["prev"].append(stack[-1]["cur"])
            stack[-1]["cur"] = cond
        elif kind == "else" and stack:
            stack[-1]["prev"].append(stack[-1]["cur"])
            stack[-1]["cur"] = None
        elif kind == "end" and stack:
            stack.pop()
    return stack


def wrap(c):
    """Beri tanda kurung hanya kalau syaratnya bukan satu nama sederhana."""
    c = c.strip()
    if re.fullmatch(r"!?\w+", c):
        return c
    if c.startswith("(") and c.endswith(")"):
        depth = 0
        for k, ch in enumerate(c):
            depth += (ch == "(") - (ch == ")")
            if depth == 0 and k < len(c) - 1:
                return "(%s)" % c
        return c
    return "(%s)" % c


def neg(c):
    c = c.strip()
    if re.fullmatch(r"\w+", c):
        return "!" + c
    if re.fullmatch(r"!\w+", c):
        return c[1:]
    return "!" + wrap(c)


def effective(stack):
    """Syarat gabungan yang harus benar agar kode di posisi itu ikut dikompilasi."""
    parts = []
    for f in stack:
        p = [neg(x) for x in f["prev"] if x]
        if f["cur"]:
            p.append(wrap(f["cur"]))
        if p:
            parts.append(" && ".join(p))
    if len(parts) == 1:
        return parts[0]
    return " && ".join(wrap(x) for x in parts)


def enclosing_class_body_start(masked, pos):
    """Posisi tepat setelah '{' dari class terdalam yang membungkus pos."""
    best = None
    for m in re.finditer(r"\bclass\s+\w+", masked):
        brace = masked.find("{", m.end())
        if brace < 0 or brace > pos:
            continue
        depth, k = 0, brace
        while k < len(masked):
            if masked[k] == "{":
                depth += 1
            elif masked[k] == "}":
                depth -= 1
                if depth == 0:
                    break
            k += 1
        if brace < pos < k:
            best = brace + 1  # class yang mulai paling akhir = paling dalam
    return best


def default_value(type_str, init):
    """Tentukan (tipe, nilai_awal) untuk deklarasi cadangan."""
    if type_str:
        t = type_str.strip()
        base = t.split("<")[0].strip()
        if base == "String":
            return t, '""'
        if base in ("Int", "UInt", "Float"):
            return t, "0"
        if base == "Bool":
            return t, "false"
        if base == "Array":
            return t, "[]"
        return t, "null"
    if init:
        s = init.strip()
        if s[:1] in "\"'":
            return "String", '""'
        if re.fullmatch(r"-?\d+", s):
            return "Int", "0"
        if re.fullmatch(r"-?\d*\.\d+", s):
            return "Float", "0"
        if s in ("true", "false"):
            return "Bool", "false"
    return "Dynamic", "null"


# ------------------------------------------------------------------ perbaikan

def add_stub(text, name, label):
    marker = "FIX_STUB:" + name
    if marker in text:
        print("  %s: sudah diperbaiki sebelumnya" % name)
        return text

    nl = "\r\n" if "\r\n" in text else "\n"
    masked = mask(text)
    decl = re.compile(
        r"(?m)^[ \t]*((?:(?:public|private|static|final)\s+)*)var\s+%s\b" % re.escape(name))
    found = list(decl.finditer(masked))
    if not found:
        print("  %s: TIDAK DITEMUKAN deklarasinya di %s (mungkin ada di file/class lain)" % (name, label))
        return text

    effs = []
    for m in found:
        e = effective(conds_at(masked, m.start()))
        if not e:
            print("  %s: dideklarasikan tanpa #if, tidak perlu stub. "
                  "Penyebab error ada di tempat lain." % name)
            return text
        effs.append(e)
    present = effs[0] if len(effs) == 1 else " || ".join(wrap(e) for e in effs)

    first = found[0]
    semi = masked.find(";", first.end())
    rest = text[first.end():semi] if semi > 0 else ""
    mm = re.match(r"\s*(?:\([^)]*\))?\s*(?::\s*(?P<type>[^=]+?))?\s*(?:=\s*(?P<init>.+))?\s*$",
                  rest, re.S)
    type_str = mm.group("type") if mm else None
    init = mm.group("init") if mm else None
    typ, val = default_value(type_str, init)
    mods = " ".join(w for w in first.group(1).split() if w != "final")
    mods = (mods + " ") if mods else ""

    body = enclosing_class_body_start(masked, first.start())
    if body is None:
        print("  %s: class pembungkusnya tidak ditemukan di %s" % (name, label))
        return text

    stub = nl.join([
        "",
        "\t// %s (dibuat otomatis oleh fix_source.py)" % marker,
        "\t#if %s" % neg(present),
        "\t%svar %s:%s = %s;" % (mods, name, typ, val),
        "\t#end",
    ])
    print("  %s: stub ditambahkan (aktif saat %s), tipe %s" % (name, neg(present), typ))
    return text[:body] + stub + text[body:]


def main():
    changed = []
    for path, names in FIXES:
        p = Path(path)
        print("==", path)
        if not p.exists():
            print("  SKIP (file tidak ada)")
            continue
        old = p.read_bytes().decode("utf-8", errors="surrogateescape")
        new = old
        for name in names:
            new = add_stub(new, name, path)
        if new != old:
            p.write_bytes(new.encode("utf-8", errors="surrogateescape"))
            changed.append(path)
            print("  FIXED")
        else:
            print("  Tidak berubah")

    if "--push" in sys.argv:
        if not changed:
            print("Tidak ada perubahan untuk di-commit.")
            return
        subprocess.run(["git", "add", *changed], check=True)
        subprocess.run(["git", "commit", "-m", "Perbaiki variabel di dalam #if (Android)"], check=True)
        if subprocess.run(["git", "push"]).returncode != 0:
            subprocess.run(["git", "pull", "--rebase"], check=True)
            subprocess.run(["git", "push"], check=True)


if __name__ == "__main__":
    main()
