include( "includes/loader.lua" )
include( "includes/markdown.lua" )

if SERVER then
    loader.List( "includes/modules", {
        "deferred.lua",
        "map.lua",
        "pool.lua",
        "queue.lua",
    }, loader.REALM_CLIENT )
end

loader.List( "includes/extensions/paperwork", {
    "entity.lua",
    "net.lua",
    "net/messenger.lua",
    "net/nw3.lua",
}, loader.REALM_SHARED )

loader.List( "vgui/paperwork", {
    "pweditor.lua",
    "pwhtmlmaterial.lua",
    "pwview.lua",
}, loader.REALM_CLIENT )

loader.AutoList( "paperwork", {
    "sh_init.lua",
    "sh_settings.lua",
} )