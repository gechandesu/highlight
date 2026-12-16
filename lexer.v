module highlight

import io

// Scanner is a lightweight helper for writing custom lexers.
pub struct Scanner {
pub:
	src string
pub mut:
	pos int
}

// Scanner.new creates a Scanner positioned at the beginning of src.
pub fn Scanner.new(src string) Scanner {
	return Scanner{
		src: src
		pos: 0
	}
}

// eof returns true when the scanner has reached the end of input.
pub fn (s Scanner) eof() bool {
	return s.pos >= s.src.len
}

// peek returns the current byte or 0 if at EOF.
pub fn (s Scanner) peek() u8 {
	if s.pos >= s.src.len {
		return 0
	}
	return s.src[s.pos]
}

// peek_at returns the byte at pos + offset or 0 if out of bounds.
pub fn (s Scanner) peek_at(offset int) u8 {
	idx := s.pos + offset
	if idx < 0 || idx >= s.src.len {
		return 0
	}
	return s.src[idx]
}

// starts_with returns true if the remaining input starts with prefix.
pub fn (s Scanner) starts_with(prefix string) bool {
	if prefix == '' || s.pos + prefix.len > s.src.len {
		return false
	}
	for i in 0 .. prefix.len {
		if s.src[s.pos + i] != prefix[i] {
			return false
		}
	}
	return true
}

// starts_with_ci returns true if the remaining input starts with prefix (ASCII case-insensitive).
pub fn (s Scanner) starts_with_ci(prefix string) bool {
	if prefix == '' || s.pos + prefix.len > s.src.len {
		return false
	}
	for i in 0 .. prefix.len {
		a := to_lower_ascii(s.src[s.pos + i])
		b := to_lower_ascii(prefix[i])
		if a != b {
			return false
		}
	}
	return true
}

// read_line consumes characters up to (but not including) '\n'.
pub fn (mut s Scanner) read_line() string {
	start := s.pos
	for !s.eof() && s.src[s.pos] != `\n` {
		s.pos++
	}
	return s.src[start..s.pos]
}

// read_until consumes characters until delim is found (including delim).
pub fn (mut s Scanner) read_until(delim string) string {
	start := s.pos
	for !s.eof() {
		if s.starts_with(delim) {
			s.pos += delim.len
			break
		}
		s.pos++
	}
	return s.src[start..s.pos]
}

// read_quoted consumes a quoted string starting at the current quote byte, handling backslash escapes.
pub fn (mut s Scanner) read_quoted(quote u8, allow_escape bool) string {
	start := s.pos
	s.pos++ // skip opening quote
	for !s.eof() {
		ch := s.src[s.pos]
		if allow_escape && ch == `\\` && s.pos + 1 < s.src.len {
			s.pos += 2
			continue
		}
		s.pos++
		if ch == quote {
			break
		}
	}
	return s.src[start..s.pos]
}

// read_whitespace consumes contiguous whitespace characters.
pub fn (mut s Scanner) read_whitespace() string {
	start := s.pos
	for !s.eof() && is_space(s.src[s.pos]) {
		s.pos++
	}
	return s.src[start..s.pos]
}

// read_number consumes an integer, float, or hex/binary/octal literal.
pub fn (mut s Scanner) read_number() string {
	start := s.pos
	if s.src[s.pos] == `0` && s.pos + 1 < s.src.len {
		next := to_lower_ascii(s.src[s.pos + 1])
		if next == `x` || next == `b` || next == `o` {
			s.pos += 2
			for !s.eof() && (is_hex_digit(s.src[s.pos]) || s.src[s.pos] == `_`) {
				s.pos++
			}
			return s.src[start..s.pos]
		}
	}
	mut has_dot := false
	for !s.eof() {
		ch := s.src[s.pos]
		if is_digit(ch) || ch == `_` {
			s.pos++
		} else if ch == `.` && !has_dot && s.pos + 1 < s.src.len && is_digit(s.src[s.pos + 1]) {
			has_dot = true
			s.pos++
		} else if (ch == `e` || ch == `E`) && s.pos + 1 < s.src.len {
			s.pos++
			if !s.eof() && (s.src[s.pos] == `+` || s.src[s.pos] == `-`) {
				s.pos++
			}
		} else {
			break
		}
	}
	return s.src[start..s.pos]
}

// read_ident consumes an identifier starting with a letter or underscore.
pub fn (mut s Scanner) read_ident() string {
	start := s.pos
	for !s.eof() && is_ident_char(s.src[s.pos]) {
		s.pos++
	}
	return s.src[start..s.pos]
}

fn read_input(mut input io.Reader) string {
	data := io.read_all(reader: input) or { return '' }
	return data.bytestr()
}

fn is_space(ch u8) bool {
	return ch == ` ` || ch == `\t` || ch == `\n` || ch == `\r`
}

fn is_digit(ch u8) bool {
	return ch >= `0` && ch <= `9`
}

fn is_hex_digit(ch u8) bool {
	return is_digit(ch) || (ch >= `a` && ch <= `f`) || (ch >= `A` && ch <= `F`)
}

fn is_ident_start(ch u8) bool {
	return (ch >= `a` && ch <= `z`) || (ch >= `A` && ch <= `Z`) || ch == `_`
}

fn is_ident_char(ch u8) bool {
	return is_ident_start(ch) || is_digit(ch)
}

fn to_lower_ascii(ch u8) u8 {
	if ch >= `A` && ch <= `Z` {
		return ch + 32
	}
	return ch
}

fn is_operator_char(ch u8) bool {
	return ch in [`+`, `-`, `*`, `/`, `%`, `=`, `!`, `<`, `>`, `&`, `|`, `^`, `~`, `?`, `:`]
}

fn is_punct_char(ch u8) bool {
	return ch in [`(`, `)`, `[`, `]`, `{`, `}`, `,`, `;`, `.`]
}

// LexerRegistry manages built-in and user-registered lexers.
pub struct LexerRegistry {
mut:
	lexers []Lexer
}

// LexerRegistry.new creates a LexerRegistry pre-populated with all 15 built-in lexers.
pub fn LexerRegistry.new() LexerRegistry {
	mut reg := LexerRegistry{
		lexers: []Lexer{cap: 16}
	}
	for l in builtin_lexers() {
		reg.register(l)
	}
	return reg
}

// register adds a custom or built-in lexer to the registry.
pub fn (mut r LexerRegistry) register(lexer Lexer) {
	r.lexers << lexer
}

// get finds a lexer by its name or any of its aliases (case-insensitive).
pub fn (r LexerRegistry) get(name string) !Lexer {
	target := name.to_lower()
	// Search in reverse order so user-registered lexers can override built-ins.
	for i := r.lexers.len - 1; i >= 0; i-- {
		l := r.lexers[i]
		if l.name().to_lower() == target {
			return l
		}
		for alias in l.aliases() {
			if alias.to_lower() == target {
				return l
			}
		}
	}
	return error('highlight: unknown language "${name}"')
}

// list returns the canonical names of all registered lexers.
pub fn (r LexerRegistry) list() []string {
	mut names := []string{cap: r.lexers.len}
	for l in r.lexers {
		names << l.name()
	}
	return names
}

// PlainTextLexer emits the entire input as a single unhighlighted text token.
pub struct PlainTextLexer {}

// PlainTextLexer.new creates a PlainTextLexer.
pub fn PlainTextLexer.new() PlainTextLexer {
	return PlainTextLexer{}
}

// name returns the canonical name of PlainTextLexer.
pub fn (l PlainTextLexer) name() string {
	return 'PlainText'
}

// aliases returns the aliases of PlainTextLexer.
pub fn (l PlainTextLexer) aliases() []string {
	return ['text', 'txt', 'plain', 'plaintext']
}

// tokenize reads all input from r and returns it as a single text token.
pub fn (l PlainTextLexer) tokenize(mut input io.Reader) []Token {
	src := read_input(mut input)
	if src.len == 0 {
		return []Token{}
	}
	return [Token{
		typ:   .text
		value: src
	}]
}

// builtin_lexers returns all built-in language lexers.
pub fn builtin_lexers() []Lexer {
	return [
		Lexer(PlainTextLexer.new()),
		ShellLexer.new(),
		BatchfileLexer.new(),
		CLexer.new(),
		CPPLexer.new(),
		CSSLexer.new(),
		DiffLexer.new(),
		HTMLLexer.new(),
		INILexer.new(),
		JSONLexer.new(),
		MakefileLexer.new(),
		PythonLexer.new(),
		SQLLexer.new(),
		VLexer.new(),
		XMLLexer.new(),
		YAMLLexer.new(),
	]
}

// lexer_by_name returns a built-in lexer by language name or alias (case-insensitive).
pub fn lexer_by_name(name string) !Lexer {
	reg := LexerRegistry.new()
	return reg.get(name)
}

// list_lexers returns the names of all built-in lexers.
pub fn list_lexers() []string {
	reg := LexerRegistry.new()
	return reg.list()
}
