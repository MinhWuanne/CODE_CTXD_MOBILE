PowerAccessMgr = tableEx("PowerAccessMgr", PowerAccessMgr)
--我要变强
function PowerAccessMgr.Init()
    --print("-------------------PowerAccessMgr.Init")
end

function PowerAccessMgr.Free()
    --print("-------------------------PowerAccessMgr.Free")
end

function PowerAccessMgr.Alloc()
	--print("-------------------PowerAccessMgr.Alloc")
    PowerAccessMgr.layout = nil
	PowerAccessMgr.ui_root = nil
	PowerAccessMgr.ui_rank = nil
	--
	PowerAccessMgr.powerView = nil
	PowerAccessMgr.powerCtrl = nil
end

function PowerAccessMgr:Start(playerId, scroll)
	--print("---------------------PowerAccessMgr:Start  begin ")
    PowerAccessMgr.Alloc()
	PowerAccessMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/power_info.layout")

	PowerAccessMgr.ui_root = wolf.UnitUIMgr:GetUINode(PowerAccessMgr.layout, "layout_power/root")
	PowerAccessMgr.ui_rank = wolf.UnitUIMgr:GetUINode(PowerAccessMgr.layout, "layout_rank/root")
	--
	PowerAccessMgr.powerCtrl = require("src.app.powerAccess.PowerAccessCtrl").new()
	PowerAccessMgr.powerCtrl:Start()
	--
	PowerAccessMgr.ShowPowerAccessView(playerId, scroll)
    --print("---------------------PowerAccessMgr.Start")
end

function PowerAccessMgr.Over()
	--print( "-----------------------PowerAccessMgr.Over begin" )
    if PowerAccessMgr.powerView then
		PowerAccessMgr.powerView:Over()
		PowerAccessMgr.powerCtrl:Over()
	end
	wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/power_info.layout")
	PowerAccessMgr.Alloc()
    --print("----------------PowerAccessMgr.Over")
end

function PowerAccessMgr.ShowPowerAccessView(playerId, scroll)
	--print("-----------PowerAccessMgr.ShowPowerAccessView begin")
    PowerAccessMgr.powerView = require("src.app.powerAccess.PowerAccessView").new(PowerAccessMgr.ui_root)
	PowerAccessMgr.powerView:Start(playerId, scroll)
	--
	UITitle.SetTitle("PowerAccessView", "power_info.layout", 1, "title_powerUp")
    --print( "---------playerId == " .. playerId  )
    --print("-----------PowerAccessMgr.ShowPowerAccessView end")
end