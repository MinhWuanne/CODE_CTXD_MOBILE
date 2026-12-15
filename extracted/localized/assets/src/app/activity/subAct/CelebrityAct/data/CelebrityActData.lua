--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "mianshi@getPlayerActive",params = nil}
requestInfos.receiveReward = {sign = "mingshi@exchangeReward",params = {id = 0}}

local CelebrityActData = class("CelebrityActData")

function CelebrityActData:ctor( owner )
	self.owner = owner
	self.ListDatas = nil

	self.prayData = {isFree = false,diamond = 0,pray = {}}

	self.rewardDatas = nil
end

function CelebrityActData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

function CelebrityActData:LoadViewInfo( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Activity",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetListDatas(recv_data.data)
		else
			self.ListDatas = nil
			Utils.DebugLog("Activity",recv_data.data.msg)
		end

		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.getList.sign,requestInfos.getList.params,recv)
end

--[[
	
+data+mingshiSeller+item1+1+price [0]
     |             |       +introAdditional [参与国战中的悬赏任务获得。]
     |             |       +new [false]
     |             |       +useResult+1+num [100]
     |             |       |           +tag [0]
     |             |       |           +type [35]
     |             |       |           +name [装备经验]
     |             |       |           +itemId [0]
     |             |       +expireDays [0]
     |             |       +mode [1]
     |             |       +tag [0]
     |             |       +rare [false]
     |             |       +pic [zhuangbeijinglian_orange]
     |             |       +num [5]
     |             |       +quality [5]
     |             |       +type [103]
     |             |       +intro [为装备精炼提供100点经验]
     |             |       +name [橙色精炼石]
     |             |       +itemId [18]
     |             +id [1]
     |             +heroId [56]
     |             +loveItem+num [1]
     |             |        +tag [0]
     |             |        +type [40]
     |             |        +name [宝马]
     |             |        +itemId [0]
     |             +cost2+1+num [75]
     |             |       +tag [0]
     |             |       +type [1]
     |             |       +name [元宝]
     |             |       +itemId [0]
     |             +areaName [长安]
     |             +item2+1+price [0]
     |             |       +introAdditional [参与国战中的悬赏任务获得。]
     |             |       +new [false]
     |             |       +useResult+1+num [100]
     |             |       |           +tag [0]
     |             |       |           +type [35]
     |             |       |           +name [装备经验]
     |             |       |           +itemId [0]
     |             |       +expireDays [0]
     |             |       +mode [1]
     |             |       +tag [0]
     |             |       +rare [false]
     |             |       +pic [zhuangbeijinglian_orange]
     |             |       +num [5]
     |             |       +quality [5]
     |             |       +type [103]
     |             |       +intro [为装备精炼提供100点经验]
     |             |       +name [橙色精炼石]
     |             |       +itemId [18]
     |             +heroName [孙尚香]
     |             +cost1+1+price [0]
     |             |       +introAdditional [可用于红将的觉醒]
     |             |       +new [false]
     |             |       +intro [100个可合成红将神魂]
     |             |       +quality [4]
     |             |       +tag [0]
     |             |       +pic [ma]
     |             |       +num [25]
     |             |       +rare [false]
     |             |       +type [101]
     |             |       +expireDays [0]
     |             |       +name [觉醒道具16]
     |             |       +itemId [38]
     |             +areaId [401]
     +mingshiId [25]
     +rewardList+1+rewards+1+price [0]
     |          | |       | +introAdditional [跨服国战，跨服擂台商店购买]
     |          | |       | +new [false]
     |          | |       | +intro [召唤红将必备材料]
     |          | |       | +quality [6]
     |          | |       | +tag [0]
     |          | |       | +pic [hongjiangzhaomuling]
     |          | |       | +num [1]
     |          | |       | +rare [false]
     |          | |       | +type [101]
     |          | |       | +expireDays [0]
     |          | |       | +name [红将招募令]
     |          | |       | +itemId [5500]
     |          | |       +2+num [50000]
     |          | |       | +tag [0]
     |          | |       | +type [2]
     |          | |       | +name [铜币]
     |          | |       | +itemId [0]
     |          | |       +3+price [0]
     |          | |       | +introAdditional [参与国战中的悬赏任务获得。]
     |          | |       | +new [false]
     |          | |       | +useResult+1+num [10]
     |          | |       | |           +tag [0]
     |          | |       | |           +type [35]
     |          | |       | |           +name [装备经验]
     |          | |       | |           +itemId [0]
     |          | |       | +expireDays [0]
     |          | |       | +mode [1]
     |          | |       | +tag [0]
     |          | |       | +rare [false]
     |          | |       | +pic [zhuangbeijinglian_green]
     |          | |       | +num [5]
     |          | |       | +quality [2]
     |          | |       | +type [103]
     |          | |       | +intro [为装备精炼提供10点经验]
     |          | |       | +name [绿色精炼石]
     |          | |       | +itemId [15]
     |          | |       +4+price [0]
     |          | |         +introAdditional [在活动中兑换获得]
     |          | |         +new [false]
     |          | |         +intro [可以在节日活动兑换稀有奖励，活动到期后将自动转为铜币]
     |          | |         +quality [4]
     |          | |         +tag [0]
     |          | |         +pic [qiqi1]
     |          | |         +num [5]
     |          | |         +rare [false]
     |          | |         +type [101]
     |          | |         +expireDays [0]
     |          | |         +name [一个绿七]
     |          | |         +itemId [204]
     |          | +isHas [false]
     |          | +cost [50]
     |          +2+rewards+1+price [0]
     |          | |       | +introAdditional [跨服国战，跨服擂台商店购买]
     |          | |       | +new [false]
     |          | |       | +intro [召唤红将必备材料]
     |          | |       | +quality [6]
     |          | |       | +tag [0]
     |          | |       | +pic [hongjiangzhaomuling]
     |          | |       | +num [1]
     |          | |       | +rare [false]
     |          | |       | +type [101]
     |          | |       | +expireDays [0]
     |          | |       | +name [红将招募令]
     |          | |       | +itemId [5500]
     |          | |       +2+num [50000]
     |          | |       | +tag [0]
     |          | |       | +type [2]
     |          | |       | +name [铜币]
     |          | |       | +itemId [0]
     |          | |       +3+price [0]
     |          | |       | +introAdditional [参与国战中的悬赏任务获得。]
     |          | |       | +new [false]
     |          | |       | +useResult+1+num [10]
     |          | |       | |           +tag [0]
     |          | |       | |           +type [35]
     |          | |       | |           +name [装备经验]
     |          | |       | |           +itemId [0]
     |          | |       | +expireDays [0]
     |          | |       | +mode [1]
     |          | |       | +tag [0]
     |          | |       | +rare [false]
     |          | |       | +pic [zhuangbeijinglian_green]
     |          | |       | +num [5]
     |          | |       | +quality [2]
     |          | |       | +type [103]
     |          | |       | +intro [为装备精炼提供10点经验]
     |          | |       | +name [绿色精炼石]
     |          | |       | +itemId [15]
     |          | |       +4+price [0]
     |          | |         +introAdditional [在活动中兑换获得]
     |          | |         +new [false]
     |          | |         +intro [可以在节日活动兑换稀有奖励，活动到期后将自动转为铜币]
     |          | |         +quality [4]
     |          | |         +tag [0]
     |          | |         +pic [qiqi1]
     |          | |         +num [5]
     |          | |         +rare [false]
     |          | |         +type [101]
     |          | |         +expireDays [0]
     |          | |         +name [一个绿七]
     |          | |         +itemId [204]
     |          | +isHas [false]
     |          | +cost [100]
     |          +3+rewards+1+price [0]
     |          | |       | +introAdditional [跨服国战，跨服擂台商店购买]
     |          | |       | +new [false]
     |          | |       | +intro [召唤红将必备材料]
     |          | |       | +quality [6]
     |          | |       | +tag [0]
     |          | |       | +pic [hongjiangzhaomuling]
     |          | |       | +num [1]
     |          | |       | +rare [false]
     |          | |       | +type [101]
     |          | |       | +expireDays [0]
     |          | |       | +name [红将招募令]
     |          | |       | +itemId [5500]
     |          | |       +2+num [50000]
     |          | |       | +tag [0]
     |          | |       | +type [2]
     |          | |       | +name [铜币]
     |          | |       | +itemId [0]
     |          | |       +3+price [0]
     |          | |       | +introAdditional [参与国战中的悬赏任务获得。]
     |          | |       | +new [false]
     |          | |       | +useResult+1+num [10]
     |          | |       | |           +tag [0]
     |          | |       | |           +type [35]
     |          | |       | |           +name [装备经验]
     |          | |       | |           +itemId [0]
     |          | |       | +expireDays [0]
     |          | |       | +mode [1]
     |          | |       | +tag [0]
     |          | |       | +rare [false]
     |          | |       | +pic [zhuangbeijinglian_green]
     |          | |       | +num [5]
     |          | |       | +quality [2]
     |          | |       | +type [103]
     |          | |       | +intro [为装备精炼提供10点经验]
     |          | |       | +name [绿色精炼石]
     |          | |       | +itemId [15]
     |          | |       +4+price [0]
     |          | |         +introAdditional [在活动中兑换获得]
     |          | |         +new [false]
     |          | |         +intro [可以在节日活动兑换稀有奖励，活动到期后将自动转为铜币]
     |          | |         +quality [4]
     |          | |         +tag [0]
     |          | |         +pic [qiqi1]
     |          | |         +num [5]
     |          | |         +rare [false]
     |          | |         +type [101]
     |          | |         +expireDays [0]
     |          | |         +name [一个绿七]
     |          | |         +itemId [204]
     |          | +isHas [false]
     |          | +cost [150]
     |          +4+rewards+1+price [0]
     |            |       | +introAdditional [跨服国战，跨服擂台商店购买]
     |            |       | +new [false]
     |            |       | +intro [召唤红将必备材料]
     |            |       | +quality [6]
     |            |       | +tag [0]
     |            |       | +pic [hongjiangzhaomuling]
     |            |       | +num [1]
     |            |       | +rare [false]
     |            |       | +type [101]
     |            |       | +expireDays [0]
     |            |       | +name [红将招募令]
     |            |       | +itemId [5500]
     |            |       +2+num [50000]
     |            |       | +tag [0]
     |            |       | +type [2]
     |            |       | +name [铜币]
     |            |       | +itemId [0]
     |            |       +3+price [0]
     |            |       | +introAdditional [参与国战中的悬赏任务获得。]
     |            |       | +new [false]
     |            |       | +useResult+1+num [10]
     |            |       | |           +tag [0]
     |            |       | |           +type [35]
     |            |       | |           +name [装备经验]
     |            |       | |           +itemId [0]
     |            |       | +expireDays [0]
     |            |       | +mode [1]
     |            |       | +tag [0]
     |            |       | +rare [false]
     |            |       | +pic [zhuangbeijinglian_green]
     |            |       | +num [5]
     |            |       | +quality [2]
     |            |       | +type [103]
     |            |       | +intro [为装备精炼提供10点经验]
     |            |       | +name [绿色精炼石]
     |            |       | +itemId [15]
     |            |       +4+price [0]
     |            |         +introAdditional [在活动中兑换获得]
     |            |         +new [false]
     |            |         +intro [可以在节日活动兑换稀有奖励，活动到期后将自动转为铜币]
     |            |         +quality [4]
     |            |         +tag [0]
     |            |         +pic [qiqi1]
     |            |         +num [5]
     |            |         +rare [false]
     |            |         +type [101]
     |            |         +expireDays [0]
     |            |         +name [一个绿七]
     |            |         +itemId [204]
     |            +isHas [false]
     |            +cost [200]
     +horse+myHorse+num [0]
     |             +tag [0]
     |             +type [40]
     |             +name [宝马]
     |             +itemId [0]
     +leftTime [36831788]
     +wine+leftNum [0]
     |    +myWine+num [0]
     |    |      +tag [0]
     |    |      +type [41]
     |    |      +name [美酒]
     |    |      +itemId [0]
     |    +areaId [525]
     |    +areaName [华容道]
     +book+areaName [新蔡]
     |    +leftNum [0]
     |    +areaId [21]
     |    +myBook+num [0]
     |           +tag [0]
     |           +type [42]
     |           +name [书画]
     |           +itemId [0]
     +myReputation [0]   
]]

function CelebrityActData:SetListDatas( datas )
	self.ListDatas = datas
end

function CelebrityActData:GetListDatas( )
	return self.ListDatas
end

function CelebrityActData:ReceiveReward( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Activity",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
               self:SetRewardDatas(recv_data.data.rewardList) 
		else
			self.rewardDatas = nil
			Utils.DebugLog("Activity",recv_data.data.msg)
		end

		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.receiveReward.sign,requestInfos.receiveReward.params,recv)
end

function CelebrityActData:SetRewardDatas( datas )
	self.rewardDatas = datas
     print("SetRewardDatas@@@@@@@@@@@@@@@")
     print(self.rewardDatas)
end

function CelebrityActData:GetRewardDatas( )
	return self.rewardDatas
end

return CelebrityActData