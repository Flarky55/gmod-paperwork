require( "deferred" )
require( "queue" )
require( "map" )


local mt = {}
local index = {}; mt.__index = index

function mt:__tostring()
    return string.format( "pool: %p", self )
end

function index:acquire()
    local available, active = self.available, self.active
    
    local promise = deferred.new()

    if #available > 0 then
        local obj = table.remove( available )
        active[obj] = true

        promise:resolve( obj )
    elseif #active < self.maxSize then
        local obj = self._create()
        active[obj] = true

        promise:resolve( obj )
    else
        self.promises:enqueue( promise )
    end

    return promise
end

function index:release( obj, bRemove )
    local active = self.active

    if not active[obj] then
        ErrorNoHaltWithStack( "Resource not from pool" )
    
        return false
    end

    local promises = self.promises
    
    if #promises > 0 and not bRemove then
        local promise = promises:dequeue()

        self._clean( obj )

        promise:resolve( obj )
    else
        active[obj] = nil
        
        if #active >= self.minSize or bRemove then
            self._remove( obj )
        else
            self._clean( obj )

            table.insert( self.available, obj )
        end
    end

    return true
end


local function pool( maxSize, minSize, fnCreate, fnRemove, fnClean )    
    local instance = setmetatable( {
        available   = {},
        active      = map(),
        promises    = queue(),
        
        maxSize = maxSize,
        minSize = minSize,

        _create = fnCreate,
        _remove = fnRemove,
        _clean = fnClean,
    }, mt )
    
    return instance
end

_G.pool = pool