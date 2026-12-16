module main

import highlight

fn main() {
	code := '
def fib(n):
    if n <= 1:
        return n
    return fib(n - 1) + fib(n - 2)
'
	lexer := highlight.PythonLexer.new()
	theme := highlight.theme_by_name('github-dark') or { panic(err) }

	// 1. HTML with inline CSS styles (default)
	html_inline := highlight.highlight(code,
		lexer:     lexer
		formatter: highlight.HTMLFormatter.new(theme: theme)
	) or { panic(err) }
	println('=== Inline HTML ===')
	println(html_inline)

	// 2. HTML with CSS classes + exported stylesheet
	html_classes := highlight.highlight(code,
		lexer:     lexer
		formatter: highlight.HTMLFormatter.new(
			theme:         theme
			inline_styles: false
		)
	) or { panic(err) }
	css_pretty := theme.to_css(format: .prettified)
	css_mini := theme.to_css(format: .minified)

	println('\n=== Class-based HTML ===')
	println(html_classes)
	println('\n=== Prettified CSS ===')
	println(css_pretty)
	println('=== Minified CSS ===')
	println(css_mini)
}
