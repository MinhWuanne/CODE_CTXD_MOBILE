GossipMgr = tableEx("GossipMgr",GossipMgr)


function GossipMgr.Init()
	
end

function GossipMgr.Free()
end

function GossipMgr.Start()
	Utils.SetLogTagEnable("Gossip",false)
    Utils.DebugLog("Gossip","GossipMgr->Start")
   
    if GossipMgr.jump_type then
    	type = GossipMgr.jump_type
    	GossipMgr.jump_type = nil
    end

    GossipMgr.dataMgr = require("src.app.gossip.model.GossipData").new()
    GossipMgr.view = require("src.app.gossip.view.GossipView").new()
    GossipMgr.operationQueue = {}
    -- GossipMgr.LoadViewInfo(type)
    UITitle.SetTitle("GossipMgr","gossip.layout",1,"gossips_title")
    GossipMgr.LoadViewInfo()
end

function GossipMgr.Over()
    Utils.DebugLog("Chain","GossipMgr->Over")
    if GossipMgr.view then
	   	GossipMgr.view:Destory()
	    GossipMgr.view = nil
	    GossipMgr.dataMgr = nil
	    GossipMgr.defaultType = nil
	end
	GossipMgr.operationQueue = {}
	GossipMgr.jump = false
end

-- function GossipMgr.Intent()
-- 	Utils.DebugLog("Chain","Intent")
-- 	GossipMgr.LoadViewInfo(GossipMgr.cur_type)
-- end


--[[
	界面信息相关
]]
function GossipMgr.LoadViewInfo( cb )
	Utils.DebugLog("Chain","GossipMgr.LoadViewInfo")
	Utils.DebugLog("Chain",type)
	cb = cb or GossipMgr.TryToShowView

	GossipMgr.operationQueue[#GossipMgr.operationQueue + 1] = cb
	GossipMgr.dataMgr:LoadListDatas()
end

function GossipMgr.TryToShowView(  )
	
	local viewDatas = GossipMgr.dataMgr:GetListDatas()
	if viewDatas then
		--显示操作
		GossipMgr.view:RefreshView(viewDatas)
	end

end

function GossipMgr.GetHerosDatasByIdx( idx )
	return GossipMgr.dataMgr:GetHerosDatasByIdx(idx)
end

function GossipMgr.CheckCost( times )
	return GossipMgr.dataMgr:CheckCost(times)
end

function GossipMgr.HangOnce( jump )
	local viewDatas = GossipMgr.dataMgr:GetListDatas()
	local cur = viewDatas.maxFreeTimes + viewDatas.maxBuyTimes
	local next = viewDatas.nextMaxFreeTimes + viewDatas.nextMaxBuyTimes
	local left = viewDatas.maxFreeTimes - viewDatas.useFreeTimes + viewDatas.maxBuyTimes - viewDatas.useBuyTimes + viewDatas.propsInfo.num
	GossipMgr.jump = jump
	if left <= 0 then
		GossipMgr.view:ShowVipTip(cur,next)
		return
	end

	local can_hang,cost = GossipMgr.CheckCost(1)

	if viewDatas.maxFreeTimes - viewDatas.useFreeTimes <= 0 and not can_hang then
        local type = 1
        local tipStr =  Utils.GenerateHtmlStr({"san_slg_common_charge_tip", "new_common", 35})--
        PageMgr.OpenView("src.app.common.view.UIDialogMoney", Common.Pack(1, tipStr,type,cost_data))
		return
	end

	local function Hang(  )
		local type = GossipMgr.dataMgr:GetDivinateType()
		local params = {}
		params.name = "divinateOnce"
		params.type = type

		GossipMgr.dataMgr:SetRequestParams(params)

		GossipMgr.view:SetBtnsVisible(false)
		GossipMgr.operationQueue[#GossipMgr.operationQueue + 1] = GossipMgr.GetGossipResult
		GossipMgr.dataMgr:DivinateOnce()
	end

	if cost > 0 then
		CostLimitMgr.CostDiamond(CostLimitMgr.Type.BaguashanDivination, cost, Hang)
	else
		Hang()
	end
end

function GossipMgr.GetGossipResult(  )
	local resluts = GossipMgr.dataMgr:GetGossipResults()
	if resluts then
		local cb = function ( ... )
			local viewDatas = GossipMgr.dataMgr:GetListDatas()
			if viewDatas then
				--显示操作
				GossipMgr.view.viewDatas = viewDatas
				if GossipMgr.jump then
					resluts.guaPos1 = resluts[1].guaPos1
					resluts.guaPos2 = resluts[1].guaPos2
					resluts.info 	= resluts[1].info
					resluts.reward  = {}
					--合并
				    for i=1,#resluts do
				        local rewards = resluts[i].reward
				        for i=1,#rewards do
				            local reward = rewards[i]
				            resluts.reward[#resluts.reward + 1] = reward
				        end
				    end
					GossipMgr.view:ShowGossipResluts(resluts)
				else
					GossipMgr.view:BegainTrunGossip(resluts)
				end
				
			end
		end
		GossipMgr.LoadViewInfo(cb)
	else
		GossipMgr.view:SetBtnsVisible(true)
	end
end

function GossipMgr.HangFive( times,jump )
	GossipMgr.jump = jump
	local viewDatas = GossipMgr.dataMgr:GetListDatas()
	local cur = viewDatas.maxFreeTimes + viewDatas.maxBuyTimes
	local next = viewDatas.nextMaxFreeTimes + viewDatas.nextMaxBuyTimes
	local left = viewDatas.maxFreeTimes - viewDatas.useFreeTimes + viewDatas.maxBuyTimes - viewDatas.useBuyTimes
	
	if left <= 0 then
		GossipMgr.view:ShowVipTip(cur,next)
		return
	end

	local can_hang,cost = GossipMgr.CheckCost(times)

	if not can_hang then
		local type = 1
        local tipStr =  Utils.GenerateHtmlStr({"san_slg_common_charge_tip", "new_common", 35})--
        PageMgr.OpenView("src.app.common.view.UIDialogMoney", Common.Pack(1, tipStr,type,cost_data))
		return
	end

	local function Hang(  )
		GossipMgr.view:SetBtnsVisible(false)
		GossipMgr.operationQueue[#GossipMgr.operationQueue + 1] = GossipMgr.GetGossipResult
		GossipMgr.dataMgr:DivinateFive()
	end

	if cost > 0 then
		CostLimitMgr.CostDiamond(CostLimitMgr.Type.BaguashanDivination, cost, Hang)
	else
		Hang()
	end
end

function GossipMgr.ShowRewards(  )
	local resluts = GossipMgr.dataMgr:GetGossipResults()
	
	if resluts then
		GossipMgr.view:ShowRewards(resluts)
	end
end

function GossipMgr.EnterToStore( )
	PageMgr.OpenMgr("StoreMgr", Common.Pack({StoreMgr.GetAllStoreType().gossipStore}))
end

function GossipMgr.ShowVIPView()
	wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
            PageMgr.OpenMgr("ChargeMgr",{ChargeMgr.types.Vip})
        end, 0.25, true)
end

function GossipMgr.NetWorkDidOver()
	if GossipMgr.operationQueue[1] then
		local cal = GossipMgr.operationQueue[1]
		cal()
		table.remove(GossipMgr.operationQueue,1)
	end 
end
