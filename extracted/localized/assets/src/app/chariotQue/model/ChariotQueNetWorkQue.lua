local ChariotQueNetWorkQue = {}
local id = 0

function ChariotQueNetWorkQue.Clear( )
	id = 0
end

function ChariotQueNetWorkQue.GetNetWorkQue( )
	id = id + 1
	ChariotQueNetWorkQue.que = {}
	return ChariotQueNetWorkQue.que,id
end

function ChariotQueNetWorkQue.ClearNetWorkQue( )
	ChariotQueNetWorkQue.que = nil
	return ChariotQueNetWorkQue.que
end

return ChariotQueNetWorkQue