--引导功能

require "src.app.guide.GuideRes"
GuideMgr =  GuideMgr or {}
GuideMgr.NONE = -1

function GuideMgr.Init()
    --引导资源初始化
    GuideRes.Init()
    --引导搜索
    GuideMgr.gsearch   = require ("src.app.guide.GuideSearch").new()
    --新手引导页面
    GuideMgr.gdview    = require ("src.app.guide.GuideView").new()
    --新手引导等待蒙层
    GuideMgr.gwaiting  = require ("src.app.guide.GuideWaiting").new()
    --新手引导异常告知提示框
    GuideMgr.errorview = require ("src.app.guide.GuideErrorView").new()
    --上一个新手引导页面
    GuideMgr.lastguide = nil   
    --单:当前引导模块的进度（10001:1000模块1进度）
    GuideMgr.curpid    = GuideMgr.NONE
    --多:当前引导序列
    GuideMgr.tkquene   = {}
    --服务器任务列表
    GuideMgr.tasklist  = {}
    --任务页面列表
    GuideMgr.pagelist  = {}
    --详细进度(避免重复引导标识)
    GuideMgr.cursor    = "1-1"
    --上一次出发的pid(避免重复引导标识)
    GuideMgr.lastcursor= "1-0"
    --控制器
    GuideMgr.funcctr   = true
    --引导日志
    GuideMgr.loglist   = {}
    --记录进入战斗时是否有引导
    GuideMgr.inbattleguide=false
    --记录搜索敌城是否已触发
    GuideMgr.has_SSDC  = false
    --引导初始化
    GuideMgr.inGuide   = false
    --等待引导推送
    GuideMgr.inWaiting = false
    GuideMgr.inWaitingTimer = nil
    --引导过程中升级了
    GuideMgr.hasUpgrade= false
end

function GuideMgr.Free()
    GuideMgr.CheckClose()
    GuideMgr.gdview:Free()
    GuideMgr.gwaiting:Free()
    GuideMgr.errorview:Free()

    GuideMgr.lastguide = nil   
    GuideMgr.curpid    = GuideMgr.NONE
    GuideMgr.tkquene   = {}
    GuideMgr.tasklist  = {}
    GuideMgr.pagelist  = {}
    GuideMgr.cursor    = "1-1"
    GuideMgr.lastcursor= "1-0"
    GuideMgr.funcctr   = true
    GuideMgr.inbattleguide=false
    GuideMgr.has_SSDC  = false
    GuideMgr.inGuide   = false
    --
    if GuideMgr.inWaiting == true then
        Waiting.Hide()
    end
    GuideMgr.inWaiting = false
    if GuideMgr.inWaitingTimer ~= nil then
        GuideMgr.inWaitingTimer:TimerOver()
    end
    GuideMgr.inWaitingTimer = nil
end

function GuideMgr.Update(_delta)
    if GuideMgr.lastguide ~= nil and GuideMgr.gdview:IsShow() then
    	GuideMgr.lastguide:UpdatePos()
    end
end

--初始化任务进度列表
function GuideMgr.InitTaskList(tasklist)
    if PlayerData.serverId == 703001 or PlayerData.serverId == 703002 then
        GuideMgr.CloseGuide()
    end

    if not GuideMgr.funcctr then return end

    GuideMgr.RecordLog(Tab2String(tasklist),"Init")
    GuideMgr.tasklist = tasklist
    local pid = GuideMgr.GetNewPid()
    if tonumber(pid) and tonumber(pid) <= 29030 then
        GuideMgr.PushQuene(pid)
        GuideMgr.CheckShow()
    else
        GuideMgr.pagelist = {}
    end
    --
    GuideMgr.UpdateCompleteTask(tasklist)
end

--获取任务进度列表
function GuideMgr.TaskListGet()
    if not GuideMgr.funcctr then return end

    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            GuideMgr.InitTaskList(recv_data.data["guideTasks"])
        end
    end

    Network.Send_A("player@reload", {["types"] = {1}}, Recv)
end

--获取任务推送
function GuideMgr.TaskListPush(task, is_local)
    if not GuideMgr.funcctr then return end

    GuideMgr.RecordLog(Tab2String(task),"Push")
    if tonumber(task.front) and tonumber(task.front) <= 29030 then
        GuideMgr.tasklist[task.taskId] = task
        GuideMgr.PushQuene(task.front)
        if not is_local then
            GuideMgr.CheckGuideCondition()
        end
        GuideMgr.CheckShow()
    else
        GuideMgr.pagelist = {}
    end
    --
    GuideMgr.UpdateCompleteTask({task})
end

-- 收到人物等级变化
function GuideMgr.PlayerLvUpPush(info)
    if info.guideId ~= nil and GuideMgr.inWaiting == false then
        Waiting.Show("")
        GuideMgr.inWaiting = true
        GuideMgr.inWaitingTimer = Utils.Delay(GuideMgr.WaitingGuidePushTimeOut, 10)
    end
end

-- 引导推送未收到是的异常处理！！！
function GuideMgr.WaitingGuidePushTimeOut()
    GuideMgr.inWaitingTimer = nil

    if GuideMgr.inWaiting == true then
        Waiting.Hide()
        GuideMgr.inWaiting = false

        GuideMgr.TaskListGet()
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.GuidePushTimeOut)
    end
end

--检索引导:有则显示
function GuideMgr.CheckShow(clear, complete)
    if not GuideMgr.funcctr then return end

    if clear then
        GuideMgr.OnChangePage()
    end

    if complete ~= nil and complete == true then
        GuideMgr.CheckClose(true)
    else
        GuideMgr.CheckClose(false)
    end

    local state,guide = GuideMgr.gsearch:Search(GuideMgr.curpid,PageMgr.GetCurPageName())
    GLog("search-result:",PageMgr.GetCurPageName(),GuideMgr.curpid,tostring(state), GuideMgr.GetDtlPid())

    if state == true then
        GuideMgr.lastguide = guide
        guide:Show()

        GuideMgr.inGuide = true
        GuideMgr.lastcursor = GuideMgr.cursor

        GuideMgr.OnGuideShow()
    end

    -- 响应异常时的处理
    if AppUser.GetLuaError() ~= nil then
        local error_info = AppUser.GetLuaError()
        AppUser.DoSafeFunc(nil)

        if GuideMgr.inGuide == true then
            if GuideMgr.lastguide ~= nil then
                local _info = "\n[+++lua+++]\n" .. "GuideError111\n" .. "Ver1: " .. ConstantConfig.buildVersion .. "\n" .. "Ver2: " .. ClientLocalData.ClientVersion() .. "\n" .. error_info
                Network.Send_C("remoteLog", {["log"] = _info})
            else
                local _info = "\n[+++lua+++]\n" .. "GuideError222\n" .. "Ver1: " .. ConstantConfig.buildVersion .. "\n" .. "Ver2: " .. ClientLocalData.ClientVersion() .. "\n" .. error_info
                Network.Send_C("remoteLog", {["log"] = _info})
            end
            -- TBD (重启游戏)
            if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
                -- do nothing
            else
                -- wolf.Utility:RestartLua()
            end
        else
            -- do nothing.
        end
    end
end

--当前界面不为升级的时候，切换到当前场景
function GuideMgr.CheckGuideCondition()
    if not GuideMgr.funcctr then return end

    if GuideMgr.inGuide then
        GuideMgr.CheckShow()
        GuideMgr.hasUpgrade = true
    else
        if PageMgr.GetCurSceneName() == "WorldScene" or PageMgr.GetCurSceneName() == "CapitalScene" then
            if PageMgr.GetCurView() ~= "UpgradeView" or PageMgr.GetCurView() ~= "ZipPackageView" then
                local guide = GuideMgr.gsearch:GetCurGuide(GuideMgr.curpid)
                if guide and guide.page then
                    --关闭剧情
                    StoryMgr.Close()
                    --关闭输入框
                    ChatWidget.Hide(false)
                    ChatVoice.CancelVoice()
                    ChatPublicTrumpet.Over()
                    --跳转界面
                    PageMgr.EnterScene(PageMgr.GetCurSceneName(), nil, nil, true)
                end
            end
        end
        GuideMgr.hasUpgrade = false
    end
end

--检索本地引导:有则显示
function GuideMgr.CheckLocalShow()
    if ValueModify.GetValue(ValueModify.type.player_lv) < 12 and GuideMgr.has_SSDC == false then
        GuideMgr.TaskListPush({taskId = 31 ,front = GuideRes.WorldSSDC}, true)
        GuideMgr.CheckShow()
        GuideMgr.has_SSDC = true
    end
end

--清空本地引导
function GuideMgr.CleanLocalShow()
    if GuideMgr.IsInQuene(GuideRes.WorldSSDC) then
        local wasShowingSSDC = (GuideMgr.curpid == GuideRes.WorldSSDC)
        GuideMgr.PopQuene()
        if wasShowingSSDC then
            GuideMgr.CloseGuide()
        end
    end
end

--检查关闭新手引导
function GuideMgr.CheckClose(is_complete)
    if GuideMgr.lastguide then
        GuideMgr.lastguide:Close(is_complete)
        GuideMgr.lastguide = nil
    end
    --WarEvtMgr.CloseGuide()
end

--跳过一步引导
function GuideMgr.SkipGuideStep()
    local task = GuideMgr.gsearch:GetCurTask(GuideMgr.curpid)
    if task ~= nil then
        task:DriveIdx(false)
    end
end

-- 当引导显示时的特别处理
function GuideMgr.OnGuideShow()
    --
    ChatMgr.HideWidget(false)
    --
    WFuncMgr.OnGuideShow()
end

function GuideMgr.CloseGuide(  )
    GuideMgr.funcctr = false
    GuideMgr.inGuide = false
    GuideMgr.CheckClose()
    GuideMgr.gwaiting.Hide(true)
end

--战斗中根据引导Id显示引导
--guideId:战斗引导ID
--btnfunc:btn获取函数
--callback:点击回调 
function GuideMgr.ShowBtlGuide(guideId,btnfunc,callback)
    local guide = GuideMgr.gsearch:CreateBtlGuide(guideId,callback)
    guide.path  = {3,btnfunc} 
    GuideMgr.lastguide = guide
    guide:Show()
end

--当网络错误时，引导错误提示关闭
function GuideMgr.NetShowEvtEvt()
    if GuideMgr.errorview:IsShow() then
        GuideMgr.errorview:Close()
    end
end

--当网络重练成功后
function GuideMgr.NetReConnect()
    if GuideMgr.errorview:IsShow() then
        GuideMgr.errorview:Show()
    else
        GuideMgr.TaskListGet()
    end
end

--引导重登
function GuideMgr.ReLogin()
    GuideMgr.Free()
    GuideMgr.Init()
end

--引导重连
function GuideMgr.ReloadList(task)
    GuideMgr.TaskListPush(task, true)
    --
    if GuideMgr.inWaiting == true then
        Waiting.Hide()
        GuideMgr.inWaiting = false
    end
    if GuideMgr.inWaitingTimer ~= nil then
        GuideMgr.inWaitingTimer:TimerOver()
        GuideMgr.inWaitingTimer = nil
    end
end

--获取当前的任务id
function GuideMgr.GetNewPid()
    local newpid = nil
    for key,task in ipairs(GuideMgr.tasklist) do
        if task.completed == true or task.state == 3 then
            newpid = task.front
        end
    end
    return newpid
end

--入列
function GuideMgr.PushQuene(pid)
    GLog("PushQuene-args  PUSH ",pid)
    if pid and string.len(pid) > 0 then  
        local newpid = tonumber(pid)
        if GuideMgr.IsInQuene(newpid) then return end
        if GuideMgr.gsearch:GetCurGuide(newpid) == nil then return end
        --if newpid - GuideMgr.curpid < 1000 then return end

        if newpid == GuideRes.MISSION then
            GuideMgr.tkquene = {}
        end
        
        GuideMgr.tkquene[#GuideMgr.tkquene + 1] = newpid
        GuideMgr.curpid   = GuideMgr.tkquene[1]
        GuideMgr.pagelist = GuideMgr.gsearch:GetPageList(GuideMgr.curpid)
        GLog("PushQuene-Quene",GuideMgr.curpid,GuideMgr.tkquene)
        GuideMgr.gsearch:UpdateCurTask(GuideMgr.curpid)
    end 
end

--出列
function GuideMgr.PopQuene()
    if #GuideMgr.tkquene > 0 then
        local idx = 1
        local id = math.floor(GuideMgr.tkquene[idx] / 100)
        
        while (#GuideMgr.tkquene >= idx) do
            if math.floor(GuideMgr.tkquene[idx] / 100) == id then
                table.remove(GuideMgr.tkquene, idx)
            else
                idx = idx + 1
            end
        end
    end

    if #GuideMgr.tkquene > 0 then
        GuideMgr.curpid = GuideMgr.tkquene[1]
    else
        GuideMgr.curpid = GuideMgr.NONE
    end
    GLog("PopQuene-Quene  POP  ",GuideMgr.tkquene)
    GLog("GuideMgr.curpid:",GuideMgr.curpid)
    return GuideMgr.curpid
end

--更列
function GuideMgr.UpdateQuene()
    GuideMgr.PushQuene(GuideMgr.GetNewPid())
end

--判断in队列
function GuideMgr.IsInQuene(pid)
    for idx,p in ipairs(GuideMgr.tkquene) do
        if p == pid then return true end
    end
    return false
end

--在准备引导的界面提前加入引导屏蔽
function GuideMgr.ShowGuideCover(pagename)
    if true then
        return
    end
    if pagename == nil or string.len(pagename) == 0 then 
        return
    end
    if table.GetN(GuideMgr.pagelist) > 0 and GuideMgr.pagelist[pagename] then
        UICoverMgr.ShowDelay(UICoverMgr.LT)
    end
end

--更新详细进度
function GuideMgr.SetDtlPid(dtlpid)
    GuideMgr.cursor = dtlpid
end

--获取详细进度
function GuideMgr.GetDtlPid()
    return GuideMgr.cursor
end

--切换页面事件
function GuideMgr.OnChangePage()
    GuideMgr.lastcursor = "1-0"
end

--将服务器的任务数据转换成客户端的Task
function GuideMgr.ChangeTask(taskdata)
end

--是否正在引导
function GuideMgr.IsInGuide()
    return GuideMgr.inGuide
end

--Tid是否已经引导过
function GuideMgr.IsHadPass(tid)
    return tid < GuideMgr.curpid
end

--获取当前的进度Id
function GuideMgr.GetCurPid()
    return GuideMgr.curpid
end

--是否正在拖动华雄
function GuideMgr.IsInDragHuaXiong()
    return GuideMgr.cursor == GuideRes.DragHXId
end

--是否正在拖动关银屏
function GuideMgr.IsFirstToCapital()
    return GuideMgr.IsInQuene(GuideRes.Capital)
end

--检查战斗结束的跳转
function GuideMgr.IsCheckJump()
    if not GuideMgr.funcctr then
        return false
    end

    if GuideMgr.IsInQuene(GuideRes.ALTAR) then
        PageMgr.EnterScene("CapitalScene")
        return true
    end
    if GuideMgr.IsInQuene(GuideRes.EquipUp) then
        PageMgr.EnterScene("WorldScene")
        return true
    end

    local guide = GuideMgr.gsearch:GetCurGuide(GuideMgr.curpid)
    if guide and guide.page then
        if string.find(guide.page, "WorldMgr") then
            PageMgr.EnterScene("WorldScene")
            return true
        end
        if string.find(guide.page, "CapitalMgr") then
            PageMgr.EnterScene("CapitalScene")
            return true
        end
    end
    return false
end

--是否第一次兵器冢返回
function GuideMgr.IsFirstBQZBack()
    return GuideMgr.IsInQuene(GuideRes.EpGreen)
end

--是否走完搜索敌城
function GuideMgr.IsCompleteSSDC()
    if ValueModify.GetValue(ValueModify.type.player_lv) == 11 then
        if GuideMgr.IsInQuene(GuideRes.WorldSSDC) then
            return false
        else
            return true
        end
    else
        if GuideMgr.IsInQuene(GuideRes.WorldSSDC) then
            GuideMgr.CleanLocalShow()
        end
        return true
    end
end

--战斗内是否有引导
function GuideMgr.IsGuideInBattle()
    return GuideMgr.inbattleguide
end

--战斗内引导标识清空
function GuideMgr.CleanGuideInBattle()
    if GuideMgr.inbattleguide == true then
        if GuideMgr.inGuide == true then
            GuideMgr.gwaiting.Show(true, true, true)
        end
        GuideMgr.inbattleguide = false
    end
end

--引导使用此日志
function GLog(key,value1,value2,value3,value4)
    if ConstantConfig.isDebug then
		-- WLog(key,value1,value2,value3)
    end
end

--软引导添加动作
function GuideMgr.SoftRunAction(softui)
    if softui then
        local a = wolf.DoMoveBy:Create(1, cc.p(-20,20))
        local b = wolf.DoMoveBy:Create(1, cc.p(20,-20))
        softui:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
    end
end


----辅助功能----

--引导事件
function GuideMgr.UpdateCompleteTask(tasklist)
    for key, task in ipairs(tasklist) do
        if task.completed == true or task.state == 3 then
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.Guide, { task.taskId })
        end
    end
end

--记录新手服务器推送日志
function GuideMgr.RecordLog(pushdata,cmd)
    if ConstantConfig.isDebug == false then
        if table.GetN(GuideMgr.loglist) > 20 then
            table.remove(GuideMgr.loglist)
        end
        table.insert(GuideMgr.loglist,cmd.."--"..pushdata)
    end
end

--记录新手服务器推送日志
function GuideMgr.UploadLog()
    if ConstantConfig.isDebug == false then
        if GuideMgr.loglist then
            local temp = clone(GuideMgr.loglist)
            Utils.RemoteLog("guide",table.concat(temp,"\n"))
            GuideMgr.loglist = {}
        end
    end
end


