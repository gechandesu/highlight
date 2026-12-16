module highlight

// builtin_themes returns all 9 built-in themes.
pub fn builtin_themes() []Theme {
	return [
		Theme.default(),
		Theme.bw(),
		Theme.sas(),
		Theme.staroffice(),
		Theme.xcode(),
		Theme.monokai(),
		Theme.lightbulb(),
		Theme.github_dark(),
		Theme.rrt(),
	]
}

// Theme.default returns the "default" theme.
pub fn Theme.default() Theme {
	return Theme{
		name:       'default'
		background: '#f8f8f8'
		foreground: '#222222'
		styles:     {
			TokenType.comment:        StyleEntry{ color: '#3d7b7b', italic: true }
			.comment_preproc:         StyleEntry{ color: '#9c6500' }
			.keyword:                 StyleEntry{ color: '#008000', bold: true }
			.keyword_type:            StyleEntry{ color: '#b00040' }
			.keyword_constant:        StyleEntry{ color: '#008000', bold: true }
			.operator:                StyleEntry{ color: '#666666' }
			.name_builtin:            StyleEntry{ color: '#008000' }
			.name_function:           StyleEntry{ color: '#0000ff' }
			.name_class:              StyleEntry{ color: '#0000ff', bold: true }
			.name_tag:                StyleEntry{ color: '#008000', bold: true }
			.name_attribute:          StyleEntry{ color: '#687822' }
			.name_variable:           StyleEntry{ color: '#19177c' }
			.name_decorator:          StyleEntry{ color: '#aa22ff' }
			.literal_string:          StyleEntry{ color: '#ba2121' }
			.literal_number:          StyleEntry{ color: '#666666' }
			.generic_deleted:         StyleEntry{ color: '#a00000' }
			.generic_inserted:        StyleEntry{ color: '#008400' }
			.generic_heading:         StyleEntry{ color: '#000080', bold: true }
			.generic_subheading:      StyleEntry{ color: '#800080', bold: true }
			.error:                   StyleEntry{ color: '#ff0000' }
		}
	}
}

// Theme.bw returns the "bw" (black and white) theme.
pub fn Theme.bw() Theme {
	return Theme{
		name:       'bw'
		background: '#ffffff'
		foreground: '#000000'
		styles:     {
			TokenType.comment:        StyleEntry{ italic: true }
			.comment_preproc:         StyleEntry{}
			.keyword:                 StyleEntry{ bold: true }
			.keyword_type:            StyleEntry{}
			.keyword_constant:        StyleEntry{ bold: true }
			.name_class:              StyleEntry{ bold: true }
			.name_tag:                StyleEntry{ bold: true }
			.literal_string:          StyleEntry{ italic: true }
			.generic_heading:         StyleEntry{ bold: true }
			.generic_subheading:      StyleEntry{ bold: true }
			.error:                   StyleEntry{ underline: true }
		}
	}
}

// Theme.sas returns the "sas" theme.
pub fn Theme.sas() Theme {
	return Theme{
		name:       'sas'
		background: '#ffffff'
		foreground: '#000000'
		styles:     {
			TokenType.comment:        StyleEntry{ color: '#008800', italic: true }
			.comment_preproc:         StyleEntry{ color: '#008800', italic: true }
			.keyword:                 StyleEntry{ color: '#2c2cff' }
			.keyword_type:            StyleEntry{ color: '#2c2cff' }
			.keyword_constant:        StyleEntry{ color: '#2c2cff', bold: true }
			.name_builtin:            StyleEntry{ color: '#2c2cff' }
			.name_function:           StyleEntry{ color: '#2c2cff', bold: true }
			.name_class:              StyleEntry{ color: '#2c2cff', bold: true }
			.name_tag:                StyleEntry{ color: '#2c2cff' }
			.name_attribute:          StyleEntry{ color: '#2c2cff' }
			.name_variable:           StyleEntry{ color: '#2c2cff', bold: true }
			.literal_string:          StyleEntry{ color: '#800080' }
			.literal_number:          StyleEntry{ color: '#2e8b57', bold: true }
			.generic_deleted:         StyleEntry{ color: '#d30202' }
			.generic_inserted:        StyleEntry{ color: '#008800' }
			.generic_heading:         StyleEntry{ color: '#2c2cff', bold: true }
			.generic_subheading:      StyleEntry{ color: '#2c2cff', bold: true }
			.error:                   StyleEntry{ color: '#a61717', background: '#e3d2d2' }
		}
	}
}

// Theme.staroffice returns the "staroffice" theme.
pub fn Theme.staroffice() Theme {
	return Theme{
		name:       'staroffice'
		background: '#ffffff'
		foreground: '#000000'
		styles:     {
			TokenType.comment:        StyleEntry{ color: '#696969' }
			.comment_preproc:         StyleEntry{ color: '#696969' }
			.keyword:                 StyleEntry{ color: '#000080' }
			.keyword_type:            StyleEntry{ color: '#000080' }
			.keyword_constant:        StyleEntry{ color: '#000080' }
			.operator:                StyleEntry{ color: '#000080' }
			.name_builtin:            StyleEntry{ color: '#008000' }
			.name_function:           StyleEntry{ color: '#008000' }
			.name_class:              StyleEntry{ color: '#008000' }
			.name_tag:                StyleEntry{ color: '#000080' }
			.name_attribute:          StyleEntry{ color: '#008000' }
			.name_variable:           StyleEntry{ color: '#008000' }
			.literal_string:          StyleEntry{ color: '#ee0000' }
			.literal_number:          StyleEntry{ color: '#ee0000' }
			.generic_deleted:         StyleEntry{ color: '#ee0000' }
			.generic_inserted:        StyleEntry{ color: '#008000' }
			.generic_heading:         StyleEntry{ color: '#000080', bold: true }
			.error:                   StyleEntry{ color: '#ee0000' }
		}
	}
}

// Theme.xcode returns the "xcode" theme.
pub fn Theme.xcode() Theme {
	return Theme{
		name:       'xcode'
		background: '#ffffff'
		foreground: '#000000'
		styles:     {
			TokenType.comment:        StyleEntry{ color: '#177500' }
			.comment_preproc:         StyleEntry{ color: '#633820' }
			.keyword:                 StyleEntry{ color: '#a90d91' }
			.keyword_type:            StyleEntry{ color: '#a90d91' }
			.keyword_constant:        StyleEntry{ color: '#a90d91' }
			.operator:                StyleEntry{ color: '#000000' }
			.name_builtin:            StyleEntry{ color: '#a90d91' }
			.name_function:           StyleEntry{ color: '#000000' }
			.name_class:              StyleEntry{ color: '#3f6e75' }
			.name_tag:                StyleEntry{ color: '#000000' }
			.name_attribute:          StyleEntry{ color: '#836c28' }
			.name_variable:           StyleEntry{ color: '#000000' }
			.name_decorator:          StyleEntry{ color: '#000000' }
			.literal_string:          StyleEntry{ color: '#c41a16' }
			.literal_number:          StyleEntry{ color: '#1c01ce' }
			.generic_deleted:         StyleEntry{ color: '#c41a16' }
			.generic_inserted:        StyleEntry{ color: '#177500' }
			.generic_heading:         StyleEntry{ color: '#a90d91', bold: true }
			.error:                   StyleEntry{ color: '#000000' }
		}
	}
}

// Theme.monokai returns the "monokai" theme.
pub fn Theme.monokai() Theme {
	return Theme{
		name:       'monokai'
		background: '#272822'
		foreground: '#f8f8f2'
		styles:     {
			TokenType.comment:        StyleEntry{ color: '#959077' }
			.comment_preproc:         StyleEntry{ color: '#959077' }
			.keyword:                 StyleEntry{ color: '#66d9ef' }
			.keyword_type:            StyleEntry{ color: '#66d9ef' }
			.keyword_constant:        StyleEntry{ color: '#66d9ef' }
			.operator:                StyleEntry{ color: '#ff4689' }
			.punctuation:             StyleEntry{ color: '#f8f8f2' }
			.name_builtin:            StyleEntry{ color: '#f8f8f2' }
			.name_function:           StyleEntry{ color: '#a6e22e' }
			.name_class:              StyleEntry{ color: '#a6e22e' }
			.name_tag:                StyleEntry{ color: '#ff4689' }
			.name_attribute:          StyleEntry{ color: '#a6e22e' }
			.name_variable:           StyleEntry{ color: '#f8f8f2' }
			.name_decorator:          StyleEntry{ color: '#a6e22e' }
			.literal_string:          StyleEntry{ color: '#e6db74' }
			.literal_number:          StyleEntry{ color: '#ae81ff' }
			.generic_deleted:         StyleEntry{ color: '#ff4689' }
			.generic_inserted:        StyleEntry{ color: '#a6e22e' }
			.generic_heading:         StyleEntry{ color: '#f8f8f2', bold: true }
			.generic_subheading:      StyleEntry{ color: '#959077' }
			.error:                   StyleEntry{ color: '#ed007e', background: '#1e0010' }
		}
	}
}

// Theme.lightbulb returns the "lightbulb" theme.
pub fn Theme.lightbulb() Theme {
	return Theme{
		name:       'lightbulb'
		background: '#1d2331'
		foreground: '#d4d2c8'
		styles:     {
			TokenType.comment:        StyleEntry{ color: '#7e8aa1', italic: true }
			.comment_preproc:         StyleEntry{ color: '#ffad66' }
			.keyword:                 StyleEntry{ color: '#ffad66' }
			.keyword_type:            StyleEntry{ color: '#73d0ff' }
			.keyword_constant:        StyleEntry{ color: '#ffad66' }
			.operator:                StyleEntry{ color: '#f29e74' }
			.punctuation:             StyleEntry{ color: '#d4d2c8' }
			.name_builtin:            StyleEntry{ color: '#ffd173' }
			.name_function:           StyleEntry{ color: '#ffd173' }
			.name_class:              StyleEntry{ color: '#73d0ff' }
			.name_tag:                StyleEntry{ color: '#5ccfe6' }
			.name_attribute:          StyleEntry{ color: '#ffd173' }
			.name_variable:           StyleEntry{ color: '#d4d2c8' }
			.name_decorator:          StyleEntry{ color: '#ffd173', bold: true, italic: true }
			.literal_string:          StyleEntry{ color: '#d5ff80' }
			.literal_number:          StyleEntry{ color: '#dfbfff' }
			.generic_deleted:         StyleEntry{ color: '#f88f7f' }
			.generic_inserted:        StyleEntry{ color: '#6ad4af' }
			.generic_heading:         StyleEntry{ color: '#d4d2c8', bold: true }
			.error:                   StyleEntry{ color: '#f88f7f', underline: true }
		}
	}
}

// Theme.github_dark returns the "github-dark" theme.
pub fn Theme.github_dark() Theme {
	return Theme{
		name:       'github-dark'
		background: '#0d1117'
		foreground: '#e6edf3'
		styles:     {
			TokenType.comment:        StyleEntry{ color: '#8b949e', italic: true }
			.comment_preproc:         StyleEntry{ color: '#8b949e', bold: true, italic: true }
			.keyword:                 StyleEntry{ color: '#ff7b72' }
			.keyword_type:            StyleEntry{ color: '#ff7b72' }
			.keyword_constant:        StyleEntry{ color: '#79c0ff' }
			.operator:                StyleEntry{ color: '#ff7b72', bold: true }
			.punctuation:             StyleEntry{ color: '#e6edf3' }
			.name_builtin:            StyleEntry{ color: '#e6edf3' }
			.name_function:           StyleEntry{ color: '#d2a8ff', bold: true }
			.name_class:              StyleEntry{ color: '#f0883e', bold: true }
			.name_tag:                StyleEntry{ color: '#7ee787' }
			.name_attribute:          StyleEntry{ color: '#e6edf3' }
			.name_variable:           StyleEntry{ color: '#79c0ff' }
			.name_decorator:          StyleEntry{ color: '#d2a8ff', bold: true }
			.literal_string:          StyleEntry{ color: '#a5d6ff' }
			.literal_number:          StyleEntry{ color: '#a5d6ff' }
			.generic_deleted:         StyleEntry{ color: '#ffa198', background: '#490202' }
			.generic_inserted:        StyleEntry{ color: '#56d364', background: '#0f5323' }
			.generic_heading:         StyleEntry{ color: '#79c0ff', bold: true }
			.generic_subheading:      StyleEntry{ color: '#79c0ff' }
			.error:                   StyleEntry{ color: '#f85149' }
		}
	}
}

// Theme.rrt returns the "rrt" theme.
pub fn Theme.rrt() Theme {
	return Theme{
		name:       'rrt'
		background: '#000000'
		foreground: '#f8f8f2'
		styles:     {
			TokenType.comment:        StyleEntry{ color: '#00ff00' }
			.comment_preproc:         StyleEntry{ color: '#e5e5e5' }
			.keyword:                 StyleEntry{ color: '#ff0000' }
			.keyword_type:            StyleEntry{ color: '#ee82ee' }
			.keyword_constant:        StyleEntry{ color: '#ff0000' }
			.name_builtin:            StyleEntry{ color: '#ee82ee' }
			.name_function:           StyleEntry{ color: '#ffff00' }
			.name_class:              StyleEntry{ color: '#ee82ee' }
			.name_tag:                StyleEntry{ color: '#ff0000' }
			.name_attribute:          StyleEntry{ color: '#eedd82' }
			.name_variable:           StyleEntry{ color: '#eedd82' }
			.literal_string:          StyleEntry{ color: '#87ceeb' }
			.literal_number:          StyleEntry{ color: '#ff00ff' }
			.generic_deleted:         StyleEntry{ color: '#ff0000' }
			.generic_inserted:        StyleEntry{ color: '#00ff00' }
			.generic_heading:         StyleEntry{ color: '#ffff00', bold: true }
			.error:                   StyleEntry{ color: '#ff0000' }
		}
	}
}
