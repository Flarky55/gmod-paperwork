local KEY = "pw_html_renderable.HTML"

ENT.Type = "anim"

ENT.Author      = "Flarky"
ENT.Spawnable   = false


function ENT:SetHTML( content )
    self:SetNW3Var( "HTML", content )
end

function ENT:GetHTML()
    return self:GetNW3Var( "HTML" )
end