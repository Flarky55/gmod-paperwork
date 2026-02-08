local sub, gsub, format = string.sub, string.gsub, string.format


paperwork = paperwork or {}

local ORIENTATION = {
    PORTRAIT    = 0,
    ALBUM       = 1,
}
paperwork.ORIENTATION = ORIENTATION

local STYLE = {
    HANDWRITTEN         = 0,
    DOCUMENT            = 1,
    DOCUMENT_BLACKWHITE = 2,
}
paperwork.STYLE = STYLE

local PATTERN_HTMLTAG = "</?%s*([%w%-]+)[^>]*>"
local PATTERN_HANDWRITTEN_STYLE      = "(<[^>]-style%s*=%s*[\"'])(.-)([\"'].->)"
local PATTERN_HANDWRITTEN_FONTFAMILY = "font%-family%s*:[^;]*;?"

local REPLACE_FILTER_COMMON = {
    ["script"] = ""
}

local REPLACE_FILTER_HANDWRITTEN = {
    ["img"]     = "",
    ["code"]    = "",
    ["a"]       = "",
}

local HTML_COMMON = [[
<head>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Caveat:wght@500&display=swap" rel="stylesheet">
</head>
<style>
    body {
        word-wrap: break-word;
        overflow: hidden;
        user-select: none;
    }

    .sign {
        font-family: "Caveat", cursive;
        color: mediumblue;
    }

    [data-tooltip] {
        position: relative;
    }
    [data-tooltip]::after {
        visibility: hidden;
        padding: 5px;
        z-index: 10;
        position: absolute;
        left: 0;
        top: 100%%;
        
        background-color: black;
        color: white;
        border-radius: 6px;

        content: attr(data-tooltip);
        font-family: none;
        font-size: 14px;
    }
    [data-tooltip]:hover::after {
        visibility: visible;
    }
    %s
</style>
<body>
%s
</body>
]]

local Styles = {
    [STYLE.HANDWRITTEN] = {
        Stylesheet = "body {font-family: 'Caveat', cursive}",
        Format = function( text )
            text = gsub( text, PATTERN_HTMLTAG, REPLACE_FILTER_HANDWRITTEN )

            -- Remove "font-family" parameter
            return gsub( text, PATTERN_HANDWRITTEN_STYLE, function( before, style, after )
                style = gsub( style, PATTERN_HANDWRITTEN_FONTFAMILY, "" )
                
                -- TODO: remove style if empty

                return before .. style .. after
            end)
        end
    },
    [STYLE.DOCUMENT] = {
        Stylesheet = "body {font-family: none} img {width: 100%}",
    },
    [STYLE.DOCUMENT_BLACKWHITE] = {
        Stylesheet = "body {font-family: none; filter: grayscale(100%)} img {width: 100%}",
    },
}


function paperwork.MarkdownToHTML( text, styleType )
    local style = styleType and Styles[styleType] 

    -- Markdown to HTML
    text = markdown( text )

    -- Common filter
    text = gsub( text, PATTERN_HTMLTAG, REPLACE_FILTER_COMMON )

    if style then
        local styleFormat = style.Format

        if styleFormat then
            text = styleFormat( text )
        end
    end

    return format( HTML_COMMON, style and style.Stylesheet or "", text )
end