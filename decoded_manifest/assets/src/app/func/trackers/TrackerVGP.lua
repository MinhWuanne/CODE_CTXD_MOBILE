require"src.app.func.trackers.TrackerBase"
local TrackerVGP = class("TrackerVGP",TrackerBase)

function TrackerVGP:ctor( )
    Utils.SetLogTagEnable("TrackerVGP",true)
    self.super.ctor(self)
    local constant = require"src.app.func.trackers.VGPDataTemplate"
    self:SetTracekerConstant(constant)
    self.TGTUserType = self.constant.GetUserType()
    self.TGTUserSex = self.constant.GetUserSex()
    self.eventNames = {["CreateRole"] = true,["GuideOver"] = true,["Charge"] = true}
    -- self.enable = false
    -- if enable == nil then
    --  enable = true
    -- end
end

function TrackerVGP:CallSDKInit( )
    -- body
end


--记录玩家账号信息
function TrackerVGP:SendUserAccount( user_info )
    
end

--记录玩家服务器
function TrackerVGP:SendUserSever( sever_info )
    
end

--记录玩家姓名
function TrackerVGP:SendUserName( user_name )
    
end

--记录玩家等级
function TrackerVGP:SendUserLevel( level )
    
end

--记录任务关卡信息
function TrackerVGP:RecordingTask( task_info,filter )
    -- body
end

--记录自定义事件
function TrackerVGP:SendUserEvent( key, args )
    if not key or not self.eventNames[key] then
        return
    end
    self:SendMsg(key)
end


--记录充值下单
function TrackerVGP:SendChargeOrderRequest( order_info )

end

--记录下单成功
function TrackerVGP:SendChargeSuccessed( order_info )
    print("TrackerVGP:SendChargeSuccessed")
    print(order_info)
    TrackerVGP:SendMsg("Charge", order_info,true)
end

--记录下单失败
function TrackerVGP:SendChargeFailure( order_info )
    
end

--记录虚拟货币变化
function TrackerVGP:VirtualCurrencyChange( change_info )

end

function TrackerVGP:SendMsg(key,args,conver)
    if ProductLine.useMobo == false then return end
    if conver == false then
        local args           = {}
        args.role_id         = PlayerData.uniqueId
        args.server_id       = PlayerData.serverId
        args.role_name       = PlayerData.name
        args.level           = PlayerData.player_lv
        args.mobo_service_id = PlayerData.userId
        args.event           = key
        args.ept             = ""

        HwSdkMgr.efunTrace(args) 
    else
        if not args then
            args = {}
        end
        args.event = key
        args.ept   = ""
        HwSdkMgr.efunTrace(args)
    end
end

function TrackerVGP:Free(  )
    -- body
end

return TrackerVGP