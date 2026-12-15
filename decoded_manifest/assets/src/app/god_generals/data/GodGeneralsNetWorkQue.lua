local GodGeneralsNetWorkQue = {}
local id = 0

function GodGeneralsNetWorkQue.Clear( )
	id = 0
end

function GodGeneralsNetWorkQue.GetNetWorkQue( )
	id = id + 1
	GodGeneralsNetWorkQue.que = {}
	return GodGeneralsNetWorkQue.que,id
end

function GodGeneralsNetWorkQue.ClearNetWorkQue( )
	GodGeneralsNetWorkQue.que = nil
	return GodGeneralsNetWorkQue.que
end

return GodGeneralsNetWorkQue