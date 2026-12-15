--军令战报(文字提示)
WJlzbMgr = WJlzbMgr or {}
WJlzbMgr.__name = "WJlzbMgr"

function WJlzbMgr.Init()
	WJlzbMgr.msglist = {}
	WJlzbMgr.view = nil
	WJlzbMgr.running = false
end

function WJlzbMgr.Free()
	WJlzbMgr.Over()
end

function WJlzbMgr.Start()
end

function WJlzbMgr.Intent()
	WJlzbMgr.running = false
end

function WJlzbMgr.Over()
	if WJlzbMgr.view then
		WJlzbMgr.view:Return()
		WJlzbMgr.view = nil
	end
	WJlzbMgr.msglist = {}
	WJlzbMgr.running = false
end

function WJlzbMgr.NationToken(result)
	if PageMgr.IsInWldOrCrsMgr() == true then
		table.insert(WJlzbMgr.msglist,1,result)
	end
	if WJlzbMgr.running == false then
		WJlzbMgr.ShowBtlQuene()
	end
end

function WJlzbMgr.ShowBtlQuene()
	if #WJlzbMgr.msglist > 0 then
		if WJlzbMgr.running == false then
			WJlzbMgr.running = true
			local result = table.remove(WJlzbMgr.msglist)
			local lbmsg  = Utils.GetString("world_order_16")..result.tokenName
			WJlzbMgr.view = WPoolMgr.BorrowJlzb()
			WJlzbMgr.view:PlayShow(result.playerName,lbmsg,function ()
				WJlzbMgr.view:Return()
				WJlzbMgr.running = false
				WJlzbMgr.ShowBtlQuene()
			end)
		end
	else
		WJlzbMgr.running = false
	end
end
