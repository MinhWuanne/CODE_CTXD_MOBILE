local CorpsNetWorkQue = {}
local id = 0

function CorpsNetWorkQue.Clear( )
	id = 0
end

function CorpsNetWorkQue.GetNetWorkQue( )
	id = id + 1
	CorpsNetWorkQue.que = {}
	return CorpsNetWorkQue.que,id
end

function CorpsNetWorkQue.ClearNetWorkQue( )
	CorpsNetWorkQue.que = nil
	return CorpsNetWorkQue.que
end

return CorpsNetWorkQue