module main

import x.markdown
import highlight

fn main() {
	md := '
# Syntax Highlighting in Markdown

Here is a **V** example:

```v
module main

// fib returns the nth Fibonacci number.
fn fib(n int) int {
	if n <= 1 {
		return n
	}
	return fib(n - 1) + fib(n - 2)
}

fn main() {
	println(fib(10))
}
```

And a **Python** snippet:

```python
def greet(name: str) -> str:
    return f"Hello, {name}!"
```
'

	theme := highlight.theme_by_name('github-dark') or { panic(err) }
	formatter := highlight.HTMLFormatter.new(
		theme:    theme
		wrap_pre: false
	)

	mut renderer := markdown.HTMLRenderer{
		code_highlighter: fn [formatter] (lang string, code string) string {
			lexer := highlight.lexer_by_name(lang) or { return code }
			return highlight.highlight(code,
				lexer:     lexer
				formatter: formatter
			) or { code }
		}
	}

	body := markdown.render(md, mut renderer)
	html := '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Markdown Syntax Highlighting</title>
<style>
  body {
    background: ${theme.background};
    color: ${theme.foreground};
    font-family: system-ui, sans-serif;
    max-width: 800px;
    margin: 2rem auto;
    padding: 0 1rem;
    line-height: 1.6;
  }
  pre {
    background: #161b22;
    border: 1px solid #30363d;
    border-radius: 6px;
    padding: 1rem;
    overflow-x: auto;
  }
  code { font-family: ui-monospace, monospace; font-size: 0.9em; }
</style>
</head>
<body>
${body}</body>
</html>'
	println(html)
}
