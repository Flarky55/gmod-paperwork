AddCSLuaFile()

DEFINE_BASECLASS( "pw_html_renderable" )

ENT.Editable = true

ENT.StyleType = paperwork.STYLE.HANDWRITTEN

if CLIENT then
    ENT.Editor = {
        PaintBackground = function( pnl, w, h )
            surface.SetDrawColor( 255, 255, 255 )
            surface.DrawRect( 0, 0, w, h )
        end
    }
end


-- TODO: strict text length
function ENT:SetEditText( text )
    self:SetNW3Var( "EditText", text )

    if SERVER then
        duplicator.StoreEntityModifier( self, "pw_base_usable.EditText", { text } )
    end

    self:SetHTML( paperwork.MarkdownToHTML( text, self:GetStyleType() ) )
end

function ENT:GetEditText()
    return self:GetNW3Var( "EditText", "" )
end


function ENT:SetupDataTables()
    self:NetworkVar( "Bool", "Editable",    { KeyName = "editable",     Edit = { type = "Bool", order = 1 } } )
    self:NetworkVar( "Int", "Orientation",  { KeyName = "orientation",  Edit = { type = "Int",  order = 2, min = 0, max = 1 } } )
    self:NetworkVar( "Int", "StyleType",    { KeyName = "style",        Edit = { type = "Int",  order = 3, min = 0, max = 2 } } )

    if CLIENT then
        self:NetworkVarNotify( "Orientation", function( s, _, oldValue, newValue )
            if oldValue ~= newValue then
                s:OnOrientationChanged( newValue )
            end
        end ) 
    end
end

function ENT:Initialize()
    BaseClass.Initialize( self )

    self:SetEditable( true )
    self:SetStyleType( self.StyleType )
    
    if SERVER then
        self:SetModel( self.Model )
        self:SetUseType( SIMPLE_USE )
        self:PhysicsInit( SOLID_VPHYSICS )
        
        self:PhysWake()
    end
end


if CLIENT then
    function ENT:OnOrientationChanged( newOrientation )
        local w, h = self.HTMLRender.Width, self.HTMLRender.Height
        local rotation = 0
        
        if newOrientation == paperwork.ORIENTATION.ALBUM then
            w, h = h, w
            rotation = 90
        end

        self:SetHTMLRenderSize( w, h )
        self:SetHTMLRenderRotation( rotation )
        
        self:ApplyHTMLRenderSize()
    end
end


if SERVER then

    function ENT:Use( activator )
        if not activator:IsPlayer() then return end

        self:SendUse( activator )
    end


    util.AddNetworkString( "pw_base_usable.Edit" )

    net.Receive( "pw_base_usable.Edit", function( _, ply )
        local ent = net.ReadEntity()
        if not IsValid( ent )
            or not scripted_ents.IsBasedOn( ent:GetClass(), "pw_base_usable" )
            or not ent:GetEditable()
            or ent:GetPos():DistToSqr( ply:GetPos() ) > 128^2
        then return end

        local text = net.ReadCompressedData()

        ent:SetEditText( text )
    end )

else

    function ENT:Use()
        if self:GetEditable() then
            local editor = vgui.Create( "PWEditor" )
            editor:SetOrientation( self:GetOrientation() )
            editor:SetStyleType( self:GetStyleType() )
            editor:SetHTMLPanel( self:GetHTMLPanel() )
            editor:SetOriginalHTML( self:GetHTML() )
            editor:SetEditText( self:GetEditText() )
            editor.OnApply = function( s )
                net.Start( "pw_base_usable.Edit" )
                    net.WriteEntity( self )
                    net.WriteCompressedData( s:GetEditText() )
                net.SendToServer()
            end

            local view = editor:GetViewPanel()
            view.PaintBackground = self.Editor.PaintBackground

            self.m_pFrame = editor
        else
            local html = self:GetHTMLPanel()

            local frame = vgui.Create( "DFrame" )
            frame:MakePopup()
            frame:SetTitle( "#paperwork.view.title" )
            frame:SetSize( 480, 480 )
            frame:Center()
            
            local view = frame:Add( "PWView" )
            view:Dock( FILL )
            view:SetContentSize( html:GetSize() )
            view:SetMaterial( html:GetHTMLMaterial() )
            view.PaintBackground = self.Editor.PaintBackground

            self.m_pFrame = frame
        end
    end


    function ENT:OnRemove( fullUpdate )
        BaseClass.OnRemove( self, fullUpdate )

        if fullUpdate then return end

        local frame = self.m_pFrame
        if IsValid( frame ) then
            frame:Remove()
        end
    end

end


if SERVER then
    duplicator.RegisterEntityModifier( "pw_base_usable.EditText", function( ply, ent, data )
        ent:SetEditText( data[1] )
    end )
end