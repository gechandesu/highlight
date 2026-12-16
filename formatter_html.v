module highlight

import io
import strings

// HTMLFormatterParams configures HTML output generation.
@[params]
pub struct HTMLFormatterParams {
pub:
	theme         Theme  = Theme.default()
	inline_styles bool   = true // Embed CSS styles directly in HTML elements by default
	class_prefix  string = 'hl-'
	wrap_pre      bool   = true
}

// HTMLFormatter renders tokens as HTML with inline CSS (default) or CSS classes.
pub struct HTMLFormatter {
	HTMLFormatterParams
}

// HTMLFormatter.new creates an HTMLFormatter with the given options.
pub fn HTMLFormatter.new(params HTMLFormatterParams) HTMLFormatter {
	return HTMLFormatter{
		HTMLFormatterParams: params
	}
}

// format writes HTML for tokens into w and returns bytes written.
pub fn (f HTMLFormatter) format(tokens []Token, mut w io.Writer) !int {
	mut sb := strings.new_builder(512)

	if f.wrap_pre {
		if f.inline_styles {
			mut pre_styles := []string{cap: 2}
			if f.theme.background.len > 0 {
				pre_styles << 'background-color:${f.theme.background}'
			}
			if f.theme.foreground.len > 0 {
				pre_styles << 'color:${f.theme.foreground}'
			}
			if pre_styles.len > 0 {
				sb.write_string('<pre style="${pre_styles.join(';')}"><code>')
			} else {
				sb.write_string('<pre><code>')
			}
		} else {
			sb.write_string('<pre class="${f.class_prefix}pre"><code>')
		}
	}

	for tok in tokens {
		if tok.value.len == 0 {
			continue
		}
		escaped := escape_html(tok.value)
		style := f.theme.style_for(tok.typ)
		if style.is_empty() {
			sb.write_string(escaped)
			continue
		}
		if f.inline_styles {
			css := style.to_inline_css()
			if css.len > 0 {
				sb.write_string('<span style="${css}">${escaped}</span>')
			} else {
				sb.write_string(escaped)
			}
		} else {
			cls := tok.typ.css_class()
			if cls.len > 0 {
				sb.write_string('<span class="${f.class_prefix}${cls}">${escaped}</span>')
			} else {
				sb.write_string(escaped)
			}
		}
	}

	if f.wrap_pre {
		sb.write_string('</code></pre>')
	}

	out := sb.str()
	if out.len == 0 {
		return 0
	}
	return w.write(out.bytes())!
}

fn escape_html(s string) string {
	mut sb := strings.new_builder(s.len)
	for ch in s {
		match ch {
			`&` { sb.write_string('&amp;') }
			`<` { sb.write_string('&lt;') }
			`>` { sb.write_string('&gt;') }
			`"` { sb.write_string('&quot;') }
			`'` { sb.write_string('&#39;') }
			else { sb.write_u8(ch) }
		}
	}
	return sb.str()
}
