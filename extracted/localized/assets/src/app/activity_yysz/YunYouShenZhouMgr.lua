YunYouShenZhouMgr = tableEx("YunYouShenZhouMgr", YunYouShenZhouMgr)

function YunYouShenZhouMgr.Init()
	YunYouShenZhouMgr.queMgr = require "src.app.activity_yysz.data.YYSZNetWorkQue"
end

function YunYouShenZhouMgr.Free()
	YunYouShenZhouMgr.queMgr.Clear()
	YunYouShenZhouMgr.queMgr = nil
end

function YunYouShenZhouMgr.Alloc()
	YunYouShenZhouMgr.enter_view = nil
end
--
function YunYouShenZhouMgr.Start()
	YunYouShenZhouMgr.Alloc()
	YunYouShenZhouMgr.dataMgr = require("src.app.activity_yysz.data.YunYouShenZhouData").new()
	YunYouShenZhouMgr.enter_view = require("src.app.activity_yysz.view.YunYouShenZhouView").new()

	YunYouShenZhouMgr.networkQueue,YunYouShenZhouMgr.netId = YunYouShenZhouMgr.queMgr.GetNetWorkQue()
	UITitle.SetTitle("YunYouShenZhouMgr","activity_yysz.layout", 0,"yysz_title")

	YunYouShenZhouMgr.LoadViewInfo(1)
end

function YunYouShenZhouMgr.Over()
	if YunYouShenZhouMgr.enter_view then
		YunYouShenZhouMgr.enter_view:Over()
	end
	YunYouShenZhouMgr.Alloc()
	YunYouShenZhouMgr.networkQueue = YunYouShenZhouMgr.queMgr.ClearNetWorkQue()
    YunYouShenZhouMgr.netId = -1
end

function YunYouShenZhouMgr.NetWorkDidEnd( net_id )
	if net_id ~= YunYouShenZhouMgr.netId then
		return
	end
	if YunYouShenZhouMgr.networkQueue[1] then
        local operate = YunYouShenZhouMgr.networkQueue[1]
        table.remove(YunYouShenZhouMgr.networkQueue,1)
        operate()
    end
end

function YunYouShenZhouMgr.LoadViewInfo(type)
	--1. 初始化 2. 掷骰子角色移动 3. 领取宝箱 nil. 其他
    local function ShowView()
		local data = YunYouShenZhouMgr.dataMgr:GetEnterDatas()
		if data then
			YunYouShenZhouMgr.enter_view:ShowEnterView(data, type)
			local move_data = YunYouShenZhouMgr.dataMgr:GetMoveData()
			if type == 2 then
				YunYouShenZhouMgr.enter_view:ShowHeroRunAction(move_data)
			end
		end
    end 

	YunYouShenZhouMgr.networkQueue[#YunYouShenZhouMgr.networkQueue + 1] = ShowView
	YunYouShenZhouMgr.dataMgr:requestEnterDatas(YunYouShenZhouMgr.netId)
end

function YunYouShenZhouMgr.GetMoveData(dice_num, func)
	local requestDatas = {name = "getMoveData", value = dice_num}
	YunYouShenZhouMgr.dataMgr:SetRequestParams(requestDatas)
	YunYouShenZhouMgr.networkQueue[#YunYouShenZhouMgr.networkQueue + 1] = func
	YunYouShenZhouMgr.dataMgr:requestMoveData(YunYouShenZhouMgr.netId)
end

function YunYouShenZhouMgr.ShowRandomDiceView()
    YunYouShenZhouMgr.GetMoveData(0, function()
    	local data = YunYouShenZhouMgr.dataMgr:GetMoveData()
		if data then
	    	PageMgr.OpenView("src.app.activity_yysz.view.RandomDiceView", {data.diceValue}, {YunYouShenZhouMgr.enter_view.panel_random})
		end
    end)
end

function YunYouShenZhouMgr.ShowAppointDiceView()
    PageMgr.OpenView("src.app.activity_yysz.view.AppointDiceView",nil,{YunYouShenZhouMgr.enter_view.panel_appoint})
end

function YunYouShenZhouMgr.ShowHeroRunAction()
	local data = YunYouShenZhouMgr.dataMgr:GetMoveData()
	if data then
		YunYouShenZhouMgr.LoadViewInfo(2)
	end
end

 --累计使用骰子数奖励领取
function YunYouShenZhouMgr.GetUseDiceTimesBoxReward(id, callback)
    local function ShowRewards()
    	if YunYouShenZhouMgr.dataMgr.get_reward then
    		local data = nil
	        for _, v in ipairs(YunYouShenZhouMgr.dataMgr:GetEnterDatas().useDiceRewardList) do
		        if v.id == id then
		        	data = v.rewards
		        	break
		        end
		    end
		    print(data)
    		if nil ~= data then
		    	Utils.ShowRewards(data, function ()
		    		YunYouShenZhouMgr.LoadViewInfo(3)
		    	end)
			end
    	end
    end

	local requestDatas = {name = "getReward", rewardId = id}
	YunYouShenZhouMgr.dataMgr:SetRequestParams(requestDatas)
	YunYouShenZhouMgr.networkQueue[#YunYouShenZhouMgr.networkQueue + 1] = ShowRewards
	YunYouShenZhouMgr.dataMgr:requestUseDiceReward(YunYouShenZhouMgr.netId)
end


function YunYouShenZhouMgr.ResetData()
	local function ResetFunc()
		if YunYouShenZhouMgr.dataMgr.reset_data then
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("yysz_reset_success"))
			YunYouShenZhouMgr.enter_view:ResetData()
			YunYouShenZhouMgr.LoadViewInfo()
		end
	end

	YunYouShenZhouMgr.networkQueue[#YunYouShenZhouMgr.networkQueue + 1] = ResetFunc
	YunYouShenZhouMgr.dataMgr:requestResetData(YunYouShenZhouMgr.netId)
end