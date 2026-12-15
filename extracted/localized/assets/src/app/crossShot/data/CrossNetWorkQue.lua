local CrossNetWorkQue = {}
local id = 0

function CrossNetWorkQue.Clear( )
	id = 0
end

function CrossNetWorkQue.GetNetWorkQue( )
	id = id + 1
	CrossNetWorkQue.que = {}
	return CrossNetWorkQue.que,id
end

function CrossNetWorkQue.ClearNetWorkQue( )
	CrossNetWorkQue.que = nil
	return CrossNetWorkQue.que
end

return CrossNetWorkQue