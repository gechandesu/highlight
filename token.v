module highlight

// TokenType represents the semantic category of a highlighted token.
pub enum TokenType {
	text
	whitespace
	keyword
	keyword_type
	keyword_constant
	name_builtin
	name_function
	name_class
	name_tag
	name_attribute
	name_variable
	name_decorator
	literal_string
	literal_number
	operator
	punctuation
	comment
	comment_preproc
	generic_deleted
	generic_inserted
	generic_heading
	generic_subheading
	error
}

// Token is a single lexical unit produced by a Lexer.
pub struct Token {
pub:
	typ   TokenType
	value string
}

// css_class returns the short Pygments-compatible CSS class suffix for a TokenType.
pub fn (t TokenType) css_class() string {
	return match t {
		.text { '' }
		.whitespace { 'w' }
		.keyword { 'k' }
		.keyword_type { 'kt' }
		.keyword_constant { 'kc' }
		.name_builtin { 'nb' }
		.name_function { 'nf' }
		.name_class { 'nc' }
		.name_tag { 'nt' }
		.name_attribute { 'na' }
		.name_variable { 'nv' }
		.name_decorator { 'nd' }
		.literal_string { 's' }
		.literal_number { 'm' }
		.operator { 'o' }
		.punctuation { 'p' }
		.comment { 'c' }
		.comment_preproc { 'cp' }
		.generic_deleted { 'gd' }
		.generic_inserted { 'gi' }
		.generic_heading { 'gh' }
		.generic_subheading { 'gu' }
		.error { 'err' }
	}
}
