local ActivityConstant = {}
local types = {}
local keys = {}
local ctrls = {}

--升级活动
types.UpGrade = 1
keys[types.UpGrade] = "UpGrade"
ctrls.UpGrade = "UpgradeAct"

--全民福利
types.Sign = 2
keys[types.Sign] = "Sign"
ctrls.Sign = "SignAct"

--月卡活动
types.MonthCard = 3
keys[types.MonthCard] = "MonthCard"
ctrls.MonthCard = "MonthCard"

--全民福利
types.Chop = 4
keys[types.Chop] = "Chop"
ctrls.Chop = "ChopAct"

--通用活动
types.Common = 5
keys[types.Common] = "Common"
ctrls.Common = "CommonAct"

--累充活动
types.Recharge = 6
keys[types.Recharge] = "Recharge"
ctrls.Recharge = "RechargeAct"

--西瓜活动
types.Festival = 7
keys[types.Festival] = "Festival"
ctrls.Festival = "FestivalAct"

--周期活动
types.Cycle = 8
keys[types.Cycle] = "Cycle"
ctrls.Cycle = "CycleAct"

--战力排行
types.Rank = 9
keys[types.Rank] = "Rank"
ctrls.Rank = "RankAct"

--分享活动
types.Share = 10
keys[types.Share] = "Share"
ctrls.Share = "ShareAct"

--转盘活动
types.Turn = 11
keys[types.Turn] = "Turn"
ctrls.Turn = "TurnAct"

--珠宝充值活动
types.Jewel = 12
keys[types.Jewel] = "Jewel"
ctrls.Jewel = "JewelAct"

--资源部队活动
types.ResourceArmy = 13
keys[types.ResourceArmy] = "ResourceArmy"
ctrls.ResourceArmy = "ResourceArmyAct"

--资源部队活动
types.VISIT_MINGSHI = 14
keys[types.VISIT_MINGSHI] = "VISIT_MINGSHI"
ctrls.VISIT_MINGSHI = "CelebrityAct"

--兑换活动
types.Convert = 15
keys[types.Convert] = "Convert"
ctrls.Convert = "ConvertAct"

--兑换活动
types.Flop = 16
keys[types.Flop] = "Flop"
ctrls.Flop = "FlopAct"

--护送活动
types.Escort = 17
keys[types.Escort] = "Escort"
ctrls.Escort = "EscortAct"

--护送活动
types.DailyGift = 22
keys[types.DailyGift] = "DailyGift"
ctrls.DailyGift = "DailyGiftAct"

--限时寻宝
types.Lottery = 24
keys[types.Lottery] = "Lottery"
ctrls.Lottery = "LotteryAct"

--功勋之战
types.Feats = 27
keys[types.Feats] = "Feats"
ctrls.Feats = "FeatsAct"

--红点相关
local RedPointActiveSign = {
    --签到
	["SIGN_TAB"]    				= RedPointType.QianDao,  
	--月卡
	["MONTH_CARD_TAB"]    			= RedPointType.YueKa,    
	--开服基金
	["OPEN_SERVICE_FUND_TAB"]    	= RedPointType.KfjiJin,  
	--连续充值
	["KEEP_CHARGE_ACTIVITY_TAB"]    = RedPointType.LianXuChongZhi, 
	--通用活动
	["UNIVERSAL_ACTIVITY_TAB"]    	= RedPointType.TyHuoDong,  
	--战力排名活动红点
	["FIGHT_POWER_TAB"]    	        = RedPointType.ZLPaiMing, 
	--转盘活动
	["TURNTABLE_TAB"]    	        = RedPointType.ZhuanPan, 
	--分享
	["SHARE_REWARD_TAB"]            = RedPointType.FenXiang, 
	--广结名士
	["VISIT_MINGSHI"]  		    	= RedPointType.GJMS, 
	--翻牌活动
	["OPEN_CARD"]                   = RedPointType.FanPaiHuoDong,
	--兑换活动
	["EXCHANGE"]	     			= RedPointType.Exchange,
	--登陆有礼
	["PERIOD_ACTIVITY_TAB"]	     	= RedPointType.DengLuYouLi,
	--功勋之战
	["HONOR_ACTIVITY_TAB"]	     	= RedPointType.FeatsActivity,
}

function ActivityConstant.GetActivityFileName( type )
	local path = "src.app.activity.subAct."
	print("ActivityConstant.GetActivityFileName")
	print(type)
	local key = keys[type]
	local name = ctrls[key]
	path = path..name..".control."..name.."Control"
	return path
end

function ActivityConstant.GetRedTypeByActType( type )
	return RedPointActiveSign[type]
end

function ActivityConstant.GetActTypeByRedType( promptType )
	local type = nil
	for actType,v in pairs(RedPointActiveSign) do
		if v == promptType then
			type = actType
			break
		end
	end
	return type
end

return ActivityConstant