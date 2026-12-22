-- gruber-vis
-- by theidioticdev
-- Gruber is by John Gruber, darker variant by

local lexers = vis.lexers

local colors = {
    ['gruber-darker-fg']        = '#e4e4ef',
    ['gruber-darker-fg+1']      = '#f4f4ff',
    ['gruber-darker-fg+2']      = '#f5f5f5',
    ['gruber-darker-white']     = '#ffffff',
    ['gruber-darker-black']     = '#000000',
    ['gruber-darker-bg-1']      = '#101010',
    ['gruber-darker-bg']        = '#181818',
    ['gruber-darker-bg+1']      = '#282828',
    ['gruber-darker-bg+2']      = '#453d41',
    ['gruber-darker-bg+3']      = '#484848',
    ['gruber-darker-bg+4']      = '#52494e',
    ['gruber-darker-red-1']     = '#c73c3f',
    ['gruber-darker-red']       = '#f43841',
    ['gruber-darker-red+1']     = '#ff4f58',
    ['gruber-darker-green']     = '#73c936',
    ['gruber-darker-yellow']    = '#ffdd33',
    ['gruber-darker-brown']     = '#cc8c3c',
    ['gruber-darker-quartz']    = '#95a99f',
    ['gruber-darker-niagara-2'] = '#303540',
    ['gruber-darker-niagara-1'] = '#565f73',
    ['gruber-darker-niagara']   = '#96a6c8',
    ['gruber-darker-wisteria']  = '#9e95c7',
}

lexers.colors = colors

local fg = ',fore:' .. colors['gruber-darker-fg'] .. ','
local bg = ',back:' .. colors['gruber-darker-bg'] .. ','

lexers.STYLE_DEFAULT     = bg .. fg
lexers.STYLE_NOTHING     = bg
lexers.STYLE_CLASS       = 'fore:' .. colors['gruber-darker-quartz']
lexers.STYLE_CODE        = 'fore:' .. colors['gruber-darker-niagara']
lexers.STYLE_COMMENT     = 'fore:' .. colors['gruber-darker-niagara-1'] .. ',italics'
lexers.STYLE_CONSTANT    = 'fore:' .. colors['gruber-darker-quartz']
lexers.STYLE_DEFINITION  = 'fore:' .. colors['gruber-darker-yellow']
lexers.STYLE_ERROR       = 'fore:' .. colors['gruber-darker-red'] .. ',italics'
lexers.STYLE_FUNCTION   = 'fore:' .. colors['gruber-darker-niagara']
lexers.STYLE_KEYWORD    = 'fore:' .. colors['gruber-darker-yellow']
lexers.STYLE_LABEL      = 'fore:' .. colors['gruber-darker-quartz']
lexers.STYLE_NUMBER     = 'fore:' .. colors['gruber-darker-wisteria']
lexers.STYLE_OPERATOR   = 'fore:' .. colors['gruber-darker-fg']
lexers.STYLE_REGEX      = 'fore:' .. colors['gruber-darker-green']
lexers.STYLE_STRING     = 'fore:' .. colors['gruber-darker-green']
lexers.STYLE_PREPROCESSOR = 'fore:' .. colors['gruber-darker-quartz']
lexers.STYLE_TAG        = 'fore:' .. colors['gruber-darker-quartz']
lexers.STYLE_TYPE       = 'fore:' .. colors['gruber-darker-quartz']
lexers.STYLE_VARIABLE   = 'fore:' .. colors['gruber-darker-fg']
lexers.STYLE_WHITESPACE = 'fore:' .. colors['gruber-darker-bg+2']
lexers.STYLE_EMBEDDED   = 'fore:' .. colors['gruber-darker-brown']
lexers.STYLE_IDENTIFIER = 'fore:' .. colors['gruber-darker-fg']

lexers.STYLE_LINENUMBER     = 'fore:' .. colors['gruber-darker-bg+4'] .. ',back:' .. colors['gruber-darker-bg']
lexers.STYLE_CURSOR         = 'fore:' .. colors['gruber-darker-bg'] .. ',back:' .. colors['gruber-darker-fg']
lexers.STYLE_CURSOR_PRIMARY = 'fore:' .. colors['gruber-darker-bg'] .. ',back:' .. colors['gruber-darker-fg']
lexers.STYLE_CURSOR_LINE    = 'back:' .. colors['gruber-darker-bg+1']
lexers.STYLE_COLOR_COLUMN   = 'back:' .. colors['gruber-darker-bg+1']
lexers.STYLE_SELECTION      = 'back:' .. colors['gruber-darker-bg+2']
lexers.STYLE_STATUS         = 'fore:' .. colors['gruber-darker-fg'] .. ',back:' .. colors['gruber-darker-bg+1']
lexers.STYLE_STATUS_FOCUSED = 'fore:' .. colors['gruber-darker-yellow'] .. ',back:' .. colors['gruber-darker-bg+1']
lexers.STYLE_SEPARATOR      = lexers.STYLE_DEFAULT
lexers.STYLE_INFO           = 'fore:default,back:default,bold'
lexers.STYLE_EOF            = ''
