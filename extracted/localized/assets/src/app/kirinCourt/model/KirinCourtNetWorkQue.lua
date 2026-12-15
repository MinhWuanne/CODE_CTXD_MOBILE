local KirinCourtNetWorkQue = {}
local id = 0

function KirinCourtNetWorkQue.Clear( )
	id = 0
end

function KirinCourtNetWorkQue.GetNetWorkQue( )
	id = id + 1
	KirinCourtNetWorkQue.que = {}
	return KirinCourtNetWorkQue.que,id
end

function KirinCourtNetWorkQue.ClearNetWorkQue( )
	KirinCourtNetWorkQue.que = nil
	return KirinCourtNetWorkQue.que
end

return KirinCourtNetWorkQue