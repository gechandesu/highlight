# Code Syntax Highlighting

`highlight` is a lightweight, zero-dependency syntax highlighting library for
[V](https://vlang.io/).

## Features

- Basic syntax highlighting for 15 built-in languages, with an extensible
  `Lexer` interface and registry.
- Output formatters for ANSI (24-bit truecolor terminal text) and HTML.
- Inline CSS styles in HTML by default, or class-based HTML for
  external/`<head>` stylesheets.
- 9 built-in color themes matching Python Pygments, plus support for custom themes.
- Export any `Theme` to CSS in minified or prettified format.
- Streaming (`highlight_stream()` / `Highlighter`) and string (`highlight()` APIs.

## Supported Languages

| Language   | Name recognized by `lexer_by_name()`                             | Lexer             |
| ---------- | ---------------------------------------------------------------- | ----------------- |
| Plain text | `text`, `txt`, `plain`, `plaintext`                              | `PlainTextLexer`  |
| Shell      | `sh`, `bash`, `zsh`, `shell`                                     | `ShellLexer`      |
| Batchfile  | `bat`, `batch`, `cmd`, `dosbatch`                                | `BatchfileLexer`  |
| C          | `c`, `h`                                                         | `CLexer`          |
| C++        | `cpp`, `c++`, `cxx`, `cc`, `hpp`, `hxx`                          | `CPPLexer`        |
| CSS        | `css`                                                            | `CSSLexer`        |
| Diff       | `diff`, `udiff`, `patch`                                         | `DiffLexer`       |
| HTML       | `html`, `htm`, `xhtml`                                           | `HTMLLexer`       |
| INI        | `ini`, `cfg`, `conf`, `dosini`                                   | `INILexer`        |
| JSON       | `json`                                                           | `JSONLexer`       |
| Makefile   | `makefile`, `make`, `mk`                                         | `MakefileLexer`   |
| Python     | `python`, `py`, `python3`, `py3`                                 | `PythonLexer`     |
| SQL        | `sql`, `sqlite`, `postgres`, `postgresql`, `mysql`               | `SQLLexer`        |
| V          | `v`, `vlang`                                                     | `VLexer`          |
| XML        | `xml`, `xsl`, `svg`                                              | `XMLLexer`        |
| YAML       | `yaml`, `yml`                                                    | `YAMLLexer`       |

## Built-in Themes

All matches with Python Pygments themes:

- default
- bw
- sas
- staroffice
- xcode
- monokai
- lightbulb
- github-dark
- rrt

## Quick Start

### ANSI Terminal Output

```v
import highlight

fn main() {
	lexer := highlight.VLexer.new()
	theme := highlight.theme_by_name('monokai')!

	out := highlight.highlight('fn main() { println("Hello!") }',
		lexer:     lexer
		formatter: highlight.ANSIFormatter.new(theme)
	)!
	println(out)
}
```

### HTML Output

```v
import highlight

fn main() {
	lexer := highlight.PythonLexer.new()
	theme := highlight.theme_by_name('github-dark')!

	// Inline CSS styles are enabled by default
	html := highlight.highlight('def hi(): return "hello"',
		lexer:     lexer
		formatter: highlight.HTMLFormatter.new(theme: theme)
	)!
	println(html)
}
```

### HTML with External CSS & Exporting Themes

```v
theme := highlight.theme_by_name('monokai')!

// Generate class-based HTML
html := highlight.highlight(code,
	lexer:     highlight.JSONLexer.new()
	formatter: highlight.HTMLFormatter.new(theme: theme, inline_styles: false)
)!

// Export theme to CSS
pretty_css := theme.to_css(format: .prettified)
minified_css := theme.to_css(format: .minified)
```

### Custom Languages & Themes

Embed `highlight.CodeLexer` or implement the `highlight.Lexer` interface and
register it in `LexerRegistry`, or create a custom `highlight.Theme` and
register it in `ThemeRegistry`.

See [examples/custom.v](examples/custom.v) for a full example.

### CLI

Look at [examples/hl/](examples/hl/) for source code.

`hl` utility provides a command line interface for `highlight` module and can
highlight text from files or stdin and export CSS styles. See the embedded help
text for the full features list.

Build:

```sh
v examples/hl/ -o hl
```

Run:

```
./hl --help
```

## Running Tests

```sh
v test .
```

## License

MIT
