local MissionBarTiper = MissionBarTiper or {}
MissionBarTiper.changeTaskId = {}
MissionBarTiper.panel = nil
MissionBarTiper.timer = nil
Utils.SetLogTagEnable( "MissionBarTiper",true )

function MissionBarTiper.AddChangeTaskId( id )
    Utils.DebugLog("MissionBarTiper","AddChangeTaskId",id)
    MissionBarTiper.changeTaskId[tostring(id)] = true
end

function MissionBarTiper.AddPanel( panel,id )
    Utils.DebugLog("MissionBarTiper","AddPanel")
    MissionBarTiper.panel = panel
    if MissionBarTiper.changeTaskId[tostring(id)] then
        MissionBarTiper.Start()
        MissionBarTiper.changeTaskId[tostring(id)] = false
    end
end

function MissionBarTiper.RemovePanel( )
    Utils.DebugLog("MissionBarTiper","AddPanel")
    if MissionBarTiper.panel then
        MissionBarTiper.panel = nil
        if MissionBarTiper.timer then
            MissionBarTiper.timer:TimerOver()
            MissionBarTiper.timer = nil
        end
        MissionBarTiper.ChangePanelTip()
    end
end

--玩家30秒没有出现任务进度的增涨就弹出这个提示，停留10秒再消失，如果一直有变化就不需要出现了
function MissionBarTiper.Start( )
    Utils.DebugLog("MissionBarTiper","开始倒计时")
    MissionBarTiper.Stop()
    MissionBarTiper.timer = wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
       MissionBarTiper.ChangePanelTip(MissionBarTiper.panel)
       MissionBarTiper.timer = wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
            MissionBarTiper.Start()
       end,10,true)
    end,30, true)
end

function MissionBarTiper.Stop( )
    if MissionBarTiper.timer then
        MissionBarTiper.timer:TimerOver()
        MissionBarTiper.timer = nil
    end
    MissionBarTiper.ChangePanelTip()
end

function MissionBarTiper.ChangePanelTip( temPanel )
end

return MissionBarTiper