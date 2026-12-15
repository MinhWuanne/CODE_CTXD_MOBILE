local DynastyNetWorkQue = {}
local id = 0

function DynastyNetWorkQue.Clear( )
	id = 0
end

function DynastyNetWorkQue.GetNetWorkQue( )
	id = id + 1
	DynastyNetWorkQue.que = {}
	return DynastyNetWorkQue.que,id
end

function DynastyNetWorkQue.ClearNetWorkQue( )
	DynastyNetWorkQue.que = nil
	return DynastyNetWorkQue.que
end

return DynastyNetWorkQue