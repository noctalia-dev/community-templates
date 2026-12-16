#!/usr/bin/env python3
"""Set micro's colorscheme to noctalia in settings.json.

Micro parses settings.json as JSON5, so comments are valid. The file is
validated with micro's own JSON5 grammar and rewritten atomically: only the
top-level colorscheme value changes, or the key is inserted into the root
object; comments and formatting are kept. Unsafe files are left untouched and
the hook exits non-zero.
"""

import os
import stat
import sys
import tempfile

SPACE = " \t\r\n\f"
TOP_SPACE = " \t\r\n"
HEX = set("0123456789abcdefABCDEF")
SIMPLE_ESCAPES = {
    '"': '"', "'": "'", "\\": "\\", "/": "/", "b": "\b", "f": "\f",
    "n": "\n", "r": "\r", "t": "\t",
}
MINIMAL = b'{"colorscheme": "noctalia"}\n'


class ScanError(Exception):
    pass


class Scanner:
    def __init__(self, text):
        self.text = text
        self.pos = 0
        self.n = len(text)

    def error(self, message, pos=None):
        p = self.pos if pos is None else pos
        line = self.text.count("\n", 0, p) + 1
        col = p - (self.text.rfind("\n", 0, p) + 1) + 1
        raise ScanError(f"{message} at line {line}, column {col}")

    def skip_trivia(self, spaces=SPACE):
        while self.pos < self.n:
            ch = self.text[self.pos]
            if ch in spaces:
                self.pos += 1
                continue
            if self.text.startswith("//", self.pos):
                self.pos += 2
                while self.pos < self.n:
                    ch = self.text[self.pos]
                    if ch == "\n":
                        self.pos += 1
                        break
                    if ch == "\r":
                        self.pos += 1
                        if self.pos < self.n and self.text[self.pos] == "\n":
                            self.pos += 1
                        break
                    self.pos += 1
                continue
            if self.text.startswith("/*", self.pos):
                self.skip_block_comment()
                continue
            return

    def skip_block_comment(self):
        start = self.pos
        self.pos += 2
        # Mirror micro's stateMaybeEndBlockComment: after any '*', the next '/' ends it.
        seen_star = False
        while self.pos < self.n:
            ch = self.text[self.pos]
            if ch == "*":
                seen_star = True
            elif ch == "/" and seen_star:
                self.pos += 1
                return
            self.pos += 1
        self.error("unterminated block comment", start)

    def scan_string(self):
        start = self.pos
        quote = self.text[self.pos]
        self.pos += 1
        while self.pos < self.n:
            ch = self.text[self.pos]
            if ch == quote:
                self.pos += 1
                return start, self.pos
            if ch == "\\":
                self.pos += 1
                if self.pos >= self.n:
                    self.error("unterminated string", start)
                esc = self.text[self.pos]
                if esc in "bfnrt\\/\"'":
                    self.pos += 1
                elif esc in "xu":
                    digits = 4 if esc == "u" else 2
                    self.pos += 1
                    for _ in range(digits):
                        if self.pos >= self.n or self.text[self.pos] not in HEX:
                            self.error(f"invalid \\{esc} escape in string")
                        self.pos += 1
                elif esc == "\n":
                    self.pos += 1
                elif esc == "\r":
                    self.pos += 1
                    if self.pos < self.n and self.text[self.pos] == "\n":
                        self.pos += 1
                else:
                    self.error(f"invalid escape '\\{esc}' in string")
            elif ord(ch) < 0x20:
                self.error("control character in string")
            else:
                self.pos += 1
        self.error("unterminated string", start)

    def decode_string(self, start, end):
        body = self.text[start + 1:end - 1]
        out = []
        i = 0
        while i < len(body):
            ch = body[i]
            if ch != "\\":
                out.append(ch)
                i += 1
                continue
            i += 1
            esc = body[i]
            i += 1
            if esc in SIMPLE_ESCAPES:
                out.append(SIMPLE_ESCAPES[esc])
            elif esc in "\r\n":
                if esc == "\r" and i < len(body) and body[i] == "\n":
                    i += 1
            elif esc == "x":
                out.append(chr(int(body[i:i + 2], 16)))
                i += 2
            elif esc == "u":
                code = int(body[i:i + 4], 16)
                i += 4
                if (0xD800 <= code <= 0xDBFF and i + 6 <= len(body)
                        and body.startswith("\\u", i) and set(body[i + 2:i + 6]) <= HEX):
                    low = int(body[i + 2:i + 6], 16)
                    if 0xDC00 <= low <= 0xDFFF:
                        code = 0x10000 + ((code - 0xD800) << 10) + (low - 0xDC00)
                        i += 6
                out.append(chr(code))
        return "".join(out)

    def expect_literal(self, word, pos):
        if not self.text.startswith(word, pos):
            self.error(f"invalid literal, expected {word!r}", pos)
        self.pos = pos + len(word)

    def scan_exponent(self):
        if self.pos < self.n and self.text[self.pos] in "+-":
            self.pos += 1
        if self.pos >= self.n or not ("0" <= self.text[self.pos] <= "9"):
            self.error("in exponent of numeric literal")
        while self.pos < self.n and "0" <= self.text[self.pos] <= "9":
            self.pos += 1

    def scan_dot(self, has_digit):
        if self.pos < self.n and "0" <= self.text[self.pos] <= "9":
            while self.pos < self.n and "0" <= self.text[self.pos] <= "9":
                self.pos += 1
            if self.pos < self.n and self.text[self.pos] in "eE":
                self.pos += 1
                self.scan_exponent()
            return
        if self.pos < self.n and self.text[self.pos] in "eE":
            if not has_digit:
                self.error("invalid number literal")
            self.pos += 1
            self.scan_exponent()
            return
        if not has_digit:
            self.error("invalid number literal")

    def scan_first0(self):
        if self.pos >= self.n:
            return
        ch = self.text[self.pos]
        if ch == ".":
            self.pos += 1
            self.scan_dot(has_digit=True)
        elif ch in "eE":
            self.pos += 1
            self.scan_exponent()
        elif ch in "xX":
            self.pos += 1
            if self.pos >= self.n or self.text[self.pos] not in HEX:
                self.error("in hex number")
            while self.pos < self.n and self.text[self.pos] in HEX:
                self.pos += 1

    def scan_one(self):
        while self.pos < self.n and "0" <= self.text[self.pos] <= "9":
            self.pos += 1
        if self.pos >= self.n:
            return
        ch = self.text[self.pos]
        if ch == ".":
            self.pos += 1
            self.scan_dot(has_digit=True)
        elif ch in "eE":
            self.pos += 1
            self.scan_exponent()

    def scan_sign(self):
        self.pos += 1
        if self.pos >= self.n:
            self.error("in numeric literal")
        ch = self.text[self.pos]
        if ch == "I":
            self.expect_literal("Infinity", self.pos)
        elif ch == "0":
            self.pos += 1
            self.scan_first0()
        elif "1" <= ch <= "9":
            self.pos += 1
            self.scan_one()
        elif ch == ".":
            self.pos += 1
            self.scan_dot(has_digit=False)
        else:
            self.error("in numeric literal")

    def scan_primitive(self):
        ch = self.text[self.pos]
        if ch == "t":
            self.expect_literal("true", self.pos)
        elif ch == "f":
            self.expect_literal("false", self.pos)
        elif ch == "n":
            self.expect_literal("null", self.pos)
        elif ch == "I":
            self.expect_literal("Infinity", self.pos)
        elif ch == "N":
            self.expect_literal("NaN", self.pos)
        elif ch in "+-":
            self.scan_sign()
        elif ch == ".":
            self.pos += 1
            self.scan_dot(has_digit=False)
        elif ch == "0":
            self.pos += 1
            self.scan_first0()
        elif "1" <= ch <= "9":
            self.pos += 1
            self.scan_one()
        else:
            self.error("looking for beginning of value")

    def parse_key(self):
        ch = self.text[self.pos]
        if ch in "\"'":
            start, end = self.scan_string()
            return self.decode_string(start, end)
        if ch == "_" or ch == "$" or ("a" <= ch <= "z") or ("A" <= ch <= "Z"):
            start = self.pos
            self.pos += 1
            while self.pos < self.n:
                ch = self.text[self.pos]
                if (ch == "_" or ch == "$" or ("a" <= ch <= "z")
                        or ("A" <= ch <= "Z") or ("0" <= ch <= "9")):
                    self.pos += 1
                else:
                    break
            if self.pos < self.n and self.text[self.pos] != ":" and self.text[self.pos] not in SPACE:
                self.error("invalid character in unquoted key")
            return self.text[start:self.pos]
        self.error("expected object key")

    def parse_value(self):
        self.skip_trivia()
        if self.pos >= self.n:
            self.error("expected value")
        start = self.pos
        ch = self.text[self.pos]
        if ch == "{":
            self.parse_object(collect=False)
        elif ch == "[":
            self.parse_array()
        elif ch in "\"'":
            self.scan_string()
        else:
            self.scan_primitive()
        return start, self.pos

    def parse_object(self, collect=False):
        open_pos = self.pos
        self.pos += 1
        props = []
        while True:
            self.skip_trivia()
            if self.pos >= self.n:
                self.error("unterminated object", open_pos)
            if self.text[self.pos] == "}":
                close_pos = self.pos
                self.pos += 1
                return open_pos, close_pos, props
            key = self.parse_key()
            self.skip_trivia()
            if self.pos >= self.n or self.text[self.pos] != ":":
                self.error("expected ':' after key")
            self.pos += 1
            start, end = self.parse_value()
            if collect:
                props.append((key, start, end))
            self.skip_trivia()
            if self.pos >= self.n:
                self.error("unterminated object", open_pos)
            ch = self.text[self.pos]
            if ch == ",":
                self.pos += 1
                continue
            if ch == "}":
                close_pos = self.pos
                self.pos += 1
                return open_pos, close_pos, props
            self.error("expected ',' or '}'")

    def parse_array(self):
        open_pos = self.pos
        self.pos += 1
        while True:
            self.skip_trivia()
            if self.pos >= self.n:
                self.error("unterminated array", open_pos)
            if self.text[self.pos] == "]":
                self.pos += 1
                return
            self.parse_value()
            self.skip_trivia()
            if self.pos >= self.n:
                self.error("unterminated array", open_pos)
            ch = self.text[self.pos]
            if ch == ",":
                self.pos += 1
                continue
            if ch == "]":
                self.pos += 1
                return
            self.error("expected ',' or ']'")


def update_settings(text):
    scanner = Scanner(text)
    scanner.skip_trivia()
    if scanner.pos >= scanner.n:
        scanner.error("root value must be an object")
    if text[scanner.pos] != "{":
        scanner.error("root value must be an object")
    open_pos, close_pos, props = scanner.parse_object(collect=True)
    scanner.skip_trivia(TOP_SPACE)
    if scanner.pos != scanner.n:
        scanner.error("unexpected trailing content after root object")

    replacements = [(start, end) for key, start, end in props if key == "colorscheme"]
    if replacements:
        parts = []
        cursor = 0
        for start, end in replacements:
            parts.append(text[cursor:start])
            parts.append('"noctalia"')
            cursor = end
        parts.append(text[cursor:])
        return "".join(parts)

    multiline = "\n" in text[open_pos:close_pos + 1]
    next_char = text[open_pos + 1] if open_pos + 1 < scanner.n else ""
    if not props:
        insert = '\n  "colorscheme": "noctalia"' if multiline else '"colorscheme": "noctalia"'
    else:
        insert = '\n  "colorscheme": "noctalia",' if multiline else '"colorscheme": "noctalia",'
        if not multiline and next_char and next_char not in SPACE:
            insert += " "
    return text[:open_pos + 1] + insert + text[open_pos + 1:]


def current_umask():
    mask = os.umask(0)
    os.umask(mask)
    return mask


def atomic_write(path, data, mode):
    target = os.path.realpath(path)
    directory = os.path.dirname(target) or "."
    fd, tmp = tempfile.mkstemp(prefix=".settings.json.", dir=directory)
    try:
        with os.fdopen(fd, "wb") as handle:
            handle.write(data)
            handle.flush()
            os.fsync(handle.fileno())
        os.chmod(tmp, mode)
        os.replace(tmp, target)
        tmp = None
        try:
            # Best-effort directory fsync so the rename survives a crash.
            dir_fd = os.open(directory, os.O_RDONLY)
        except OSError:
            dir_fd = None
        if dir_fd is not None:
            try:
                os.fsync(dir_fd)
            except OSError:
                pass
            finally:
                os.close(dir_fd)
    finally:
        if tmp is not None:
            try:
                os.unlink(tmp)
            except OSError:
                pass


def main():
    if len(sys.argv) > 2:
        print("Error: expected at most one settings path", file=sys.stderr)
        return 2
    if len(sys.argv) == 2:
        path = sys.argv[1]
    else:
        config_home = os.environ.get("XDG_CONFIG_HOME") or os.path.join(os.path.expanduser("~"), ".config")
        path = os.path.join(config_home, "micro", "settings.json")

    target = os.path.realpath(path)
    try:
        os.makedirs(os.path.dirname(target) or ".", exist_ok=True)
        with open(path, "rb") as fh:
            data = fh.read()
    except FileNotFoundError:
        data = b""
    except OSError as exc:
        print(f"Error: cannot read {path}: {exc}", file=sys.stderr)
        return 1

    if not data:
        try:
            mode = stat.S_IMODE(os.stat(path).st_mode)
        except FileNotFoundError:
            mode = 0o666 & ~current_umask()
        except OSError as exc:
            print(f"Error: cannot write {path}: {exc}", file=sys.stderr)
            return 1
        try:
            atomic_write(path, MINIMAL, mode)
        except OSError as exc:
            print(f"Error: cannot write {path}: {exc}", file=sys.stderr)
            return 1
        return 0

    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError as exc:
        print(f"Error: cannot read {path}: {exc}", file=sys.stderr)
        return 1
    try:
        result = update_settings(text)
    except ScanError as exc:
        print(f"Error: {path}: {exc}; leaving it unchanged", file=sys.stderr)
        return 1
    encoded = result.encode("utf-8")
    if encoded != data:
        try:
            mode = stat.S_IMODE(os.stat(path).st_mode)
        except OSError as exc:
            print(f"Error: cannot write {path}: {exc}", file=sys.stderr)
            return 1
        try:
            atomic_write(path, encoded, mode)
        except OSError as exc:
            print(f"Error: cannot write {path}: {exc}", file=sys.stderr)
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
