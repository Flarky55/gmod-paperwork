if CLIENT then
    
    hook.Add( "PopulateToolMenu", "PaperWork", function()    
        local CVAR_HTML_RENDER_RESOLUTION    = GetConVar( "pw_html_render_resolution" )
        local CVAR_HTML_RENDER_DISTANCE      = GetConVar( "pw_html_render_distance" )
        
        spawnmenu.AddToolMenuOption( "Utilities", "User", "PaperWorkCLSettings", "#spawnmenu.utilities.paperwork", nil, nil, function( cpanel )
            cpanel:NumSlider( "#paperwork.settings.resolution", CVAR_HTML_RENDER_RESOLUTION:GetName(), CVAR_HTML_RENDER_RESOLUTION:GetMin(), CVAR_HTML_RENDER_RESOLUTION:GetMax(), 0 )
            cpanel:ControlHelp( "#paperwork.settings.resolution.help" )

            cpanel:NumSlider( "#paperwork.settings.limit", "", 0, 0 ):SetEnabled( false )
            cpanel:ControlHelp( "#paperwork.settings.limit.help" ):SetEnabled( false )

            cpanel:NumSlider( "#paperwork.settings.distance", CVAR_HTML_RENDER_DISTANCE:GetName(), CVAR_HTML_RENDER_DISTANCE:GetMin(), CVAR_HTML_RENDER_DISTANCE:GetMax(), 0 )
            cpanel:ControlHelp( "#paperwork.settings.distance.help" )
        end )

        spawnmenu.AddToolMenuOption( "Utilities", "Admin", "PaperWorkSVSettings", "#spawnmenu.utilities.paperwork", nil, nil, function( cpanel )
            cpanel:NumSlider( "#paperwork.settings.sent_limit", "", 0, 0 ):SetEnabled( false )
        end )
    end )

end