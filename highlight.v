module highlight

import io
import strings

// Lexer tokenizes source text from an io.Reader into a sequence of semantic tokens.
pub interface Lexer {
	name() string
	aliases() []string
	tokenize(mut input io.Reader) []Token
}

// Formatter renders a slice of tokens into a target format (e.g. ANSI or HTML).
pub interface Formatter {
	format(tokens []Token, mut w io.Writer) !int
}

// Highlighter is a generic interface for text highlighter.
pub interface Highlighter {
mut:
	// highlight reads the input from *r* reader and writes the highlighted
	// output to the *w* writer and returns the number of bytes written.
	// io.Eof error is raised on EOF or another error is returned if occurs.
	highlight(mut r io.Reader, mut w io.Writer) !int
}

// HighlightParams bundles the lexer and formatter used for highlighting.
@[params]
pub struct HighlightParams {
pub:
	lexer     Lexer
	formatter Formatter
}

// DefaultHighlighter implements Highlighter using a Lexer and Formatter.
pub struct DefaultHighlighter {
	HighlightParams
}

// DefaultHighlighter.new creates a DefaultHighlighter from HighlightParams.
pub fn DefaultHighlighter.new(params HighlightParams) DefaultHighlighter {
	return DefaultHighlighter{
		HighlightParams: params
	}
}

// highlight reads all input from r and writes highlighted output to w.
pub fn (mut h DefaultHighlighter) highlight(mut r io.Reader, mut w io.Writer) !int {
	return highlight_stream(mut r, mut w, h.HighlightParams)
}

// highlight_stream reads input from r, tokenizes it with params.lexer,
// formats it with params.formatter, and writes the result to w.
// Returns io.Eof when r yields no tokens/bytes.
pub fn highlight_stream(mut r io.Reader, mut w io.Writer, params HighlightParams) !int {
	tokens := params.lexer.tokenize(mut r)
	if tokens.len == 0 {
		return io.Eof{}
	}
	return params.formatter.format(tokens, mut w)
}

// highlight is a convenience helper that highlights a string and returns the formatted string.
pub fn highlight(code string, params HighlightParams) !string {
	mut reader := StringReader.new(code)
	tokens := params.lexer.tokenize(mut reader)
	mut buf := strings.new_builder(code.len * 2)
	params.formatter.format(tokens, mut buf)!
	return buf.str()
}

// StringReader wraps a string as an io.Reader.
pub struct StringReader {
	data []u8
mut:
	pos int
}

// StringReader.new creates a StringReader from a string.
pub fn StringReader.new(s string) StringReader {
	return StringReader{
		data: s.bytes()
	}
}

// read implements io.Reader for StringReader.
pub fn (mut r StringReader) read(mut buf []u8) !int {
	if r.pos >= r.data.len {
		return io.Eof{}
	}
	mut n := r.data.len - r.pos
	if n > buf.len {
		n = buf.len
	}
	for i in 0 .. n {
		buf[i] = r.data[r.pos + i]
	}
	r.pos += n
	return n
}
