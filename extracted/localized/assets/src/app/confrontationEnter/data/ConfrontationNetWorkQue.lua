local ConfrontationNetWorkQue = {}
local id = 0

function ConfrontationNetWorkQue.Clear( )
	id = 0
end

function ConfrontationNetWorkQue.GetNetWorkQue( )
	id = id + 1
	ConfrontationNetWorkQue.que = {}
	return ConfrontationNetWorkQue.que,id
end

function ConfrontationNetWorkQue.ClearNetWorkQue( )
	ConfrontationNetWorkQue.que = nil
	return ConfrontationNetWorkQue.que
end

return ConfrontationNetWorkQue