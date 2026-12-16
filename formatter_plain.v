module highlight

import io
import strings

// PlainTextFormatter writes token values as-is without any highlighting or escaping.
pub struct PlainTextFormatter {}

// PlainTextFormatter.new creates a PlainTextFormatter.
pub fn PlainTextFormatter.new() PlainTextFormatter {
	return PlainTextFormatter{}
}

// format writes the raw text of all tokens into w and returns bytes written.
pub fn (f PlainTextFormatter) format(tokens []Token, mut w io.Writer) !int {
	mut sb := strings.new_builder(256)
	for tok in tokens {
		if tok.value.len > 0 {
			sb.write_string(tok.value)
		}
	}
	out := sb.str()
	if out.len == 0 {
		return 0
	}
	return w.write(out.bytes())!
}
