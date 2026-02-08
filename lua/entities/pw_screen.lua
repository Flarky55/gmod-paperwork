AddCSLuaFile()

DEFINE_BASECLASS( "pw_base_usable" )

ENT.PrintName   = "#pw_screen"
ENT.Category    = "#spawnmenu.category.paperwork"
ENT.Spawnable   = true
ENT.PhysicsSounds = true

ENT.StyleType = paperwork.STYLE.DOCUMENT

if SERVER then
    ENT.Model = Model( "models/props_phx/rt_screen.mdl" )
else
    ENT.HTMLRender = {
        MaterialShader = "UnlitGeneric",
        Width = 55.7, Height = 32.25,

        Position    = Vector( 6, 0, 19 ),
        Angle       = Angle( -90, 0, 180 )
    }
end