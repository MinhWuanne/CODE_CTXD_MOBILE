local YYSZNetWorkQue = {}
local id = 0

function YYSZNetWorkQue.Clear( )
	id = 0
end

function YYSZNetWorkQue.GetNetWorkQue( )
	id = id + 1
	YYSZNetWorkQue.que = {}
	return YYSZNetWorkQue.que,id
end

function YYSZNetWorkQue.ClearNetWorkQue( )
	YYSZNetWorkQue.que = nil
	return YYSZNetWorkQue.que
end

return YYSZNetWorkQue