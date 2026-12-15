local GeneralsConversionNetWorkQue = {}
local id = 0

function GeneralsConversionNetWorkQue.Clear( )
	id = 0
end

function GeneralsConversionNetWorkQue.GetNetWorkQue( )
	id = id + 1
	GeneralsConversionNetWorkQue.que = {}
	return GeneralsConversionNetWorkQue.que,id
end

function GeneralsConversionNetWorkQue.ClearNetWorkQue( )
	GeneralsConversionNetWorkQue.que = nil
	return GeneralsConversionNetWorkQue.que
end

return GeneralsConversionNetWorkQue