module main

import highlight

struct MiniLangLexer {
	highlight.CodeLexer
}

fn MiniLangLexer.new() MiniLangLexer {
	return MiniLangLexer{
		CodeLexer: highlight.CodeLexer.new(
			lang_name:     'MiniLang'
			lang_aliases:  ['mini']
			keywords:      ['let', 'print', 'if', 'end']
			constants:     ['true', 'false']
			line_comments: ['#']
		)
	}
}

fn main() {
	// Register a custom language
	mut lexers := highlight.LexerRegistry.new()
	lexers.register(MiniLangLexer.new())

	// Register a custom theme
	mut themes := highlight.ThemeRegistry.new()
	themes.register(highlight.Theme{
		name:       'solar'
		background: '#002b36'
		foreground: '#839496'
		styles:     {
			highlight.TokenType.keyword:        highlight.StyleEntry{ color: '#859900', bold: true }
			highlight.TokenType.literal_string: highlight.StyleEntry{ color: '#2aa198' }
			highlight.TokenType.literal_number: highlight.StyleEntry{ color: '#d33682' }
			highlight.TokenType.comment:        highlight.StyleEntry{ color: '#586e75', italic: true }
		}
	})

	code := '# custom language\nlet x = 42\nprint "done"'
	lexer := lexers.get('mini') or { panic(err) }
	theme := themes.get('solar') or { panic(err) }

	out := highlight.highlight(code,
		lexer:     lexer
		formatter: highlight.ANSIFormatter.new(theme: theme)
	) or { panic(err) }
	println(out)
}
