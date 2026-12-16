module highlight

import io
import strings

// ANSIFormatter renders tokens as ANSI truecolor escape sequences for terminals.
pub struct ANSIFormatter {
	ANSIFormatterParams
}

// ANSIFormatterParams holds the ANSIFormatter configuration.
@[params]
pub struct ANSIFormatterParams {
pub:
	theme Theme = Theme.default()
}

// ANSIFormatter.new creates an ANSIFormatter with the given theme.
pub fn ANSIFormatter.new(params ANSIFormatterParams) ANSIFormatter {
	return ANSIFormatter{
		ANSIFormatterParams: params
	}
}

// format writes ANSI-colored text for tokens into w and returns bytes written.
pub fn (f ANSIFormatter) format(tokens []Token, mut w io.Writer) !int {
	mut sb := strings.new_builder(256)

	for tok in tokens {
		if tok.value.len == 0 {
			continue
		}
		style := f.theme.style_for(tok.typ)
		if style.is_empty() {
			sb.write_string(tok.value)
			continue
		}
		seq := style_to_ansi(style)
		if seq.len > 0 {
			sb.write_string(seq)
			sb.write_string(tok.value)
			sb.write_string('\x1b[0m')
		} else {
			sb.write_string(tok.value)
		}
	}

	out := sb.str()
	if out.len == 0 {
		return 0
	}
	return w.write(out.bytes())!
}

fn style_to_ansi(s StyleEntry) string {
	mut codes := []string{cap: 5}
	if s.bold {
		codes << '1'
	}
	if s.italic {
		codes << '3'
	}
	if s.underline {
		codes << '4'
	}
	if r, g, b := parse_hex_color(s.color) {
		codes << '38;2;${r};${g};${b}'
	}
	if r, g, b := parse_hex_color(s.background) {
		codes << '48;2;${r};${g};${b}'
	}
	if codes.len == 0 {
		return ''
	}
	return '\x1b[${codes.join(';')}m'
}

fn parse_hex_color(hex string) ?(u8, u8, u8) {
	s := if hex.starts_with('#') { hex[1..] } else { hex }
	if s.len != 6 {
		return none
	}
	r := parse_hex_byte(s[0], s[1]) or { return none }
	g := parse_hex_byte(s[2], s[3]) or { return none }
	b := parse_hex_byte(s[4], s[5]) or { return none }
	return r, g, b
}

fn parse_hex_byte(hi u8, lo u8) ?u8 {
	h := hex_nibble(hi) or { return none }
	l := hex_nibble(lo) or { return none }
	return u8((h << 4) | l)
}

fn hex_nibble(ch u8) ?u8 {
	if ch >= `0` && ch <= `9` {
		return ch - `0`
	}
	if ch >= `a` && ch <= `f` {
		return ch - `a` + 10
	}
	if ch >= `A` && ch <= `F` {
		return ch - `A` + 10
	}
	return none
}
