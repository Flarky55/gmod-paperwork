ENT.Type = "anim"

ENT.Author      = "Flarky"
ENT.Spawnable   = false


function ENT:Initialize()
    if SERVER then
        self:SetModel( self.Model )
        self:PhysicsInit( SOLID_VPHYSICS )

        if WireLib then
            WireLib.CreateInputs( self, {
                "Text [STRING]", "PrintClk"
            } )

            WireLib.CreateOutputs( self, {
                "IsPrinting"
            } )
        end   
    end
end