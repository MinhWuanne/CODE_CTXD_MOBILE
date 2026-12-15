--世界事件管理
PEvtMgr = PEvtMgr or {}
PEvtMgr.__name = "PEvtMgr"

function PEvtMgr.Init()
end

function PEvtMgr.Start()
	PEvtMgr.etlist  = {}
end

function PEvtMgr.Over()
	PEvtMgr.FreeEvts()
end

function PEvtMgr.FreeEvts()
	if PEvtMgr.etlist then
		for k,model in pairs(PEvtMgr.etlist) do
			model:Free()
		end
	end
	PEvtMgr.etlist  = {}
end

function PEvtMgr.Free()
	PEvtMgr.FreeEvts()
end

function PEvtMgr.IsTouchInEvt(touchType,touchpos)
    local touchpos = PViewMgr.GetDsnPos(touchpos)
    for var, wevt in pairs(PEvtMgr.etlist) do
        if wevt:IsInEvt(touchpos) == true then
            wevt:AddEventLua(touchType,touchpos)
            return true
        end
    end
    return false
end

function PEvtMgr.HandEvtLive(borrows,returns)
	for k,cityId in pairs(borrows) do
		for k,model in pairs(PEvtMgr.etlist) do
			if model.data.cityid == cityId then
				model:BorrowEvt(PViewMgr.EtNd)
			end
		end
	end

	for k,cityId in pairs(returns) do
		for k,model in pairs(PEvtMgr.etlist) do
			if model.data.cityid == cityId then
				model:ReturnEvt()
			end
		end
	end
end

function PEvtMgr.InitEventList(arealist)
	PEvtMgr.FreeEvts()
	for k,v in pairs(arealist) do
		local events = v.areaEvents
		if #events > 0 then
			for k,evt in pairs(events) do
				evt.areaId = v.areaId
				PEvtMgr.etlist[evt.id] = PEvtModel.new(evt,PEvtMgr.ShowReward)	
				PEvtMgr.etlist[evt.id]:BorrowEvt()
			end
		end
	end
end

--事件显示的条件:
--1.倒计时 2.数量 3.visible:当前玩家是否领取,领取过就不显示
function PEvtMgr.PushEvents(event)
	PEvtMgr.Remove(event.id)
	if event.num == 0 or event.leftMillis == 0 then return end
	PEvtMgr.etlist[event.id] = PEvtModel.new(event,PEvtMgr.ShowReward)
	PEvtMgr.etlist[event.id]:BorrowEvt()
end

function PEvtMgr.ShowReward(rwddata,wevent)
	PageMgr.OpenView("src.app.world.view.WEvtRwdView", Common.Pack({rwddata,wevent,function() 
		PageMgr.CloseView()
		wevent:Free()
	end}))
end

function PEvtMgr.Remove(eventId)
	if PEvtMgr.etlist[eventId] then
		PEvtMgr.etlist[eventId]:Free()
		PEvtMgr.etlist[eventId] = nil
	end
end


function PEvtMgr.LoadRes()
	for k,model in pairs(PEvtMgr.etlist) do
		model:LoadRes()
	end
end

function PEvtMgr.FreeRes()
	for k,model in pairs(PEvtMgr.etlist) do
		model:FreeRes()
	end
end

function PEvtMgr.GetBtnRectAndClickFunc()
	for k,model in pairs(PEvtMgr.etlist) do
		if model.data.cityid == 702 then
			local rect = PViewMgr.GetNodeWldPos(model:GetClickNode())
			return rect,function ( ... )
				model:OnClick()
			end
		end
	end
end

function PEvtMgr.Test1()
	local data = {
		visible = true,
		pic = "diamond",
		leftMillis = 899993,
		id = 64,
		type = 6,
		itemType = 1,
		areaId = 313,
		num = 300,
	}
	PEvtMgr.PushEvents(data)
end

-- 引导
function PEvtMgr.GetCityBtn(cityId)
	local city_model = nil
	for k,model in pairs(PEvtMgr.etlist) do
		if model.data.cityid == cityId then
			city_model = model
		end
	end

	if city_model ~= nil and city_model.view ~= nil then
		return city_model.view.btn
	else
		return nil
	end
end
