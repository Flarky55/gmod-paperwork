local ENTITY = FindMetaTable( "Entity" )


if SERVER then
    util.AddNetworkString( "ENTITY.SendUse" )

    function ENTITY:SendUse( recipients )
        net.Start( "ENTITY.SendUse" )
            net.WriteEntity( self )
        net.Send( recipients )
    end
else
    net.Receive( "ENTITY.SendUse", function()
        local ent = net.ReadEntity()
        if not IsValid( ent ) then return end

        ent:Use()
    end )
end