local FinalGodGeneralsNetWorkQue = {}
local id = 0

function FinalGodGeneralsNetWorkQue.Clear( )
	id = 0
end

function FinalGodGeneralsNetWorkQue.GetNetWorkQue( )
	id = id + 1
	FinalGodGeneralsNetWorkQue.que = {}
	return FinalGodGeneralsNetWorkQue.que,id
end

function FinalGodGeneralsNetWorkQue.ClearNetWorkQue( )
	FinalGodGeneralsNetWorkQue.que = nil
	return FinalGodGeneralsNetWorkQue.que
end

return FinalGodGeneralsNetWorkQue