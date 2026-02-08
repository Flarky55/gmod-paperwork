local PushModelMatrix, PopModelMatrix = cam.PushModelMatrix, cam.PopModelMatrix
local SetDrawColor, SetMaterial, DrawTexturedRect = surface.SetDrawColor, surface.SetMaterial, surface.DrawTexturedRect

local ZOOM_STEP, ZOOM_MIN, ZOOM_MAX = 0.1, 0.3, 3.0


local PANEL = {}

DEFINE_BASECLASS( "DPanPanel" )


AccessorFunc( PANEL, "m_fZoom", "Zoom", FORCE_NUMBER )
AccessorFunc( PANEL, "m_Material", "Material" )

function PANEL:SetZoom( zoom )
    self.m_fZoom = zoom

    self:ApplyZoom()
end

function PANEL:SetMaterial( material )
    self.m_Material = material
end

function PANEL:SetContentSize( w, h )
    self.m_iContentWidth    = w
    self.m_iContentHeight   = h

    self:ApplyZoom()
end

function PANEL:GetContentSize()
    return self.m_iContentWidth, self.m_iContentHeight
end


function PANEL:Init()
    self:SetContentSize( 32, 32 )
    self:SetZoom( 1.0 )

    local content = self:Add( "Panel" )
    content:SetMouseInputEnabled( false )
    content.Paint = function( s, w, h )
        self:PaintBackground( w, h )
        self:PaintContent( w, h )
    end
    self.m_pContent = content
end

-- TODO: less strict movement
-- function PANEL:PerformLayout()

-- end

function PANEL:OnSizeChanged( w, h )
    self:FitContent()
end

function PANEL:PaintContent( w, h )
    local material = self:GetMaterial()
    if material == nil then return end

    local zoom = self:GetZoom()
    local w = material:Width() * zoom
    local h = material:Height() * zoom

    SetDrawColor( 255, 255, 255 )
    SetMaterial( material )
    DrawTexturedRect( 0, 0, w, h )
end

function PANEL:PaintBackground( w, h )
    -- Override
end


function PANEL:ApplyZoom()
    local content = self.m_pContent
    if content == nil then return end

    local zoom = self:GetZoom()
    local w, h = self:GetContentSize()
    
    content:SetSize( w * zoom, h * zoom )
end

function PANEL:FitContent()
    local content = self.m_pContent
    if content == nil then return end

    local pw, ph = self:GetSize()
    local dw, dh = self:GetContentSize()

    local zoomX = pw / dw
    local zoomY = ph / dh

    self:SetZoom( math.min( zoomX, zoomY ) )
    self:CenterContent()
end

function PANEL:CenterContent()
    local content = self.m_pContent
    if content == nil then return end

    local pw, ph = self:GetSize()
    local cw, ch = content:GetSize()

    local x = (pw - cw) * 0.5
    local y = (ph - ch) * 0.5

    self:GetCanvas():SetPos( x, y )
end


function PANEL:OnMouseWheeled( scrollDelta )    
    local scaleOld = self:GetZoom()
    local scaleNew = math.Clamp( scaleOld + math.Round( scrollDelta * ZOOM_STEP, 1 ), ZOOM_MIN, ZOOM_MAX )

    self:SetZoom( scaleNew )


    local canvas = self:GetCanvas()
    
    local mx, my = self:CursorPos()
    local cx, cy = canvas:GetPos()

    local x = mx - ( mx - cx ) * ( scaleNew / scaleOld )
    local y = my - ( my - cy ) * ( scaleNew / scaleOld )

    canvas:SetPos( x, y )
end


vgui.Register( "PWView", PANEL, "DPanPanel" )