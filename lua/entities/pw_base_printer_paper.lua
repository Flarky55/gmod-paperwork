AddCSLuaFile()

DEFINE_BASECLASS( "pw_base_printer" )

ENT.Spawnable       = false
ENT.PhysicsSounds   = true

if SERVER then
    ENT.Model = Model( "models/props_c17/consolebox01a.mdl" )
end