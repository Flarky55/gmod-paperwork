local PANEL = {}


function PANEL:Init()
    self._hooks = {
        ["HTMLMaterialReady"]   = {},
        ["HTMLMaterialChanged"] = {},
    }

    self:SetPaintedManually( true )
    self:SetHTML( " " )

    hook.Add( "PreRender", self, function( s )
        if not s:IsEnabled() then return end

        s:UpdateHTMLTexture()

        local materialOld = s.__HTMLMaterial
        local materialNew = s:GetHTMLMaterial()

        if materialOld ~= materialNew then
            s.__HTMLMaterial = materialNew
            
            if materialOld == nil then
                s:OnHTMLMaterialReady( materialNew )
            else
                s:OnHTMLMaterialChanged( materialNew )
            end
        end 
    end )
end


function PANEL:AddCallback( hook, func )
    local funcs = self._hooks[hook]
    if funcs == nil then return end

    table.insert( funcs, func )
end

function PANEL:ClearCallbacks()
    for _, v in pairs( self._hooks ) do
        table.Empty( v )
    end
end

function PANEL:_RunCallback( hook, ... )
    local funcs = self._hooks[hook]
    if funcs == nil then return end

    for _, func in ipairs( funcs ) do
        func( self, ... )
    end
end


function PANEL:OnHTMLMaterialReady( material )
    self:_RunCallback( "HTMLMaterialReady", material )
end

function PANEL:OnHTMLMaterialChanged( material )
    self:_RunCallback( "HTMLMaterialChanged", material )
end


vgui.Register( "PWHTMLMaterial", PANEL, "HTML" )