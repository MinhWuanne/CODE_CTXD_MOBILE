local WorkShopNetWorkQue = {}
local id = 0

function WorkShopNetWorkQue.Clear( )
	id = 0
end

function WorkShopNetWorkQue.GetNetWorkQue( )
	id = id + 1
	WorkShopNetWorkQue.que = {}
	return WorkShopNetWorkQue.que,id
end

function WorkShopNetWorkQue.ClearNetWorkQue( )
	WorkShopNetWorkQue.que = nil
	return WorkShopNetWorkQue.que
end

return WorkShopNetWorkQue