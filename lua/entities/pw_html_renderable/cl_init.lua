--[[
    (?) Separate HTML Rendering from Entity
        What if we want to draw multiple screens on one entity
--]]

include( "shared.lua" )

require( "deferred" )
require( "pool" )


local META_ENTITY = FindMetaTable( "Entity" )
local META_VECTOR = FindMetaTable( "Vector" )

local GetPos, DrawModel = META_ENTITY.GetPos, META_ENTITY.DrawModel
local DistToSqr = META_VECTOR.DistToSqr
local PushModelMatrix, PopModelMatrix = cam.PushModelMatrix, cam.PopModelMatrix
local PushFilterMag, PopFilterMag, PushFilterMin, PopFilterMin = render.PushFilterMag, render.PopFilterMag, render.PushFilterMin, render.PopFilterMin
local SetMaterial, DrawQuadEasy = render.SetMaterial, render.DrawQuadEasy
local EyePos = EyePos

local MATERIAL_DATA = {
    ["$translucent"] = 1
}

local TEXFILTER_LINEAR = TEXFILTER.LINEAR

local CVAR_HTML_RENDER_RESOLUTION   = CreateClientConVar( "pw_html_render_resolution", 512, nil, nil, "Width of HTML panel and its texture.", 128, 2048 )
local CVAR_HTML_RENDER_DISTANCE     = CreateClientConVar( "pw_html_render_distance", 256, nil, nil, "Render distance.", -1, 1024 )

local RENDER_RESOLUTION; do
    local setup = function( value )
        value = tonumber( value ) or tonumber( CVAR_HTML_RENDER_RESOLUTION:GetDefault() )

        RENDER_RESOLUTION = value
    end

    setup( CVAR_HTML_RENDER_RESOLUTION:GetInt() )
    cvars.AddChangeCallback( CVAR_HTML_RENDER_RESOLUTION:GetName(), function( _, _, value )
        setup( value )
    end )
end

local RENDER_DISTANCE_CHECK, RENDER_DISTANCE_SQR; do
    local setup = function( value )
        value = tonumber( value ) or tonumber( CVAR_HTML_RENDER_DISTANCE:GetDefault() )

        RENDER_DISTANCE_CHECK = value > 0

        if RENDER_DISTANCE_CHECK then
            RENDER_DISTANCE_SQR = value ^ 2
        end
    end

    setup( CVAR_HTML_RENDER_DISTANCE:GetInt() )
    cvars.AddChangeCallback( CVAR_HTML_RENDER_DISTANCE:GetName(), function( _, _, value )
        setup( value )
    end )
end

-- (!) make better resource managment
--  Currently, if the number of entities, that exists anywhere on the map, equals to the max size of pool, new entities just won't be able to render HTML content
local POOL; do
    -- TODO: adjustable value (ConVar)
    local SIZE = 32

    -- minSize = maxSize, so all created panels may be reused later
    --  We should reuse as much HTML textures as possilbe
    POOL = pool( SIZE, SIZE, 
        function( pnl )
            local pnl = vgui.Create( "PWHTMLMaterial" )
            pnl:SetEnabled( false )

            return pnl
        end,
        function( pnl )
            pnl:Remove()
        end,
        function( pnl )
            pnl:SetEnabled( false )
            pnl:SetHTML( "" )
            pnl:ClearCallbacks()
        end
    )
end

local function ceilpow2( n )
    return math.pow( 2, math.ceil( math.log(n, 2) ) )
end


ENT.HTMLRender = {
    MaterialShader = "VertexLitGeneric",
    Width = 32, Height = 32,

    Position    = vector_origin,
    Angle       = angle_zero,
    Rotation    = 0
}


function ENT:SetupHTMLRender()
    local data = self.HTMLRender

    self:SetHTMLRenderSize( data.Width, data.Height )
    self:SetHTMLRenderRotation( data.Rotation )
end

function ENT:SetHTMLRenderSize( w, h )
    self.m_HTMLRenderWidth  = w
    self.m_HTMLRenderHeight = h
end

function ENT:SetHTMLRenderRotation( rot )
    self.m_HTMLRenderRotation = rot
end

function ENT:GetHTMLRenderSize()
    return self.m_HTMLRenderWidth, self.m_HTMLRenderHeight
end

function ENT:GetHTMLRenderRotation()
    return self.m_HTMLRenderRotation
end

function ENT:GetHTMLMaterial()
    return self.m_HTMLMaterial
end

function ENT:GetHTMLPanel()
    return self.m_pHTML
end


function ENT:Initialize()
    self:SetupHTMLRender()

    self:InitHTMLRenderMatrix()
    self:InitHTMLMaterial()

    self:SetNW3VarProxy( "HTML", self.OnHTMLChanged )
end

function ENT:Draw( flags )
    DrawModel( self, flags )
    
    local distance = RENDER_DISTANCE_CHECK and DistToSqr( GetPos( self ), EyePos() ) 
    if distance and distance > RENDER_DISTANCE_SQR then return end

    local material = self:GetHTMLMaterial()
    if material ~= nil then
    
        local rotation  = self:GetHTMLRenderRotation()
        local w, h      = self:GetHTMLRenderSize()

        local m = self:GetWorldTransformMatrix()
        m:Mul( self.m_HTMLRenderMatrix )

        PushFilterMag( TEXFILTER_LINEAR )
        PushFilterMin( TEXFILTER_LINEAR )
        PushModelMatrix( m )

        SetMaterial( material )
        DrawQuadEasy( vector_origin, vector_up, w, h, color_white, rotation )

        PopModelMatrix()
        PopFilterMin()
        PopFilterMag()

    end
end


function ENT:InitHTMLRenderMatrix()
    local m = Matrix()
    m:SetTranslation( self.HTMLRender.Position or vector_origin )
    m:SetAngles( self.HTMLRender.Angle or angle_zero )

    self.m_HTMLRenderMatrix = m
end

function ENT:InitHTMLMaterial()
    if self.m_HTMLMaterial ~= nil or self._promiseMaterial ~= nil then return end

    self._promiseMaterial = self:CreateHTMLMaterial():next(
        function( result )
            local pnl, material = result[1], result[2]

            self.m_pHTML        = pnl
            self.m_HTMLMaterial = material
            self._promiseMaterial = nil

            self:ApplyHTMLRenderSize()

            pnl:SetHTML( self:GetHTML() )
        end,
        function( err )
            ErrorNoHaltWithStack( tostring( self ) .. " has failed to initialize HTML material: " .. err )
        end
    )
end

function ENT:FlushHTMLMaterial()
    if self.m_HTMLMaterial == nil then return end

    POOL:release( self.m_pHTML )
    
    self.m_pHTML        = nil
    self.m_HTMLMaterial = nil
end

-- (!!!) any change of panel size produces new HTML texture
function ENT:ApplyHTMLRenderSize()
    local pnl, material = self:GetHTMLPanel(), self:GetHTMLMaterial()
    if not IsValid( pnl ) or material == nil then return end

    local w, h = self:GetHTMLRenderSize()

    local pw = RENDER_RESOLUTION
    local ph = pw * ( h / w )

    local scaleX = pw / ceilpow2( pw )
    local scaleY = ph / ceilpow2( ph )
    
    local transform = Matrix()
    transform:SetScale( Vector( scaleX, scaleY, 1 ) )
    
    pnl:SetSize( pw, ph )
    material:SetMatrix( "$basetexturetransform", transform )
end

function ENT:CreateHTMLMaterial_Internal( mat )
    local matName = mat:GetName()

    local material = CreateMaterial( "pw_html_renderable" .. matName, self.HTMLRender.MaterialShader, MATERIAL_DATA )
    material:SetTexture( "$basetexture", matName )

    return material
end

function ENT:CreateHTMLMaterial()
    local promise = deferred.new()

    POOL:acquire():next(
        -- (!) if any error occurs that prevents promise from being resolved or promise gets stuck, HTML panel will remain acquired
        function( pnl )
            pnl:SetEnabled( true )

            local material
            
            local mat = pnl:GetHTMLMaterial()
            if mat ~= nil then
                material = self:CreateHTMLMaterial_Internal( mat )

                promise:resolve( { pnl, material } )
            else
                pnl:AddCallback( "HTMLMaterialReady", function( s, mat )
                    material = self:CreateHTMLMaterial_Internal( mat )

                    promise:resolve( { s, material } )
                end )
            end

            pnl:AddCallback( "HTMLMaterialChanged", function( s, mat )
                if material == nil then 
                    debug.Trace()
                    return
                end

                material:SetTexture( "$basetexture", mat:GetName() )
            end )
        end,
        function( value )
            promise:reject( value )
        end
    )

    return promise
end


function ENT:OnRemove( fullUpdate )
    if fullUpdate then return end

    local promise = self._promiseMaterial
    if promise ~= nil and promise.state == deferred.PENDING then 
        promise:reject( "entity is about to be removed" )
        return
    end

    self:FlushHTMLMaterial()
end

function ENT:OnHTMLChanged( newContent )
    local pnl = self:GetHTMLPanel()
    if not IsValid( pnl ) then return end

    pnl:SetHTML( newContent )
end