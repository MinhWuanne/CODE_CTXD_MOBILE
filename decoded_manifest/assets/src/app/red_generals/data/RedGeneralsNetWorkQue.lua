local RedGeneralsNetWorkQue = {}
local id = 0

function RedGeneralsNetWorkQue.Clear( )
	id = 0
end

function RedGeneralsNetWorkQue.GetNetWorkQue( )
	id = id + 1
	RedGeneralsNetWorkQue.que = {}
	return RedGeneralsNetWorkQue.que,id
end

function RedGeneralsNetWorkQue.ClearNetWorkQue( )
	RedGeneralsNetWorkQue.que = nil
	return RedGeneralsNetWorkQue.que
end

return RedGeneralsNetWorkQue