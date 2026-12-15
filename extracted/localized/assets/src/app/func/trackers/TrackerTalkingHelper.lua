local TrackerTalkingHelper = class("TrackerTalkingHelper",TrackerBase)

function TrackerTalkingHelper:ctor(  )
    Utils.SetLogTagEnable("TrackerTalkingHelper",true)
	self.super.ctor(self)
	local constant = require"src.app.func.trackers.TalkingDataTemplate"
	self:SetTracekerConstant(constant)
end

--记录玩家登录事件
function TrackerTalkingHelper:SendUserLogin( )
    self:CalAdFuc({"adTKLogin"})
end

--记录玩家注册事件
function TrackerTalkingHelper:SendUserRegister( )
    self:CalAdFuc({"adTKRegister"})
end

--记录玩家等级事件
function TrackerTalkingHelper:SendUserLevel( )
    self:CalAdFuc({"adTKUserLevel"})
end

--记录充值下单
function TrackerTalkingHelper:SetChargeOrderInfo( order_info )
    self.order_info = order_info
end

--充值成功
function TrackerTalkingHelper:SendChargeSuccessed( )
    local order_info        = self.order_info
	local orderId           = order_info.order_id                                 		            -- 支付订单
    local account           = tostring(PlayerData.uniqueId)                                         -- 玩家角色信息
    local amount            = tostring(order_info.product_price * order_info.product_count * 100)   -- 金额(100是因为那边要同步到分单位)
    local currencyType      = "CNY"                                         			            -- 货币类型 这里是人民币
    local payType           = "anysdk"
    local args  = {"adTKRecharge",account,orderId,amount,currencyType,payType}
    self:CalAdFuc(args)
end

function TrackerTalkingHelper:CalAdFuc( args )
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local keys = {"pluginFuc","account","orderid","amount","currencytype","paytype"}
        local _args = {}
        --转化参数
        for i=1,#args do
            local key = keys[i]
            _args[key] = args[i]
        end
        print("TrackerTalkingHelper:CalAdFuc_IOS")
        print(_args)
        local luaoc = require "src.cocos.cocos2d.luaoc"

        local ok, ret = luaoc.callStaticMethod(
            "RootViewController", 
            "callADPlugin", 
            _args)

    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        --自动填充
        for i=1,6 do
            args[i] = args[i] or "null"
        end

        local luaj = require "src.cocos.cocos2d.luaj"
        local clz = "org/cocos2dx/lua/AppActivity"
        local ok, ret = luaj.callStaticMethod(clz, 
        "callADPlugin", 
        args,
         "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V")
    end
end

return TrackerTalkingHelper