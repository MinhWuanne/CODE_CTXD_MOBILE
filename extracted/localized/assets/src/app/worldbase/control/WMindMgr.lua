--世界软性提示
require "src.app.worldbase.config.WMindCfg"

WMindMgr = WMindMgr or {}
WMindMgr.__name = "WMindMgr"

function WMindMgr.Init() 
	WMindMgr.mindlist = {}
	WMindMgr.isfeat  = false
	WMindMgr.isdrag  = false
	WMindMgr.isfunc  = true
end

function WMindMgr.Over() 
	if not WMindMgr.isfunc then return end

	for k,talk in pairs(WMindMgr.mindlist) do
		talk:Free()
	end
	WMindMgr.mindlist = nil
end

function WMindMgr.ShowMind(id,node,is_force) 
	if not WMindMgr.isfunc then return end
	if not PageMgr.IsInWorldScene() then return end
	if not is_force and ValueModify.GetValue(ValueModify.type.player_lv) > 20 then return end

	WMindMgr.CloseMind(id) 

	local item = WMindCfg.task[id]
	local view = WMindMgr.mindlist[id]

	if not item and not view then return end

	local btn,sln = nil
	local function OnClick()
		if view then
			view:Free()
			view = nil
			WMindMgr.mindlist[id] = nil
			WMindMgr.ShowMind(id+1)	
			if sln then
				btn:RemoveEventLuaMult(Evt.Evt_Core_UI_PushButton_Click, sln)
			end
		end
	end

	if item.tp ~= 3 then
		btn = node or WMindCfg.func[id]()

		if btn == nil then print("btn = nil",item) return end

		item.rect  = btn:GetAABBRect()

		if sln then
			btn:RemoveEventLuaMult(Evt.Evt_Core_UI_PushButton_Click, sln)
		end
		lsn = btn:AddEventLuaMult(Evt.Evt_Core_UI_PushButton_Click, OnClick)
	end

	view = (require "src.app.worldbase.view.WMindView").new(item.tp)
	WMindMgr.mindlist[id] = view
	view:Show(item)

	if btn and lsn then 
		view.btn = btn
		view.lsn = lsn 
		view.btn:UseDeleteEvent()
		view.btn:AddEventLua(Evt.Evt_Core_Entity_Delete,function ()
			if WMindMgr.mindlist[id] then
				WMindMgr.mindlist[id].btn = nil
				WMindMgr.mindlist[id].lsn = nil
			end
		end)
	end
end

--关闭Mind
function WMindMgr.CloseMind(id) 
	if not WMindMgr.isfunc then return end

	if WMindMgr.mindlist[id] then
		local btn = WMindMgr.mindlist[id].btn
		local lsn = WMindMgr.mindlist[id].lsn

		if btn and lsn then
			btn:RemoveEventLuaMult(Evt.Evt_Core_UI_PushButton_Click, lsn)
		end

		WMindMgr.mindlist[id]:Free()
		WMindMgr.mindlist[id] = nil
	end
	if id == WMindCfg.GongXun then
		WMindMgr.CloseMind(WMindCfg.TuoDong) 
	end
end

--关闭关闭拖动提示
function WMindMgr.CloseDrag() 
	WMindMgr.CloseMind(WMindCfg.TuoDong)
end

--功勋宝箱提醒
function WMindMgr.ShowFeatMind() 
	if not WMindMgr.isfunc then return end
	if WMindMgr.isfeat then return end

	WMindMgr.isfeat = true
	local mind = (require "src.app.worldbase.view.WMindView").new(1)
	local item = WMindCfg.task[WMindCfg.GXBTX]
	item.btn   = WMindCfg[item.bname]()
	mind:Show(item)
	WMindMgr.mindlist[item.id] = mind

	Utils.Delay(function()
		mind:Free()
		WMindMgr.isfeat = false
	end,3)
end

--观战推送
function WMindMgr.OnArmyMove() 
	if not WMindMgr.isfunc then return end

	WMindMgr.CloseMind(WMindCfg.TuoDong)
end

function WMindMgr.Free() 
	WMindMgr.Over() 
end

function WMindMgr.Start() 
end

function WMindMgr.Over() 
	if not WMindMgr.isfunc then return end

	WMindMgr.CloseDrag()
	for k,v in pairs(WMindMgr.mindlist) do
		v:Free()
	end
	WMindMgr.mindlist = {}
end

function WMindMgr.SetVisible(visible)
	if WViewMgr.MindNd then
		WViewMgr.MindNd:SetVisible(visible)
	end
end

