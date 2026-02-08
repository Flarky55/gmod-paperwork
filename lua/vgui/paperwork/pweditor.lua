local PANEL = {}

DEFINE_BASECLASS( "DFrame" )


AccessorFunc( PANEL, "m_iStyleType", "StyleType", FORCE_NUMBER )
AccessorFunc( PANEL, "m_iOrientation", "Orientation", FORCE_NUMBER )
AccessorFunc( PANEL, "m_sOriginalHTML", "OriginalHTML", FORCE_STRING )
AccessorFunc( PANEL, "m_pHTML", "HTMLPanel" )

function PANEL:SetHTMLPanel( pnl )
    self.m_pHTML = pnl

    local view = self:GetViewPanel()
    view:SetContentSize( pnl:GetSize() )
    view:SetMaterial( pnl:GetHTMLMaterial() )
end

function PANEL:SetEditText( text )
    self.m_pTextEntry:SetText( text )
end

function PANEL:GetEditText()
    return self.m_pTextEntry:GetText()
end

function PANEL:GetViewPanel()
    return self.m_pView
end


function PANEL:Init()
    self:MakePopup()
    self:SetTitle( "#paperwork.editor.title" )
    self:SetSize( 720, 480 )
    self:Center()

    local view = self:Add( "PWView" )
    self.m_pView = view

    local controls = self:Add( "DPanel" )
    do
        -- Would be nice to make better text editor
        local textentry = controls:Add( "DTextEntry" )
        textentry:Dock( FILL )
        textentry:SetMultiline( true )
        textentry:SetDrawLanguageID( false )
        textentry:SetUpdateOnType( true )
        textentry.OnValueChange = function( s, value )
            local html = self:GetHTMLPanel()
            if not IsValid( html ) then return end

            html:SetHTML( paperwork.MarkdownToHTML( value, self:GetStyleType() ) )
        end
        self.m_pTextEntry = textentry

        local button_apply = controls:Add( "DButton" )
        button_apply:Dock( BOTTOM )
        button_apply:SetText( "#paperwork.editor.apply" )
        button_apply.DoClick = function()
            self:OnApply()

            self._removeByApply = true 
            self:Close()
        end
    end

    local divider = self:Add( "DHorizontalDivider" )
    divider:Dock( FILL )
    divider:SetLeft( view )
    divider:SetRight( controls )
    self.m_pDivider = divider
end

function PANEL:PerformLayout( w, h )
    BaseClass.PerformLayout( self, w, h )

    -- divide panels exactly at the middle
    local divider = self.m_pDivider
    if divider ~= nil then
        local width = (divider:GetWide() - divider:GetDividerWidth()) * .5

        divider:SetLeftWidth( width )
    end
end


function PANEL:OnRemove()
    if self._removeByApply then return end

    local html = self:GetHTMLPanel()
    if not IsValid( html ) then return end

    html:SetHTML( self:GetOriginalHTML() )
end

function PANEL:OnApply()
    -- Override
end


vgui.Register( "PWEditor", PANEL, "DFrame" )