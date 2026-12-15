local AllStarGameNetWorkQue = {}
local id = 0

function AllStarGameNetWorkQue.Clear( )
	id = 0
end

function AllStarGameNetWorkQue.GetNetWorkQue( )
	id = id + 1
	AllStarGameNetWorkQue.que = {}
	return AllStarGameNetWorkQue.que,id
end

function AllStarGameNetWorkQue.ClearNetWorkQue( )
	AllStarGameNetWorkQue.que = nil
	return AllStarGameNetWorkQue.que
end

return AllStarGameNetWorkQue