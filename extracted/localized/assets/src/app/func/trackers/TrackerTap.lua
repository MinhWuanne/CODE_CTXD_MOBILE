require"src.app.func.trackers.TrackerBase"
local TrackerTap = class("TrackerTap",TrackerBase)

function TrackerTap:ctor( )
    Utils.SetLogTagEnable("TrackerTap",true)
    self.super.ctor(self)
    local constant = require"src.app.func.trackers.TapDataTemplate"
    self:SetTracekerConstant(constant)
    self.TGTUserType = self.constant.GetUserType()
    self.TGTUserSex = self.constant.GetUserSex()
    -- self.enable = false
    -- if enable == nil then
    --  enable = true
    -- end
end

-- function TrackerTap:SetEnable( enable )
--  if self.enable ~= nil and self.enable == enable then
--      return
--  end

--  self.enable = enable

--  if self.enable then
--      self:CallSDKInit()
--  end

-- end

function TrackerTap:CallSDKInit( )
    -- body
end


--记录玩家账号信息
function TrackerTap:SendUserAccount( user_info )
    
    Utils.DebugLog("TrackerTap","TrackerTap:SendUserAccount")

    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local args = {
            user            = tostring(user_info.userId),                           -- 用户id
            userType        = tostring(self.TGTUserType.TGTTypeRegistered),         -- 用户类型
            userSex         = tostring(self.TGTUserSex.TGTSexUnknown),              -- 用户性别
            userAge         = "1",                                                  -- 用户年龄
            userName        = user_info.name                                        -- 用户名字
        }
        local luaoc = require "src.cocos.cocos2d.luaoc"
        local ok, ret = luaoc.callStaticMethod(
            "RootViewController", 
            "setUser", 
            args)
        if not ok then
            Utils.DebugLog("TrackerTap","lua tap set user failure...........")
        else
            Utils.DebugLog("TrackerTap","lua tap set user ok")
        end
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local args = {user_info.userId,self.TGTUserType.TGTTypeRegistered,self.TGTUserSex.TGTSexUnknown,1,user_info.name}

        local luaj = require "src.cocos.cocos2d.luaj"
        local clz = "org/cocos2dx/lua/AppActivity"
        local ok, ret = luaj.callStaticMethod(clz, "tapSetUser", args, "(Ljava/lang/String;IIILjava/lang/String;)V")

        if not ok then
            Utils.DebugLog("TrackerTap","lua tap set user failure...........")
        else
            Utils.DebugLog("TrackerTap","lua tap set user ok")
        end
    end
    self:SendUserSever(user_info.serverId)
    self:SendUserLevel(user_info.player_lv)
end

--记录玩家服务器
function TrackerTap:SendUserSever( sever_info )
    Utils.DebugLog("TrackerTap","TrackerTap:SendUserSever")
    
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local args = {server = tostring(sever_info)}
        local luaoc = require "src.cocos.cocos2d.luaoc"
        local ok, ret = luaoc.callStaticMethod(
            "RootViewController", 
            "setServer", 
            args)
        if not ok then
            Utils.DebugLog("TrackerTap","lua tap set Sever failure...........")
        else
            Utils.DebugLog("TrackerTap","lua tap set Sever ok")
        end
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local args = {tostring(sever_info)}
        local luaj = require "src.cocos.cocos2d.luaj"
        local clz = "org/cocos2dx/lua/AppActivity"
        local ok, ret = luaj.callStaticMethod(clz, "tapSetServer", args, "(Ljava/lang/String;)V")

        if not ok then
            Utils.DebugLog("TrackerTap","lua tap set Sever failure...........")
        else
            Utils.DebugLog("TrackerTap","lua tap set Sever ok")
        end
    end

    
end

--记录玩家姓名
function TrackerTap:SendUserName( user_name )
    
end

--记录玩家等级
function TrackerTap:SendUserLevel( level )
    Utils.DebugLog("TrackerTap","TrackerTap:SendUserLevel")

    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local args = {["level"] = tostring(level)}
        local luaoc = require "src.cocos.cocos2d.luaoc"
        local ok, ret = luaoc.callStaticMethod(
            "RootViewController", 
            "setLevel", 
            args)
        if not ok then
            Utils.DebugLog("TrackerTap","lua tap set level failure...........")
        else
            Utils.DebugLog("TrackerTap","lua tap set level ok")
        end
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local args = {level}

        local luaj = require "src.cocos.cocos2d.luaj"
        local clz = "org/cocos2dx/lua/AppActivity"
        local ok, ret = luaj.callStaticMethod(clz, "tapSetLevel", args, "(I)V")

        if not ok then
            Utils.DebugLog("TrackerTap","lua tap set level failure...........")
        else
            Utils.DebugLog("TrackerTap","lua tap set level ok")
        end
    end
end

--记录任务关卡信息
function TrackerTap:RecordingTask( task_info,filter )
    -- body
end

--记录自定义事件
function TrackerTap:SendUserEvent( key, args )
    -- body
end


--记录充值下单
function TrackerTap:SendChargeOrderRequest( order_info )
    Utils.DebugLog("TrackerTap","TrackerTap:SendChargeOrderRequest")

    local orderId           = tostring(order_info.order_id)                             -- 支付订单
    local productId         = order_info.product_id .. ":" .. order_info.product_name   -- 商品id
    local currencyAmount    = order_info.product_price * 100                            -- 金额(因为是取整的，所以得*100，之后sdk会除100)
    local currencyType      = "CNY"                                                     -- 货币类型 这里是人民币
    local virtualAmount     = order_info.product_count                                  -- 虚拟币金额
    local payType           = "anysdk"                                                  -- 支付途径 最多16个字符

    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local args = {["orderId"] = orderId,["product"] = tostring(productId),amount = tostring(currencyAmount),["currencyType"] = currencyType,virtualCurrencyAmount = tostring(virtualAmount),payment = tostring(payType)}
        local luaoc = require "src.cocos.cocos2d.luaoc"
        local ok, ret = luaoc.callStaticMethod(
            "RootViewController", 
            "onChargeRequest", 
            args)
        if not ok then
            Utils.DebugLog("TrackerTap","lua tap set SendChargeOrderRequest failure...........")
        else
            Utils.DebugLog("TrackerTap","lua tap set SendChargeOrderRequest ok")
        end
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        

        local args = {orderId,productId,currencyAmount,currencyType,virtualAmount,payType}
        local luaj = require "src.cocos.cocos2d.luaj"
        local clz = "org/cocos2dx/lua/AppActivity"
        local ok, ret = luaj.callStaticMethod(clz, "tapOnChargeRequest", args, "(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;ILjava/lang/String;)V")

        if not ok then
            Utils.DebugLog("TrackerTap","lua tap set SendChargeOrderRequest failure...........")
        else
            Utils.DebugLog("TrackerTap","lua tap set SendChargeOrderRequest ok")
        end
    end
end

--记录下单成功
function TrackerTap:SendChargeSuccessed( order_info )
    
    -- if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
    --     local orderId  = tostring(order_info.orderId)
    --     local args = {["orderId"] = orderId}

    --     local luaoc = require "src.cocos.cocos2d.luaoc"
    --     local ok, ret = luaoc.callStaticMethod(
    --         "RootViewController", 
    --         "onChargeSuccess", 
    --         args)
    --     if not ok then
    --         Utils.DebugLog("TrackerTap","lua tap set SendChargeSuccessed failure...........")
    --     else
    --         Utils.DebugLog("TrackerTap","lua tap set SendChargeSuccessed ok")
    --     end
    -- elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
    --     local orderId  = tostring(order_info.orderId)

    --     local args = {orderId}

    --     local luaj = require "src.cocos.cocos2d.luaj"
    --     local clz = "org/cocos2dx/lua/AppActivity"
    --     local ok, ret = luaj.callStaticMethod(clz, "tapOnChargeSuccess", args, "(Ljava/lang/String;)V")

    --     if not ok then
    --         Utils.DebugLog("TrackerTap","lua tap set SendChargeSuccessed failure...........")
    --     else
    --         Utils.DebugLog("TrackerTap","lua tap set SendChargeSuccessed ok")
    --     end
    -- end
end

--记录下单失败
function TrackerTap:SendChargeFailure( order_info )
    -- local orderId  = tostring(order_info.orderId)

    -- if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
    --     local luaoc = require "src.cocos.cocos2d.luaoc"
    --     local args = {["orderId"] = orderId, reason = "failure"}
    --     local ok, ret = luaoc.callStaticMethod(
    --         "RootViewController", 
    --         "onChargeFail", 
    --         args)
    --     if not ok then
    --         Utils.DebugLog("TrackerTap","lua tap set SendChargeFailure failure...........")
    --     else
    --         Utils.DebugLog("TrackerTap","lua tap set SendChargeFailure ok")
    --     end
    -- elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
    --     local args = {orderId,"failure"}

    --     local luaj = require "src.cocos.cocos2d.luaj"
    --     local clz = "org/cocos2dx/lua/AppActivity"
    --     local ok, ret = luaj.callStaticMethod(clz, "tapOnChargeFail", args, "(Ljava/lang/String;Ljava/lang/String;)V")

    --     if not ok then
    --         Utils.DebugLog("TrackerTap","lua tap set SendChargeFailure failure...........")
    --     else
    --         Utils.DebugLog("TrackerTap","lua tap set SendChargeFailure ok")
    --     end
    -- end

    
end

--记录虚拟货币变化
function TrackerTap:VirtualCurrencyChange( change_info )

end

function TrackerTap:Free(  )
    -- body
end

return TrackerTap