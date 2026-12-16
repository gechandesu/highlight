module highlight

import io

// --- HTML & XML Lexers ---

pub struct MarkupLexer {
	is_xml bool
}

// name returns the canonical name of MarkupLexer ("HTML" or "XML").
pub fn (l MarkupLexer) name() string {
	return if l.is_xml { 'XML' } else { 'HTML' }
}

// aliases returns the language aliases of MarkupLexer.
pub fn (l MarkupLexer) aliases() []string {
	return if l.is_xml { ['xml', 'xsl', 'svg'] } else { ['html', 'htm', 'xhtml'] }
}

// tokenize reads markup from input and produces a slice of tokens.
pub fn (l MarkupLexer) tokenize(mut input io.Reader) []Token {
	src := read_input(mut input)
	mut tokens := []Token{}
	mut sc := Scanner.new(src)

	for !sc.eof() {
		if sc.starts_with('<!--') {
			sc.pos += 4
			body := sc.read_until('-->')
			tokens << Token{
				typ:   .comment
				value: '<!--' + body
			}
			continue
		}
		if sc.starts_with('<!') || sc.starts_with('<?') {
			tokens << Token{
				typ:   .comment_preproc
				value: sc.read_until('>')
			}
			continue
		}
		if sc.peek() == `<` {
			// Opening '<' or '</'
			start := sc.pos
			sc.pos++
			if !sc.eof() && sc.peek() == `/` {
				sc.pos++
			}
			tokens << Token{
				typ:   .punctuation
				value: sc.src[start..sc.pos]
			}
			// Tag name
			tstart := sc.pos
			for !sc.eof() && (is_ident_char(sc.peek()) || sc.peek() == `-` || sc.peek() == `:`) {
				sc.pos++
			}
			if sc.pos > tstart {
				tokens << Token{
					typ:   .name_tag
					value: sc.src[tstart..sc.pos]
				}
			}
			// Attributes until '>'
			for !sc.eof() {
				ch := sc.peek()
				if is_space(ch) {
					tokens << Token{
						typ:   .whitespace
						value: sc.read_whitespace()
					}
				} else if ch == `>` {
					sc.pos++
					tokens << Token{
						typ:   .punctuation
						value: '>'
					}
					break
				} else if sc.starts_with('/>') {
					sc.pos += 2
					tokens << Token{
						typ:   .punctuation
						value: '/>'
					}
					break
				} else if ch == `=` {
					sc.pos++
					tokens << Token{
						typ:   .operator
						value: '='
					}
				} else if ch == `"` || ch == `'` {
					tokens << Token{
						typ:   .literal_string
						value: sc.read_quoted(ch, false)
					}
				} else {
					astart := sc.pos
					for !sc.eof() && !is_space(sc.peek()) && sc.peek() != `=` && sc.peek() != `>`
						&& sc.peek() != `/` {
						sc.pos++
					}
					if sc.pos > astart {
						tokens << Token{
							typ:   .name_attribute
							value: sc.src[astart..sc.pos]
						}
					} else {
						sc.pos++
						tokens << Token{
							typ:   .text
							value: ch.ascii_str()
						}
					}
				}
			}
			continue
		}

		// Plain text between tags
		start := sc.pos
		for !sc.eof() && sc.peek() != `<` {
			sc.pos++
		}
		tokens << Token{
			typ:   .text
			value: sc.src[start..sc.pos]
		}
	}

	return tokens
}

pub struct HTMLLexer {
	MarkupLexer
}

// HTMLLexer.new creates a lexer for HTML.
pub fn HTMLLexer.new() HTMLLexer {
	return HTMLLexer{
		MarkupLexer: MarkupLexer{
			is_xml: false
		}
	}
}

pub struct XMLLexer {
	MarkupLexer
}

// XMLLexer.new creates a lexer for XML.
pub fn XMLLexer.new() XMLLexer {
	return XMLLexer{
		MarkupLexer: MarkupLexer{
			is_xml: true
		}
	}
}

// --- CSS Lexer ---

pub struct CSSLexer {}

// CSSLexer.new creates a lexer for CSS.
pub fn CSSLexer.new() CSSLexer {
	return CSSLexer{}
}

// name returns the canonical name of CSSLexer.
pub fn (l CSSLexer) name() string {
	return 'CSS'
}

// aliases returns the aliases of CSSLexer.
pub fn (l CSSLexer) aliases() []string {
	return ['css']
}

// tokenize reads CSS from input and produces a slice of tokens.
pub fn (l CSSLexer) tokenize(mut input io.Reader) []Token {
	src := read_input(mut input)
	mut tokens := []Token{}
	mut sc := Scanner.new(src)
	mut in_block := false

	for !sc.eof() {
		ch := sc.peek()
		if is_space(ch) {
			tokens << Token{
				typ:   .whitespace
				value: sc.read_whitespace()
			}
		} else if sc.starts_with('/*') {
			sc.pos += 2
			tokens << Token{
				typ:   .comment
				value: '/*' + sc.read_until('*/')
			}
		} else if ch == `{` {
			in_block = true
			sc.pos++
			tokens << Token{
				typ:   .punctuation
				value: '{'
			}
		} else if ch == `}` {
			in_block = false
			sc.pos++
			tokens << Token{
				typ:   .punctuation
				value: '}'
			}
		} else if ch == `"` || ch == `'` {
			tokens << Token{
				typ:   .literal_string
				value: sc.read_quoted(ch, true)
			}
		} else if ch == `#` && in_block {
			// Hex color literal
			start := sc.pos
			sc.pos++
			for !sc.eof() && is_hex_digit(sc.peek()) {
				sc.pos++
			}
			tokens << Token{
				typ:   .literal_number
				value: sc.src[start..sc.pos]
			}
		} else if is_digit(ch) {
			start := sc.pos
			sc.read_number()
			// Optional unit (px, em, %, rem, vh, etc.)
			for !sc.eof() && (is_ident_start(sc.peek()) || sc.peek() == `%`) {
				sc.pos++
			}
			tokens << Token{
				typ:   .literal_number
				value: sc.src[start..sc.pos]
			}
		} else if ch == `@` {
			start := sc.pos
			sc.pos++
			for !sc.eof() && (is_ident_char(sc.peek()) || sc.peek() == `-`) {
				sc.pos++
			}
			tokens << Token{
				typ:   .keyword
				value: sc.src[start..sc.pos]
			}
		} else if !in_block && (ch == `.` || ch == `#`) {
			start := sc.pos
			sc.pos++
			for !sc.eof() && (is_ident_char(sc.peek()) || sc.peek() == `-`) {
				sc.pos++
			}
			tokens << Token{
				typ:   .name_class
				value: sc.src[start..sc.pos]
			}
		} else if is_ident_start(ch) || ch == `-` {
			start := sc.pos
			for !sc.eof() && (is_ident_char(sc.peek()) || sc.peek() == `-`) {
				sc.pos++
			}
			word := sc.src[start..sc.pos]
			typ := if !in_block {
				TokenType.name_tag
			} else if !sc.eof() && sc.peek() == `:` {
				TokenType.name_attribute
			} else {
				TokenType.keyword
			}
			tokens << Token{
				typ:   typ
				value: word
			}
		} else if ch == `:` || ch == `;` || ch == `,` || ch == `(` || ch == `)` {
			sc.pos++
			tokens << Token{
				typ:   .punctuation
				value: ch.ascii_str()
			}
		} else {
			sc.pos++
			tokens << Token{
				typ:   .text
				value: ch.ascii_str()
			}
		}
	}

	return tokens
}

// --- JSON Lexer ---

pub struct JSONLexer {}

// JSONLexer.new creates a lexer for JSON.
pub fn JSONLexer.new() JSONLexer {
	return JSONLexer{}
}

// name returns the canonical name of JSONLexer.
pub fn (l JSONLexer) name() string {
	return 'JSON'
}

// aliases returns the aliases of JSONLexer.
pub fn (l JSONLexer) aliases() []string {
	return ['json']
}

// tokenize reads JSON from input and produces a slice of tokens.
pub fn (l JSONLexer) tokenize(mut input io.Reader) []Token {
	src := read_input(mut input)
	mut tokens := []Token{}
	mut sc := Scanner.new(src)

	for !sc.eof() {
		ch := sc.peek()
		if is_space(ch) {
			tokens << Token{
				typ:   .whitespace
				value: sc.read_whitespace()
			}
		} else if ch == `"` {
			val := sc.read_quoted(`"`, true)
			// Check if followed by ':' (object key)
			mut look := sc.pos
			for look < sc.src.len && is_space(sc.src[look]) {
				look++
			}
			typ := if look < sc.src.len && sc.src[look] == `:` {
				TokenType.name_tag
			} else {
				TokenType.literal_string
			}
			tokens << Token{
				typ:   typ
				value: val
			}
		} else if is_digit(ch) || (ch == `-` && is_digit(sc.peek_at(1))) {
			start := sc.pos
			if ch == `-` {
				sc.pos++
			}
			sc.read_number()
			tokens << Token{
				typ:   .literal_number
				value: sc.src[start..sc.pos]
			}
		} else if is_ident_start(ch) {
			word := sc.read_ident()
			typ := if word in ['true', 'false', 'null'] {
				TokenType.keyword_constant
			} else {
				TokenType.error
			}
			tokens << Token{
				typ:   typ
				value: word
			}
		} else if ch in [`{`, `}`, `[`, `]`, `:`, `,`] {
			sc.pos++
			tokens << Token{
				typ:   .punctuation
				value: ch.ascii_str()
			}
		} else {
			sc.pos++
			tokens << Token{
				typ:   .error
				value: ch.ascii_str()
			}
		}
	}

	return tokens
}

// --- YAML Lexer ---

pub struct YAMLLexer {}

// YAMLLexer.new creates a lexer for YAML.
pub fn YAMLLexer.new() YAMLLexer {
	return YAMLLexer{}
}

// name returns the canonical name of YAMLLexer.
pub fn (l YAMLLexer) name() string {
	return 'YAML'
}

// aliases returns the aliases of YAMLLexer.
pub fn (l YAMLLexer) aliases() []string {
	return ['yaml', 'yml']
}

// tokenize reads YAML from input and produces a slice of tokens.
pub fn (l YAMLLexer) tokenize(mut input io.Reader) []Token {
	src := read_input(mut input)
	mut tokens := []Token{}
	mut sc := Scanner.new(src)

	for !sc.eof() {
		ch := sc.peek()
		if is_space(ch) {
			tokens << Token{
				typ:   .whitespace
				value: sc.read_whitespace()
			}
		} else if ch == `#` {
			tokens << Token{
				typ:   .comment
				value: sc.read_line()
			}
		} else if sc.starts_with('---') || sc.starts_with('...') {
			tokens << Token{
				typ:   .comment_preproc
				value: sc.src[sc.pos..sc.pos + 3]
			}
			sc.pos += 3
		} else if ch == `"` || ch == `'` {
			tokens << Token{
				typ:   .literal_string
				value: sc.read_quoted(ch, ch == `"`)
			}
		} else if ch == `-` && (sc.peek_at(1) == ` ` || sc.peek_at(1) == `\n`) {
			sc.pos++
			tokens << Token{
				typ:   .punctuation
				value: '-'
			}
		} else if is_digit(ch) {
			tokens << Token{
				typ:   .literal_number
				value: sc.read_number()
			}
		} else if is_ident_start(ch) {
			start := sc.pos
			for !sc.eof()
				&& (is_ident_char(sc.peek()) || sc.peek() == `-` || sc.peek() == `.`) {
				sc.pos++
			}
			word := sc.src[start..sc.pos]
			typ := if !sc.eof() && sc.peek() == `:` {
				TokenType.name_tag
			} else if word in ['true', 'false', 'null', 'yes', 'no', 'on', 'off'] {
				TokenType.keyword_constant
			} else {
				TokenType.literal_string
			}
			tokens << Token{
				typ:   typ
				value: word
			}
		} else if ch in [`:`, `[`, `]`, `{`, `}`, `,`] {
			sc.pos++
			tokens << Token{
				typ:   .punctuation
				value: ch.ascii_str()
			}
		} else {
			sc.pos++
			tokens << Token{
				typ:   .text
				value: ch.ascii_str()
			}
		}
	}

	return tokens
}

// --- INI Config File Lexer ---

pub struct INILexer {}

// INILexer.new creates a lexer for INI configuration files.
pub fn INILexer.new() INILexer {
	return INILexer{}
}

// name returns the canonical name of INILexer.
pub fn (l INILexer) name() string {
	return 'INI'
}

// aliases returns the aliases of INILexer.
pub fn (l INILexer) aliases() []string {
	return ['ini', 'cfg', 'conf', 'dosini']
}

// tokenize reads INI configuration text from input and produces a slice of tokens.
pub fn (l INILexer) tokenize(mut input io.Reader) []Token {
	src := read_input(mut input)
	mut tokens := []Token{}
	mut sc := Scanner.new(src)

	for !sc.eof() {
		ch := sc.peek()
		if is_space(ch) {
			tokens << Token{
				typ:   .whitespace
				value: sc.read_whitespace()
			}
		} else if ch == `;` || ch == `#` {
			tokens << Token{
				typ:   .comment
				value: sc.read_line()
			}
		} else if ch == `[` {
			tokens << Token{
				typ:   .keyword
				value: sc.read_until(']')
			}
		} else {
			// Key = Value line
			start := sc.pos
			for !sc.eof() && sc.peek() != `=` && sc.peek() != `:` && sc.peek() != `\n` {
				sc.pos++
			}
			if !sc.eof() && (sc.peek() == `=` || sc.peek() == `:`) {
				tokens << Token{
					typ:   .name_attribute
					value: sc.src[start..sc.pos]
				}
				sep := sc.peek().ascii_str()
				sc.pos++
				tokens << Token{
					typ:   .operator
					value: sep
				}
				val := sc.read_line()
				if val.len > 0 {
					tokens << Token{
						typ:   .literal_string
						value: val
					}
				}
			} else {
				tokens << Token{
					typ:   .text
					value: sc.src[start..sc.pos]
				}
			}
		}
	}

	return tokens
}

// --- Makefile Lexer ---

pub struct MakefileLexer {}

// MakefileLexer.new creates a lexer for Makefiles.
pub fn MakefileLexer.new() MakefileLexer {
	return MakefileLexer{}
}

// name returns the canonical name of MakefileLexer.
pub fn (l MakefileLexer) name() string {
	return 'Makefile'
}

// aliases returns the aliases of MakefileLexer.
pub fn (l MakefileLexer) aliases() []string {
	return ['makefile', 'make', 'mk']
}

// tokenize reads a Makefile from input and produces a slice of tokens.
pub fn (l MakefileLexer) tokenize(mut input io.Reader) []Token {
	src := read_input(mut input)
	mut tokens := []Token{}
	mut sc := Scanner.new(src)

	for !sc.eof() {
		ch := sc.peek()
		if is_space(ch) {
			tokens << Token{
				typ:   .whitespace
				value: sc.read_whitespace()
			}
		} else if ch == `#` {
			tokens << Token{
				typ:   .comment
				value: sc.read_line()
			}
		} else if ch == `$` {
			start := sc.pos
			sc.pos++
			if !sc.eof() && (sc.peek() == `(` || sc.peek() == `{`) {
				close := if sc.peek() == `(` { ')' } else { '}' }
				sc.read_until(close)
			} else if !sc.eof() {
				sc.pos++
			}
			tokens << Token{
				typ:   .name_variable
				value: sc.src[start..sc.pos]
			}
		} else if ch == `"` || ch == `'` {
			tokens << Token{
				typ:   .literal_string
				value: sc.read_quoted(ch, true)
			}
		} else if is_ident_start(ch) || ch == `.` {
			start := sc.pos
			for !sc.eof()
				&& (is_ident_char(sc.peek()) || sc.peek() == `-` || sc.peek() == `.` || sc.peek() == `/`) {
				sc.pos++
			}
			word := sc.src[start..sc.pos]
			typ := if !sc.eof() && sc.peek() == `:` && sc.peek_at(1) != `=` {
				TokenType.name_function
			} else if word in ['ifeq', 'ifneq', 'ifdef', 'ifndef', 'else', 'endif', 'include',
				'define', 'endef', 'export', 'override', '.PHONY'] {
				TokenType.keyword
			} else {
				TokenType.text
			}
			tokens << Token{
				typ:   typ
				value: word
			}
		} else if is_operator_char(ch) {
			sc.pos++
			tokens << Token{
				typ:   .operator
				value: ch.ascii_str()
			}
		} else {
			sc.pos++
			tokens << Token{
				typ:   .text
				value: ch.ascii_str()
			}
		}
	}

	return tokens
}

// --- Diff Lexer ---

pub struct DiffLexer {}

// DiffLexer.new creates a lexer for unified diff/patch text.
pub fn DiffLexer.new() DiffLexer {
	return DiffLexer{}
}

// name returns the canonical name of DiffLexer.
pub fn (l DiffLexer) name() string {
	return 'Diff'
}

// aliases returns the aliases of DiffLexer.
pub fn (l DiffLexer) aliases() []string {
	return ['diff', 'udiff', 'patch']
}

// tokenize reads diff output from input and produces a slice of tokens.
pub fn (l DiffLexer) tokenize(mut input io.Reader) []Token {
	src := read_input(mut input)
	mut tokens := []Token{}
	mut sc := Scanner.new(src)

	for !sc.eof() {
		line := sc.read_line()
		if line.len > 0 {
			typ := if line.starts_with('+++') || line.starts_with('---') || line.starts_with('diff ')
				|| line.starts_with('index ') {
				TokenType.generic_heading
			} else if line.starts_with('@@') {
				TokenType.generic_subheading
			} else if line.starts_with('+') {
				TokenType.generic_inserted
			} else if line.starts_with('-') {
				TokenType.generic_deleted
			} else {
				TokenType.text
			}
			tokens << Token{
				typ:   typ
				value: line
			}
		}
		if !sc.eof() && sc.peek() == `\n` {
			sc.pos++
			tokens << Token{
				typ:   .whitespace
				value: '\n'
			}
		}
	}

	return tokens
}
