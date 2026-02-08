AddCSLuaFile()

DEFINE_BASECLASS( "pw_base_usable" )

ENT.PrintName   = "#pw_paper"
ENT.Category    = "#spawnmenu.category.paperwork"
ENT.Spawnable   = true
ENT.PhysicsSounds = true

if SERVER then
    ENT.Model = Model( "models/interior/office/clipboard_paper.mdl" )
else
    local material = CreateMaterial( "pw_base_usable.Editor", "UnlitGeneric", {
        ["$basetexture"] = "models/conred/office/list"
    } )
 
    ENT.HTMLRender = {
        Width = 8.95, Height = 13.08,

        Position    = Vector( 0.2, 0, 0 ),
        Angle       = Angle( -90, 0, 180 )
    }

    ENT.Editor = {
        PaintBackground = function( pnl, w, h )
            surface.SetDrawColor( 255, 255, 255 )
            surface.SetMaterial( material )
            surface.DrawTexturedRect( 0, 0, w, h )
        end
    } 
end


function ENT:Initialize()
    BaseClass.Initialize( self )

    if SERVER then
        self:SetCollisionGroup( COLLISION_GROUP_PASSABLE_DOOR )
    end
end


function ENT:CanProperty( ply, property )
    if property == "skin" then return false end

    return true
end