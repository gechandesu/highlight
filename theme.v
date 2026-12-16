module highlight

import strings

// StyleEntry defines text formatting and colors for a TokenType.
pub struct StyleEntry {
pub:
	color      string // Hex color, e.g. "#008000"
	background string // Optional hex background color
	bold       bool
	italic     bool
	underline  bool
}

// is_empty returns true if the style entry specifies no color or text attributes.
pub fn (s StyleEntry) is_empty() bool {
	return s.color.len == 0 && s.background.len == 0 && !s.bold && !s.italic && !s.underline
}

// to_inline_css converts a StyleEntry into an inline CSS declaration string.
pub fn (s StyleEntry) to_inline_css() string {
	mut parts := []string{cap: 5}
	if s.color.len > 0 {
		parts << 'color:${s.color}'
	}
	if s.background.len > 0 {
		parts << 'background-color:${s.background}'
	}
	if s.bold {
		parts << 'font-weight:bold'
	}
	if s.italic {
		parts << 'font-style:italic'
	}
	if s.underline {
		parts << 'text-decoration:underline'
	}
	return parts.join(';')
}

// CSSFormat controls formatting of exported CSS stylesheets.
pub enum CSSFormat {
	minified
	prettified
}

// ToCSSParams configures Theme.to_css output.
@[params]
pub struct ToCSSParams {
pub:
	format       CSSFormat = .prettified
	class_prefix string    = 'hl-'
}

// Theme defines a color scheme for syntax highlighting.
pub struct Theme {
pub:
	name       string
	background string
	foreground string
	styles     map[TokenType]StyleEntry
}

// style_for returns the StyleEntry for a given TokenType, or an empty entry if not styled.
pub fn (t Theme) style_for(typ TokenType) StyleEntry {
	return t.styles[typ] or { StyleEntry{} }
}

// to_css exports the theme as a CSS stylesheet in minified or prettified format.
pub fn (t Theme) to_css(params ToCSSParams) string {
	mut sb := strings.new_builder(512)
	prefix := params.class_prefix
	pretty := params.format == .prettified

	// Base container rule
	if t.background.len > 0 || t.foreground.len > 0 {
		if pretty {
			sb.write_string('.${prefix}pre {\n')
			if t.background.len > 0 {
				sb.write_string('  background-color: ${t.background};\n')
			}
			if t.foreground.len > 0 {
				sb.write_string('  color: ${t.foreground};\n')
			}
			sb.write_string('}\n')
		} else {
			sb.write_string('.${prefix}pre{')
			mut first := true
			if t.background.len > 0 {
				sb.write_string('background-color:${t.background}')
				first = false
			}
			if t.foreground.len > 0 {
				if !first {
					sb.write_u8(`;`)
				}
				sb.write_string('color:${t.foreground}')
			}
			sb.write_u8(`}`)
		}
	}

	// Deterministic order for CSS rules
	ordered_types := [
		TokenType.keyword,
		.keyword_type,
		.keyword_constant,
		.name_builtin,
		.name_function,
		.name_class,
		.name_tag,
		.name_attribute,
		.name_variable,
		.name_decorator,
		.literal_string,
		.literal_number,
		.operator,
		.punctuation,
		.comment,
		.comment_preproc,
		.generic_deleted,
		.generic_inserted,
		.generic_heading,
		.generic_subheading,
		.error,
	]

	for typ in ordered_types {
		entry := t.styles[typ] or { continue }
		if entry.is_empty() {
			continue
		}
		cls := typ.css_class()
		if cls.len == 0 {
			continue
		}
		if pretty {
			sb.write_string('.${prefix}${cls} {\n')
			if entry.color.len > 0 {
				sb.write_string('  color: ${entry.color};\n')
			}
			if entry.background.len > 0 {
				sb.write_string('  background-color: ${entry.background};\n')
			}
			if entry.bold {
				sb.write_string('  font-weight: bold;\n')
			}
			if entry.italic {
				sb.write_string('  font-style: italic;\n')
			}
			if entry.underline {
				sb.write_string('  text-decoration: underline;\n')
			}
			sb.write_string('}\n')
		} else {
			sb.write_string('.${prefix}${cls}{')
			sb.write_string(entry.to_inline_css())
			sb.write_u8(`}`)
		}
	}

	return sb.str()
}

// ThemeRegistry manages built-in and user-registered themes.
pub struct ThemeRegistry {
mut:
	themes map[string]Theme
}

// ThemeRegistry.new creates a ThemeRegistry pre-populated with all built-in themes.
pub fn ThemeRegistry.new() ThemeRegistry {
	mut reg := ThemeRegistry{
		themes: map[string]Theme{}
	}
	for th in builtin_themes() {
		reg.register(th)
	}
	return reg
}

// register adds or replaces a theme by its lowercased name.
pub fn (mut r ThemeRegistry) register(theme Theme) {
	r.themes[theme.name.to_lower()] = theme
}

// get looks up a theme by name (case-insensitive).
pub fn (r ThemeRegistry) get(name string) !Theme {
	key := name.to_lower()
	if key in r.themes {
		return r.themes[key]
	}
	return error('highlight: unknown theme "${name}"')
}

// list returns the names of all registered themes.
pub fn (r ThemeRegistry) list() []string {
	mut names := r.themes.keys()
	names.sort()
	return names
}

// theme_by_name returns a built-in theme by name (case-insensitive).
pub fn theme_by_name(name string) !Theme {
	reg := ThemeRegistry.new()
	return reg.get(name)
}

// list_themes returns the names of all built-in themes.
pub fn list_themes() []string {
	reg := ThemeRegistry.new()
	return reg.list()
}
