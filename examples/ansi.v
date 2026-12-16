module main

import highlight

fn main() {
	code := '
module main

// Greet the user
fn main() {
	name := "V"
	println("Hello, \${name}!")
}
'
	lexer := highlight.VLexer.new()
	theme := highlight.theme_by_name('monokai') or { panic(err) }

	colored := highlight.highlight(code,
		lexer:     lexer
		formatter: highlight.ANSIFormatter.new(theme: theme)
	) or { panic(err) }

	println(colored)
}
