local Compress, Decompress = util.Compress, util.Decompress
local WriteUInt, WriteData, ReadUInt, ReadData = net.WriteUInt, net.WriteData, net.ReadUInt, net.ReadData

local BITS_LENGTH = 16


function net.WriteCompressedData( str )
    str = Compress( str )

    WriteUInt( #str, BITS_LENGTH )
    WriteData( str )
end

function net.ReadCompressedData()
    return Decompress( ReadData( ReadUInt( BITS_LENGTH ) ) )
end