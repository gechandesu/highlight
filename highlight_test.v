module highlight

import io
import strings

fn test_builtin_lexers_present() {
	expected := [
		'PlainText',
		'Shell',
		'Batchfile',
		'C',
		'C++',
		'CSS',
		'Diff',
		'HTML',
		'INI',
		'JSON',
		'Makefile',
		'Python',
		'SQL',
		'V',
		'XML',
		'YAML',
	]
	names := list_lexers()
	assert names.len == expected.len
	for lang in expected {
		l := lexer_by_name(lang) or { panic('missing lexer: ${lang}') }
		assert l.name() == lang
	}
	// Check aliases and explicit lexer constructors
	assert (lexer_by_name('py')!).name() == 'Python'
	assert (lexer_by_name('cpp')!).name() == 'C++'
	assert (lexer_by_name('sh')!).name() == 'Shell'
	assert (lexer_by_name('vlang')!).name() == 'V'
	assert (lexer_by_name('ini')!).name() == 'INI'
	assert CLexer.new().name() == 'C'
	assert VLexer.new().name() == 'V'
	assert YAMLLexer.new().name() == 'YAML'
	assert JSONLexer.new().name() == 'JSON'
	assert HTMLLexer.new().name() == 'HTML'
	assert XMLLexer.new().name() == 'XML'
}

fn test_builtin_themes_present() {
	expected := [
		'bw',
		'default',
		'github-dark',
		'lightbulb',
		'monokai',
		'rrt',
		'sas',
		'staroffice',
		'xcode',
	]
	names := list_themes()
	assert names == expected
	for name in expected {
		th := theme_by_name(name) or { panic('missing theme: ${name}') }
		assert th.name == name
	}
}

fn test_ansi_formatter() {
	lexer := VLexer.new()
	theme := theme_by_name('monokai')!
	out := highlight('fn main() { println("hi") }',
		lexer:     lexer
		formatter: ANSIFormatter.new(theme: theme)
	)!
	assert out.contains('\x1b[')
	assert out.contains('\x1b[0m')
	assert out.contains('println')
}

fn test_html_formatter_inline_default() {
	lexer := PythonLexer.new()
	theme := theme_by_name('default')!
	out := highlight('def greet(name):\n    return "hi <world>"',
		lexer:     lexer
		formatter: HTMLFormatter.new(theme: theme)
	)!
	assert out.starts_with('<pre style="background-color:#f8f8f8;color:#222222"><code>')
	assert out.contains('<span style="color:#008000;font-weight:bold">def</span>')
	assert out.contains('&lt;world&gt;')
	assert out.ends_with('</code></pre>')
}

fn test_html_formatter_classes() {
	lexer := JSONLexer.new()
	theme := theme_by_name('github-dark')!
	out := highlight('{"ok": true, "n": 42}',
		lexer:     lexer
		formatter: HTMLFormatter.new(
			theme:         theme
			inline_styles: false
			class_prefix:  'hl-'
		)
	)!
	assert out.starts_with('<pre class="hl-pre"><code>')
	assert out.contains('<span class="hl-nt">&quot;ok&quot;</span>')
	assert out.contains('<span class="hl-kc">true</span>')
	assert out.contains('<span class="hl-m">42</span>')
}

fn test_theme_css_export() {
	theme := theme_by_name('monokai')!
	pretty := theme.to_css(format: .prettified, class_prefix: 'hl-')
	assert pretty.contains('.hl-pre {\n')
	assert pretty.contains('  background-color: #272822;\n')
	assert pretty.contains('.hl-k {\n')

	mini := theme.to_css(format: .minified, class_prefix: 'hl-')
	assert !mini.contains('\n')
	assert mini.contains('.hl-pre{background-color:#272822;color:#f8f8f2}')
	assert mini.contains('.hl-k{color:#66d9ef}')
}

fn test_highlight_stream_and_eof() {
	lexer := CLexer.new()
	formatter := HTMLFormatter.new(theme: Theme.xcode())
	params := HighlightParams{
		lexer:     lexer
		formatter: formatter
	}

	mut reader := StringReader.new('int x = 10;')
	mut writer := strings.new_builder(128)
	n := highlight_stream(mut reader, mut writer, params)!
	assert n > 0
	assert writer.str().contains('int')

	// Empty reader must return io.Eof
	mut empty_reader := StringReader.new('')
	mut empty_writer := strings.new_builder(16)
	if _ := highlight_stream(mut empty_reader, mut empty_writer, params) {
		assert false, 'expected io.Eof on empty stream'
	} else {
		assert err is io.Eof
	}
}

fn test_all_markup_and_code_lexers_smoke() {
	samples := {
		'Shell':     '#!/bin/sh\necho "hello \$USER"'
		'Batchfile': 'REM test\n@echo %PATH%'
		'C':         '#include <stdio.h>\nint main() { return 0; }'
		'C++':       'class Foo { public: int x = 1; };'
		'CSS':       'body { color: #ff0000; margin: 10px; }'
		'Diff':      '--- a.txt\n+++ b.txt\n@@ -1 +1 @@\n-old\n+new'
		'HTML':      '<div class="box">Hello</div>'
		'INI':       '[section]\nkey = value\n; comment'
		'JSON':      '{"a": [1, true, null]}'
		'Makefile':  'all:\n\t@echo \$(CC)'
		'Python':    '@dec\ndef f(): return True'
		'SQL':       'SELECT COUNT(*) FROM users WHERE id = 1;'
		'V':         'pub fn add(a int, b int) int { return a + b }'
		'XML':       '<?xml version="1.0"?><root id="1"/>'
		'YAML':      '---\nname: highlight\nenabled: true\ncount: 3'
	}
	for lang, code in samples {
		lexer := lexer_by_name(lang)!
		mut reader := StringReader.new(code)
		tokens := lexer.tokenize(mut reader)
		assert tokens.len > 0
		mut reconstructed := strings.new_builder(code.len)
		for tok in tokens {
			reconstructed.write_string(tok.value)
		}
		assert reconstructed.str() == code, 'tokenization lost characters for ${lang}'
	}
}

struct CustomToyLexer {}

fn (l CustomToyLexer) name() string {
	return 'Toy'
}

fn (l CustomToyLexer) aliases() []string {
	return ['toy']
}

fn (l CustomToyLexer) tokenize(mut input io.Reader) []Token {
	src := read_input(mut input)
	return [Token{
		typ:   .keyword
		value: src
	}]
}

fn test_custom_lexer_and_theme() {
	mut lexers := LexerRegistry.new()
	lexers.register(CustomToyLexer{})
	toy := lexers.get('toy')!
	assert toy.name() == 'Toy'

	mut themes := ThemeRegistry.new()
	themes.register(Theme{
		name:       'my-theme'
		background: '#111111'
		foreground: '#eeeeee'
		styles:     {
			TokenType.keyword: StyleEntry{ color: '#00ffaa', bold: true }
		}
	})
	th := themes.get('my-theme')!
	out := highlight('MAGIC',
		lexer:     toy
		formatter: HTMLFormatter.new(theme: th)
	)!
	assert out.contains('color:#00ffaa;font-weight:bold')
}

fn test_plain_text_lexer_and_formatter() {
	src := 'fn main() {\n\tprintln("<hello> & \'world\'")\n}\n'
	out := highlight(src,
		lexer:     PlainTextLexer.new()
		formatter: PlainTextFormatter.new()
	)!
	assert out == src

	// PlainTextFormatter with a real lexer also returns unmodified text
	out_from_v := highlight(src,
		lexer:     VLexer.new()
		formatter: PlainTextFormatter.new()
	)!
	assert out_from_v == src
}
