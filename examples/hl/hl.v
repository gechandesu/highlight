module main

import io
import os
import json2 as json
import highlight

struct Config {
mut:
	show_help             bool
	format                string = 'ansi'
	html_no_inline_styles bool
	html_css_class_prefix string = 'hl-'
	language              string
	list_languages        bool
	theme                 string = 'default'
	list_themes           bool
	theme_export_css      string
	theme_export_json     string
	minified              bool
	output_file           string
	input_file            string
}

fn print_help() {
	println('Usage: hl [OPTIONS] [FILE]

Syntax highlighter CLI powered by the highlight library.

Options:
  -help                         Show this help message and exit
  -f, -format FORMAT            Output format: ansi (default), plaintext (plain, text), html
  -html-no-inline-styles        Disable inline CSS styles in HTML output
  -html-css-class-prefix        CSS class prefix for HTML output and CSS export ("hl-" by default)
  -l, -lang, -language LANGUAGE Set input language (lexer)
  -languages                    Print all supported languages and exit
  -t, -theme THEME              Set color theme (default: default)
  -themes                       Print all built-in themes and exit
  -theme-export-css THEME       Export theme as CSS (prettified by default)
  -theme-export-json THEME      Export theme as JSON (prettified by default)
  -minified                     Minify exported CSS or JSON
  -o, -output FILE              Write output to FILE instead of stdout')
}

fn next_arg_value(args []string, idx int, has_inline_val bool, inline_val string, flag string) !(string, int) {
	if has_inline_val {
		return inline_val, idx
	}
	if idx + 1 >= args.len {
		return error('option ${flag} requires a value')
	}
	return args[idx + 1], idx + 1
}

fn parse_args(args []string) !Config {
	mut cfg := Config{}
	mut i := 1
	for i < args.len {
		arg := args[i]
		if arg == '--' {
			if i + 1 < args.len {
				cfg.input_file = args[i + 1]
			}
			break
		}
		if !arg.starts_with('-') || arg == '-' {
			if cfg.input_file != '' {
				return error('unexpected argument: ${arg}')
			}
			cfg.input_file = arg
			i++
			continue
		}

		// Split -flag=value or --flag=value
		mut flag := arg
		mut inline_val := ''
		mut has_inline_val := false
		if eq_idx := arg.index('=') {
			flag = arg[..eq_idx]
			inline_val = arg[eq_idx + 1..]
			has_inline_val = true
		}

		// Normalize --long to -long (only for multi-char flags)
		norm := if flag.starts_with('--') && flag.len > 3 {
			flag[1..]
		} else {
			flag
		}

		match norm {
			'-help' {
				cfg.show_help = true
			}
			'-f', '-format' {
				cfg.format, i = next_arg_value(args, i, has_inline_val, inline_val, flag)!
			}
			'-html-no-inline-styles' {
				cfg.html_no_inline_styles = true
			}
			'-html-css-class-prefix' {
				cfg.html_css_class_prefix, i = next_arg_value(args, i, has_inline_val, inline_val, flag)!
			}
			'-l', '-lang', '-language' {
				cfg.language, i = next_arg_value(args, i, has_inline_val, inline_val, flag)!
			}
			'-languages' {
				cfg.list_languages = true
			}
			'-t', '-theme' {
				cfg.theme, i = next_arg_value(args, i, has_inline_val, inline_val, flag)!
			}
			'-themes' {
				cfg.list_themes = true
			}
			'-theme-export-css' {
				cfg.theme_export_css, i = next_arg_value(args, i, has_inline_val, inline_val,
					flag)!
			}
			'-theme-export-json' {
				cfg.theme_export_json, i = next_arg_value(args, i, has_inline_val, inline_val,
					flag)!
			}
			'-minified' {
				cfg.minified = true
			}
			'-o', '-output' {
				cfg.output_file, i = next_arg_value(args, i, has_inline_val, inline_val, flag)!
			}
			else {
				return error('unknown option: ${flag}')
			}
		}
		i++
	}
	return cfg
}

fn write_output(content string, output_file string) ! {
	if output_file != '' {
		os.write_file(output_file, content)!
	} else {
		print(content)
	}
}

fn theme_to_json(theme highlight.Theme, minified bool) string {
	mut styles_map := map[string]json.Any{}
	for typ, entry in theme.styles {
		if entry.is_empty() {
			continue
		}
		mut entry_map := map[string]json.Any{}
		if entry.color != '' {
			entry_map['color'] = json.Any(entry.color)
		}
		if entry.background != '' {
			entry_map['background'] = json.Any(entry.background)
		}
		if entry.bold {
			entry_map['bold'] = json.Any(true)
		}
		if entry.italic {
			entry_map['italic'] = json.Any(true)
		}
		if entry.underline {
			entry_map['underline'] = json.Any(true)
		}
		styles_map[typ.str()] = json.Any(entry_map)
	}

	mut root := map[string]json.Any{}
	root['name'] = json.Any(theme.name)
	root['background'] = json.Any(theme.background)
	root['foreground'] = json.Any(theme.foreground)
	root['styles'] = json.Any(styles_map)

	any_root := json.Any(root)
	return json.encode(any_root, prettify: !minified)
}

fn detect_lexer_for_file(path string) highlight.Lexer {
	base := os.file_name(path)
	if base.to_lower() in ['makefile', 'gnumakefile'] {
		return highlight.MakefileLexer.new()
	}
	ext := os.file_ext(path)
	if ext.len > 1 {
		if l := highlight.lexer_by_name(ext[1..]) {
			return l
		}
	}
	return highlight.PlainTextLexer.new()
}

fn build_formatter(format string, theme highlight.Theme, html_no_inline_styles bool, html_css_class_prefix string) !highlight.Formatter {
	return match format.to_lower() {
		'ansi' {
			highlight.Formatter(highlight.ANSIFormatter.new(theme: theme))
		}
		'plaintext', 'plain', 'text' {
			highlight.Formatter(highlight.PlainTextFormatter.new())
		}
		'html' {
			highlight.Formatter(highlight.HTMLFormatter.new(
				theme:         theme
				inline_styles: !html_no_inline_styles
				class_prefix:  html_css_class_prefix
			))
		}
		else {
			error('unknown format "${format}" (expected: ansi, plaintext, html)')
		}
	}
}

fn run(args []string) ! {
	cfg := parse_args(args)!

	if cfg.show_help {
		print_help()
		return
	}

	if cfg.list_languages {
		for lang in highlight.list_lexers() {
			println(lang)
		}
		return
	}

	if cfg.list_themes {
		for th in highlight.list_themes() {
			println(th)
		}
		return
	}

	if cfg.theme_export_css != '' {
		theme := highlight.theme_by_name(cfg.theme_export_css)!
		fmt := if cfg.minified {
			highlight.CSSFormat.minified
		} else {
			highlight.CSSFormat.prettified
		}
		css := theme.to_css(format: fmt, class_prefix: cfg.html_css_class_prefix)
		out := if cfg.minified { css + '\n' } else { css }
		write_output(out, cfg.output_file)!
		return
	}

	if cfg.theme_export_json != '' {
		theme := highlight.theme_by_name(cfg.theme_export_json)!
		js := theme_to_json(theme, cfg.minified) + '\n'
		write_output(js, cfg.output_file)!
		return
	}

	theme := highlight.theme_by_name(cfg.theme)!
	formatter := build_formatter(cfg.format, theme, cfg.html_no_inline_styles, cfg.html_css_class_prefix)!

	mut lexer := highlight.Lexer(highlight.PlainTextLexer.new())
	if cfg.language != '' {
		lexer = highlight.lexer_by_name(cfg.language)!
	} else if cfg.input_file != '' {
		lexer = detect_lexer_for_file(cfg.input_file)
	}

	mut reader := if cfg.input_file != '' {
		os.open(cfg.input_file)!
	} else {
		os.stdin()
	}
	mut writer := if cfg.output_file != '' {
		os.create(cfg.output_file)!
	} else {
		os.stdout()
	}

	highlight.highlight_stream(mut reader, mut writer,
		lexer:     lexer
		formatter: formatter
	) or {
		if cfg.input_file != '' {
			reader.close()
		}
		if cfg.output_file != '' {
			writer.close()
		}
		// Empty input is not an error for CLI
		if err is io.Eof {
			return
		}
		return err
	}

	if cfg.input_file != '' {
		reader.close()
	}
	if cfg.output_file != '' {
		writer.close()
	}
}

fn main() {
	run(os.args) or {
		eprintln('hl: ${err}')
		exit(1)
	}
}
