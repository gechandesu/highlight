module highlight

import io

// CodeLexerConfig defines declarative rules for basic programming language lexers.
@[params]
pub struct CodeLexerConfig {
pub:
	lang_name        string
	lang_aliases     []string
	keywords         []string
	types            []string
	constants        []string
	builtins         []string
	line_comments    []string
	block_comment_st string
	block_comment_en string
	preproc_prefix   string
	case_insensitive bool
	dollar_vars      bool
	percent_vars     bool
	backtick_strings bool
	decorators       bool
}

// CodeLexer is a configurable basic lexer for programming and scripting languages.
pub struct CodeLexer {
	CodeLexerConfig
}

// CodeLexer.new creates a CodeLexer from the given configuration.
pub fn CodeLexer.new(cfg CodeLexerConfig) CodeLexer {
	return CodeLexer{
		CodeLexerConfig: cfg
	}
}

// name returns the canonical language name of CodeLexer.
pub fn (l CodeLexer) name() string {
	return l.lang_name
}

// aliases returns the language aliases of CodeLexer.
pub fn (l CodeLexer) aliases() []string {
	return l.lang_aliases
}

// tokenize reads source code from input and produces a slice of tokens.
pub fn (l CodeLexer) tokenize(mut input io.Reader) []Token {
	src := read_input(mut input)
	mut tokens := []Token{}
	mut sc := Scanner.new(src)

	for !sc.eof() {
		ch := sc.peek()

		if is_space(ch) {
			tokens << Token{
				typ:   .whitespace
				value: sc.read_whitespace()
			}
			continue
		}

		// Block comments (e.g. /* ... */)
		if l.block_comment_st.len > 0 && sc.starts_with(l.block_comment_st) {
			sc.pos += l.block_comment_st.len
			body := sc.read_until(l.block_comment_en)
			tokens << Token{
				typ:   .comment
				value: l.block_comment_st + body
			}
			continue
		}

		// Line comments (e.g. //, #, --, REM, ::)
		mut matched_comment := false
		for prefix in l.line_comments {
			matched := if l.case_insensitive {
				sc.starts_with_ci(prefix)
			} else {
				sc.starts_with(prefix)
			}
			if matched {
				// For word-based comments like REM, ensure word boundary
				if is_ident_start(prefix[0]) && sc.pos + prefix.len < sc.src.len
					&& is_ident_char(sc.src[sc.pos + prefix.len]) {
					continue
				}
				tokens << Token{
					typ:   .comment
					value: sc.read_line()
				}
				matched_comment = true
				break
			}
		}
		if matched_comment {
			continue
		}

		// Preprocessor directives (e.g. #include in C/C++)
		if l.preproc_prefix.len > 0 && sc.starts_with(l.preproc_prefix) {
			tokens << Token{
				typ:   .comment_preproc
				value: sc.read_line()
			}
			continue
		}

		// Decorators (e.g. @decorator in Python)
		if l.decorators && ch == `@` && is_ident_start(sc.peek_at(1)) {
			start := sc.pos
			sc.pos++
			sc.read_ident()
			tokens << Token{
				typ:   .name_decorator
				value: sc.src[start..sc.pos]
			}
			continue
		}

		// Shell / V variables ($var or ${var})
		if l.dollar_vars && ch == `$` {
			start := sc.pos
			sc.pos++
			if !sc.eof() && sc.peek() == `{` {
				sc.read_until('}')
			} else if !sc.eof() && (is_ident_start(sc.peek()) || is_digit(sc.peek())) {
				sc.read_ident()
			}
			tokens << Token{
				typ:   .name_variable
				value: sc.src[start..sc.pos]
			}
			continue
		}

		// Batchfile variables (%VAR% or %1)
		if l.percent_vars && ch == `%` {
			start := sc.pos
			sc.pos++
			if !sc.eof() && is_digit(sc.peek()) {
				sc.pos++
			} else if !sc.eof() && is_ident_start(sc.peek()) {
				sc.read_ident()
				if !sc.eof() && sc.peek() == `%` {
					sc.pos++
				}
			}
			tokens << Token{
				typ:   .name_variable
				value: sc.src[start..sc.pos]
			}
			continue
		}

		// Strings
		if ch == `"` || ch == `'` || (l.backtick_strings && ch == `\``) {
			tokens << Token{
				typ:   .literal_string
				value: sc.read_quoted(ch, ch != `\``)
			}
			continue
		}

		// Numbers
		if is_digit(ch) {
			tokens << Token{
				typ:   .literal_number
				value: sc.read_number()
			}
			continue
		}

		// Identifiers & keywords
		if is_ident_start(ch) {
			word := sc.read_ident()
			lookup := if l.case_insensitive { word.to_lower() } else { word }
			typ := if lookup in l.keywords {
				TokenType.keyword
			} else if lookup in l.types {
				TokenType.keyword_type
			} else if lookup in l.constants {
				TokenType.keyword_constant
			} else if lookup in l.builtins {
				TokenType.name_builtin
			} else if !sc.eof() && sc.peek() == `(` {
				TokenType.name_function
			} else {
				TokenType.text
			}
			tokens << Token{
				typ:   typ
				value: word
			}
			continue
		}

		// Operators
		if is_operator_char(ch) {
			start := sc.pos
			sc.pos++
			if !sc.eof() && is_operator_char(sc.peek()) && sc.peek() != `-` {
				sc.pos++
			}
			tokens << Token{
				typ:   .operator
				value: sc.src[start..sc.pos]
			}
			continue
		}

		// Punctuation
		if is_punct_char(ch) {
			sc.pos++
			tokens << Token{
				typ:   .punctuation
				value: ch.ascii_str()
			}
			continue
		}

		// Fallback single character
		sc.pos++
		tokens << Token{
			typ:   .text
			value: ch.ascii_str()
		}
	}

	return tokens
}

// --- Built-in Programming & Scripting Language Lexers ---

pub struct ShellLexer {
	CodeLexer
}

// ShellLexer.new creates a lexer for Shell scripts.
pub fn ShellLexer.new() ShellLexer {
	return ShellLexer{
		CodeLexer: CodeLexer.new(CodeLexerConfig{
			lang_name:        'Shell'
			lang_aliases:     ['sh', 'bash', 'zsh', 'shell']
			keywords:         ['if', 'then', 'else', 'elif', 'fi', 'for', 'in', 'do', 'done', 'while',
				'until', 'case', 'esac', 'function', 'select', 'return', 'exit', 'break', 'continue',
				'local', 'export', 'readonly', 'unset', 'shift']
			constants:        ['true', 'false']
			builtins:         ['echo', 'printf', 'cd', 'pwd', 'ls', 'cat', 'grep', 'sed', 'awk',
				'test', 'read', 'set', 'source', 'eval', 'exec', 'trap', 'mkdir', 'rm', 'cp', 'mv']
			line_comments:    ['#']
			dollar_vars:      true
			backtick_strings: true
		})
	}
}

pub struct BatchfileLexer {
	CodeLexer
}

// BatchfileLexer.new creates a lexer for Windows Batchfile scripts.
pub fn BatchfileLexer.new() BatchfileLexer {
	return BatchfileLexer{
		CodeLexer: CodeLexer.new(CodeLexerConfig{
			lang_name:        'Batchfile'
			lang_aliases:     ['bat', 'batch', 'cmd', 'dosbatch']
			keywords:         ['if', 'else', 'for', 'in', 'do', 'goto', 'call', 'exit', 'set',
				'setlocal', 'endlocal', 'not', 'exist', 'defined', 'equ', 'neq', 'lss', 'leq',
				'gtr', 'geq', 'shift', 'pause', 'title', 'color', 'start']
			builtins:         ['echo', 'cd', 'dir', 'copy', 'move', 'del', 'mkdir', 'rmdir', 'type',
				'cls', 'find', 'findstr', 'where', 'pushd', 'popd']
			line_comments:    ['rem', '::']
			case_insensitive: true
			percent_vars:     true
		})
	}
}

pub struct CLexer {
	CodeLexer
}

// CLexer.new creates a lexer for the C language.
pub fn CLexer.new() CLexer {
	return CLexer{
		CodeLexer: CodeLexer.new(CodeLexerConfig{
			lang_name:        'C'
			lang_aliases:     ['c', 'h']
			keywords:         ['auto', 'break', 'case', 'const', 'continue', 'default', 'do', 'else',
				'enum', 'extern', 'for', 'goto', 'if', 'inline', 'register', 'restrict', 'return',
				'sizeof', 'static', 'struct', 'switch', 'typedef', 'union', 'volatile', 'while']
			types:            ['void', 'char', 'short', 'int', 'long', 'float', 'double', 'signed',
				'unsigned', 'bool', 'size_t', 'ssize_t', 'int8_t', 'int16_t', 'int32_t', 'int64_t',
				'uint8_t', 'uint16_t', 'uint32_t', 'uint64_t', 'FILE']
			constants:        ['NULL', 'true', 'false', 'EOF']
			line_comments:    ['//']
			block_comment_st: '/*'
			block_comment_en: '*/'
			preproc_prefix:   '#'
		})
	}
}

pub struct CPPLexer {
	CodeLexer
}

// CPPLexer.new creates a lexer for the C++ language.
pub fn CPPLexer.new() CPPLexer {
	return CPPLexer{
		CodeLexer: CodeLexer.new(CodeLexerConfig{
			lang_name:        'C++'
			lang_aliases:     ['cpp', 'c++', 'cxx', 'cc', 'hpp', 'hxx']
			keywords:         ['alignas', 'alignof', 'auto', 'break', 'case', 'catch', 'class',
				'const', 'constexpr', 'continue', 'default', 'delete', 'do', 'else', 'enum', 'explicit',
				'export', 'extern', 'for', 'friend', 'goto', 'if', 'inline', 'mutable', 'namespace',
				'new', 'noexcept', 'operator', 'override', 'private', 'protected', 'public', 'return',
				'sizeof', 'static', 'static_cast', 'dynamic_cast', 'reinterpret_cast', 'const_cast',
				'struct', 'switch', 'template', 'this', 'throw', 'try', 'typedef', 'typename',
				'union', 'using', 'virtual', 'volatile', 'while', 'final', 'co_await', 'co_return',
				'co_yield']
			types:            ['void', 'bool', 'char', 'wchar_t', 'char8_t', 'char16_t', 'char32_t',
				'short', 'int', 'long', 'float', 'double', 'signed', 'unsigned', 'size_t', 'string',
				'vector', 'map', 'unique_ptr', 'shared_ptr']
			constants:        ['nullptr', 'NULL', 'true', 'false']
			line_comments:    ['//']
			block_comment_st: '/*'
			block_comment_en: '*/'
			preproc_prefix:   '#'
		})
	}
}

pub struct PythonLexer {
	CodeLexer
}

// PythonLexer.new creates a lexer for the Python language.
pub fn PythonLexer.new() PythonLexer {
	return PythonLexer{
		CodeLexer: CodeLexer.new(CodeLexerConfig{
			lang_name:     'Python'
			lang_aliases:  ['python', 'py', 'python3', 'py3']
			keywords:      ['and', 'as', 'assert', 'async', 'await', 'break', 'class', 'continue',
				'def', 'del', 'elif', 'else', 'except', 'finally', 'for', 'from', 'global', 'if',
				'import', 'in', 'is', 'lambda', 'match', 'case', 'nonlocal', 'not', 'or', 'pass',
				'raise', 'return', 'try', 'while', 'with', 'yield']
			constants:     ['True', 'False', 'None']
			builtins:      ['print', 'len', 'range', 'int', 'str', 'float', 'bool', 'list', 'dict',
				'set', 'tuple', 'open', 'type', 'isinstance', 'enumerate', 'zip', 'map', 'filter',
				'sum', 'min', 'max', 'abs', 'sorted', 'super', 'self']
			line_comments: ['#']
			decorators:    true
		})
	}
}

pub struct SQLLexer {
	CodeLexer
}

// SQLLexer.new creates a lexer for SQL.
pub fn SQLLexer.new() SQLLexer {
	return SQLLexer{
		CodeLexer: CodeLexer.new(CodeLexerConfig{
			lang_name:        'SQL'
			lang_aliases:     ['sql', 'sqlite', 'postgres', 'postgresql', 'mysql']
			keywords:         ['select', 'from', 'where', 'insert', 'into', 'values', 'update',
				'set', 'delete', 'create', 'table', 'drop', 'alter', 'add', 'index', 'view', 'join',
				'inner', 'left', 'right', 'outer', 'full', 'cross', 'on', 'group', 'by', 'order',
				'asc', 'desc', 'having', 'limit', 'offset', 'distinct', 'as', 'and', 'or', 'not',
				'in', 'is', 'like', 'between', 'exists', 'case', 'when', 'then', 'else', 'end',
				'union', 'all', 'primary', 'key', 'foreign', 'references', 'unique', 'default',
				'constraint', 'begin', 'commit', 'rollback']
			types:            ['int', 'integer', 'bigint', 'smallint', 'varchar', 'char', 'text',
				'boolean', 'bool', 'float', 'double', 'decimal', 'numeric', 'date', 'time', 'timestamp',
				'blob', 'json', 'uuid']
			constants:        ['null', 'true', 'false']
			builtins:         ['count', 'sum', 'avg', 'min', 'max', 'coalesce', 'now', 'cast',
				'lower', 'upper', 'length', 'substring']
			line_comments:    ['--']
			block_comment_st: '/*'
			block_comment_en: '*/'
			case_insensitive: true
		})
	}
}

pub struct VLexer {
	CodeLexer
}

// VLexer.new creates a lexer for the V language.
pub fn VLexer.new() VLexer {
	return VLexer{
		CodeLexer: CodeLexer.new(CodeLexerConfig{
			lang_name:        'V'
			lang_aliases:     ['v', 'vlang']
			keywords:         ['as', 'asm', 'assert', 'atomic', 'break', 'const', 'continue', 'defer',
				'else', 'enum', 'fn', 'for', 'go', 'goto', 'if', 'import', 'in', 'interface', 'is',
				'isreftype', 'lock', 'match', 'module', 'mut', 'or', 'pub', 'return', 'rlock',
				'select', 'shared', 'sizeof', 'spawn', 'static', 'struct', 'type', 'typeof', 'union',
				'unsafe', 'volatile', '__offsetof']
			types:            ['bool', 'string', 'rune', 'i8', 'i16', 'i32', 'int', 'i64', 'isize',
				'u8', 'byte', 'u16', 'u32', 'u64', 'usize', 'f32', 'f64', 'voidptr', 'charptr',
				'byteptr', 'any']
			constants:        ['true', 'false', 'none', 'nil']
			builtins:         ['println', 'print', 'eprintln', 'eprint', 'panic', 'error', 'dump',
				'exit']
			line_comments:    ['//']
			block_comment_st: '/*'
			block_comment_en: '*/'
			backtick_strings: true
		})
	}
}
