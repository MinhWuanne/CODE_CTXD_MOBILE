local GeneralsConversionDarkgoldNetWorkQue = {}
local id = 0

function GeneralsConversionDarkgoldNetWorkQue.Clear( )
	id = 0
end

function GeneralsConversionDarkgoldNetWorkQue.GetNetWorkQue( )
	id = id + 1
	GeneralsConversionDarkgoldNetWorkQue.que = {}
	return GeneralsConversionDarkgoldNetWorkQue.que,id
end

function GeneralsConversionDarkgoldNetWorkQue.ClearNetWorkQue( )
	GeneralsConversionDarkgoldNetWorkQue.que = nil
	return GeneralsConversionDarkgoldNetWorkQue.que
end

return GeneralsConversionDarkgoldNetWorkQue