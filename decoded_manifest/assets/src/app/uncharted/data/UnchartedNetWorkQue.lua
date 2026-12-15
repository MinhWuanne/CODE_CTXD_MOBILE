local UnchartedNetWorkQue = {}
local id = 0

function UnchartedNetWorkQue.Clear( )
	id = 0
end

function UnchartedNetWorkQue.GetNetWorkQue( )
	id = id + 1
	UnchartedNetWorkQue.que = {}
	return UnchartedNetWorkQue.que,id
end

function UnchartedNetWorkQue.ClearNetWorkQue( )
	UnchartedNetWorkQue.que = nil
	return UnchartedNetWorkQue.que
end

return UnchartedNetWorkQue