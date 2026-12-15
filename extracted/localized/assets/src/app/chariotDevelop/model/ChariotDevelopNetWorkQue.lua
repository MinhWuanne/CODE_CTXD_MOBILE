local ChariotDevelopNetWorkQue = {}
local id = 0

function ChariotDevelopNetWorkQue.Clear( )
	id = 0
end

function ChariotDevelopNetWorkQue.GetNetWorkQue( )
	id = id + 1
	ChariotDevelopNetWorkQue.que = {}
	return ChariotDevelopNetWorkQue.que,id
end

function ChariotDevelopNetWorkQue.ClearNetWorkQue( )
	ChariotDevelopNetWorkQue.que = nil
	return ChariotDevelopNetWorkQue.que
end

return ChariotDevelopNetWorkQue