require "src.app.views.PView"
require "src.app.views.PMgr"
require "src.app.views.PScene"
PCore =  PCore or {}

--关闭方式
PCore.CLOSE_NONE    = 0 --无状态
PCore.CLOSE_AUTO    = 1 --自然关闭(如:AView->BView 关闭AView)
PCore.CLOSE_FORCE   = 2 --强制关闭(如:AScene->BScene,AScene下的View需要强制关闭)
PCore.CLOSE_LAST    = 3 --指定关闭(如:AView->BView,BView强制要求关掉AView,BView返回的时候强制显示AView)

--激活状态
PCore.LIFE_NONE     = 0 --无状态
PCore.LIFE_START    = 1 --启动
PCore.LIEF_OVER     = 2 --关闭
PCore.LIFE_SHOW     = 3 --显示
PCore.LIEF_HIDE     = 4 --隐藏

--场景生命(scenelife)
PCore.SCENE_OVER    = 1 --AScene进入BScene;AScene下的Mgrs和Views执行OVER事件
PCore.SCENE_RESTART = 2 --BScene返回AScene;AScene下的Mgrs和Views执行START事件

--页面活动属性(Mgr和View)
PCore.ACTIVE = {
    NONE = 1, --无属  (外在可影响,closeLast有效,其他状态无效)
    HIDE = 2, --隐藏  (外在不可影响,一定是隐藏)
    OVER = 3, --销毁  (外在不可影响,一定是销毁)
    HOLD = 4, --保持  (外在不可影响,不隐藏不销毁)
}

--主场景
PCore.MainScene       = { ["WorldScene"] = true, ["CapitalScene"] = true, ["LoginScene"] = true}

function PCore.Init()
    PCore.stack       = {}
    --当前场景
    PCore.curScene    = nil
    --上个场景
    PCore.lastScene   = nil 
    --当前页面
    PCore.curView     = nil
    --当前Mgr
    PCore.curMgr      = nil
    --页面事件
    PCore.listeners   = {}
    --页面加载完毕
    PCore.loaded      = nil
    --场景重载
    PCore.isbackscene = false
end

function PCore.Free()
    local scenename = PCore.GetCurSceneName()
    PCore._ClearAllStack()
    if scenename ~= nil then
        if "WorldScene" == scenename then
            WorldMgr.PreLoadFree()
        elseif "CrossScene" == scenename then
            CrossMgr.PreLoadFree()
        elseif "BattleScene" == scenename then
            BattleMgr.PreLoadFree()
        elseif "CapitalScene" == scenename then
            CapitalMgr.PreLoadFree()
        else
            --
        end
    end
end

--场景是否在栈中
function PCore._IsSceneInStack(scenename)
    if PCore.stack ~= nil then
        local stackcnt = #PCore.stack
        for idx=stackcnt,1,-1 do
            if PCore.stack[idx].name == scenename then
                return true,idx == stackcnt
            end
        end
    end
    return false,false
end

--跳转到栈中指定Scene
function PCore._BackToScene(scenename,enterback)
    if PCore.stack ~= nil and #PCore.stack > 0 then
        local stackcnt = table.nums(PCore.stack)
        for idx=stackcnt,1,-1 do
            local scene = PCore.stack[idx]
            if scene.name == scenename then

                PCore.lastScene = PCore.curScene
                PCore.curScene = scene

                local function callback1()
                    for i=idx+1,#PCore.stack do
                        PCore.stack[i]:CloseMgrs()
                        PCore.stack[i] = nil
                    end
                end

                local function callback2()
                    PCore.curScene:CloseMgrsExcludeMain()
                    PCore.curView = nil
                   if enterback then enterback() end
                end

                PCore.curScene:LoadScene(callback1,callback2)
                return
            end
        end
    end
end

--处理场景下的Mgr和View的生命
function PCore._HandleScenePage(scenelife)
    if PCore.curScene == nil then 
        print("pg:curscene = nil")
        return 
    end

    local mgrlist = PCore.curScene.stack
    if scenelife == PCore.SCENE_RESTART then
        PCore.curMgr = mgrlist[#mgrlist]
        if PCore.curMgr:IsMainMgr() == false then
            PCore.curMgr:Start()
        end

        local viewlist = PCore.curMgr.stack
        for idx,view in ipairs(viewlist) do
            if view.closeType ~= PCore.CLOSE_LAST then
                view:ReStart()
                PCore.curView = view
            end
        end
    else
        if mgrlist ~= nil and #mgrlist > 0 then
            for idx=#mgrlist, 1, -1 do 
                local mgr = mgrlist[idx]
                if mgr:IsMainMgr() == false then
                    mgr:Over(PCore.CLOSE_FORCE)
                end
            end 
        end
    end
end

--清空所有的堆栈信息
function PCore._ClearAllStack()
    if PCore.stack ~=nil and #PCore.stack > 0 then
        for idx=#PCore.stack,1,-1 do
            PCore.stack[idx]:CloseMgrs()
            PCore.stack[idx] = nil
        end
    end
    PCore.curScene = nil
    PCore.curMgr   = nil
    PCore.curView  = nil
    PCore.stack    = {}
    print("pg:release stack all")
end

--重新打开当前场景
function PCore._ReEnterScene(scenename,startargs,enterback)
    if PCore.stack ~= nil and #PCore.stack > 0 then
        local stackcnt = #PCore.stack
        PCore.stack[stackcnt]:Free()
        PCore.stack[stackcnt] = nil
        PCore.curMgr          = nil
        PCore.curView         = nil
    end
    PCore.EnterScene(scenename,startargs,enterback)
end

--同场景下同名的页面的相互跳转问题(A1-B-A2 进入A2 会把A1,B 强制关闭)
function PCore._CheckSameMgr(mgrname)
    if PCore.curScene ~= nil then
        local stack    = PCore.curScene.stack 
        local stackcnt = table.nums(stack)
        local cursor = nil

        for idx=stackcnt,1,-1 do
            if stack[idx].name == mgrname then
                cursor = idx 
            end
        end

        if cursor ~= nil then
            for idx=stackcnt,cursor,-1 do
                local mgr = stack[idx]
                mgr:Over(PCore.CLOSE_FORCE)
                print("pg:over mgr:"..mgr.name)
                PCore.curScene.stack[idx] = nil
                PCore.curScene.cmgr       = nil
            end
        end
        print("pg:checkSameMgr:"..mgrname)
    end
end

--进入新场景
function PCore.EnterScene(scenename,startargs,enterback,restart)
    PCore.isbackscene = false 

    local instack,intop = PCore._IsSceneInStack(scenename)
    if instack == true and scenename ~= "LoginScene" then
        if intop == true then
            if restart == true then
                print("entercene:ReEnterScene:"..scenename)
                PCore._ReEnterScene(scenename,startargs,enterback)
            else
                print("entercene:jump the stackscene:"..scenename)
                PCore.curScene:CloseMgrsExcludeMain()
                PCore.curMgr = PCore.curScene:GetMainMgr()
                if PCore.curMgr ~= nil then
                    PCore.curMgr:Show()
                    PCore.curMgr:IntentWithFreeMm()
                end
                PCore.curView = nil
                if enterback then enterback() end
            end
            --进入栈中指定的场景(A-B-C-D：A~D B,C都会销毁)
        else
            print("entercene:back to scene:"..scenename)
            PCore._BackToScene(scenename,enterback)
        end
    else
        PCore.curView = nil
        PCore.curMgr  = nil

        if PCore.stack == nil then
            PCore.Init()
        end

        if #PCore.stack > 0 then
            PCore.lastScene = PCore.stack[#PCore.stack]
        end

        if PCore.MainScene[scenename] ~= nil then
            print("entercene:enter main scene:"..scenename)
            PCore._ClearAllStack()
        else
            print("entercene:enter not main scene:"..scenename)
            PCore._HandleScenePage(PCore.SCENE_OVER)
        end

        PCore.curScene = PScene.new(scenename,startargs)
        PCore.curScene:LoadScene(nil,enterback)
        table.insert(PCore.stack,PCore.curScene)
    end
    PLog("PCore.EnterScene")
end

--返回旧场景
function PCore.BackScene(recoverypage)
    --默认恢复进入场景栈中需要打开的页面
    if recoverypage == nil then 
        recoverypage = true 
    end

    local stackcnt = table.nums(PCore.stack)
    PCore.lastScene = PCore.stack[stackcnt]

    if stackcnt - 1 > 0 then
        PCore.curScene = PCore.stack[stackcnt - 1]
        PCore.isbackscene = true
        PCore.curScene:LoadScene(function ()
            PCore.lastScene:CloseMgrs()
            table.remove(PCore.stack)
            if recoverypage == false or PCore.curScene:OnlyMainMgr() == true then
                PCore.isbackscene = false
            end
        end,function ()
            print("pg:OpenMainMgr recoverypage :"..tostring(recoverypage == true))
            if recoverypage == true then
                PCore._HandleScenePage(PCore.SCENE_RESTART)
                PCore.isbackscene = false
            else
                PCore.curScene:ClearStackExcludeMain()
            end
            PLog("PCore.BackScene")
        end)
    else
        print("PageMgr:no scene can back")
    end
end

function PCore.SetTitleMode(mode)
    if PCore.curMgr then
        PCore.curMgr:SetTitleMode(mode)
    end
end

--打开指定的Mgr
function PCore.OpenMgr(mgrname,startargs)
    local lastmgr = PCore.GetCurMgrName()
    PCore._CheckSameMgr(mgrname)

    PCore.curMgr = PMgr.new(mgrname,startargs)
    PCore.curView= nil

    PCore.curScene:PushMgr(PCore.curMgr)
    PResc.FreeMemory(function()
        PCore.curMgr:Start()
        PLog("PCore.OpenMgr")
    end,lastmgr)
end

--关闭Mgr
function PCore.CloseMgr()
    PCore.curScene:PopMgr()
    PCore.curMgr  = PCore.curScene.cmgr
    PCore.curView = nil
    GuideRes.BackPage()
    PLog("PCore.CloseMgr")
end

--打开View
function PCore.OpenView(pagepath,startargs,ctorargs,closelast)
    if PCore.curMgr then
        PCore.curView = PView.new(pagepath,startargs,ctorargs,closelast)
        PCore.curMgr:PushView(PCore.curView)
        PCore.curView:Start()
    end
    PLog("PCore.OpenView")
end

--关闭View
function PCore.CloseView(closeType,showlast)
    if closeType == nil then
        closeType = PCore.CLOSE_AUTO 
    end
    if nil ~= PCore.curMgr then
        PCore.curMgr:PopView(closeType,showlast)
        PCore.curView = PCore.curMgr.cview
    end

    if not PCore.curView then
        PCore.curMgr:Intent()
    end

    GuideRes.BackPage()
    PLog("PCore.CloseView")
end

--打开场景主Mgr
function PCore.OpenMainMgr(mgrname)
    print("pg:OpenMainMgr 执行....."..tostring(PCore.isbackscene))
    if PCore.isbackscene == false then
        print("pg:OpenMainMgr 启动成功 "..mgrname)
        PCore.curScene:OpenMainMgr(mgrname)
        PCore.curMgr = PCore.curScene:GetMainMgr()
        PCore.curMgr:Start()
        PLog("PCore.OpenMainMgr")
    end
end

--关闭场景主Mgr
function PCore.CloseMainMgr()
    if PCore.lastScene then
        return PCore.lastScene:CloseMainMgr()
    end
    return false
end

--游戏网络断开登出 or 重新登录
function PCore.ReLogin()
    PCore.EnterScene("LoginScene")
end

--页面返回
--extra:不分当前是View,Mgr,Scene,均可返回
function PCore.Back()
    if PCore.curScene == nil then 
        return 
    end
    --
    local mgrlist = PCore.curScene.stack
    local mgrcnt  = table.nums(mgrlist)
    --
    if mgrcnt > 0 then
        local mgr = mgrlist[mgrcnt]
        if mgr:IsMainMgr() then
            if #mgr.stack > 0 then
                PCore.CloseView(PCore.CLOSE_AUTO,false)
            else
                PCore.BackScene()
            end
        else
            if #mgr.stack > 0 then
                PCore.CloseView(PCore.CLOSE_AUTO,false)
            else
                PCore.CloseMgr()
            end
        end
    else
        PCore.BackScene()
    end
    PLog("PCore.Back")
end

--关闭当前栈中的View
function PCore.CloseStackView(name)
    if PCore.curMgr then
       PCore.curMgr:CloseStackView(name)
    end
end

--关闭当前栈中的所有的View
function PCore.CloseStackViews()
    if PCore.curMgr then
       PCore.curMgr:CloseViews()
    end
end

--关闭指定Mgr下的View
function PCore.CloseMgrViews(mgrname)
    if PCore.curScene then
       PCore.curScene:CloseMgrViews(mgrname)
    end
end

--关闭当前栈中的Mgr
function PCore.CloseStackMgr(name)
    if PCore.curScene then
       PCore.curScene:CloseStackMgr(name)
    end
end

--获取当前View
function PCore.GetCurView()
    return PCore.curView 
end

--获取当前Mgr
function PCore.GetCurMgr()
    return PCore.curMgr 
end

--获取当前的Mgr的名字
function PCore.GetCurMgrName()
    if PCore.curMgr then
        return PCore.curMgr.name
    end
    return nil
end

--获取当前的View的name
function PCore.GetCurViewName()
    if PCore.curView then
        return PCore.curView.name
    end
    return nil
end

--获取当前的Scene的name
function PCore.GetCurSceneName()
    if PCore.curScene then
        return PCore.curScene.name
    end
    return nil
end

--获取当前的Scene的MainMgr的name
function PCore.GetSceneMgrName()
    if PCore.curScene and PCore.curScene.mmgr then
        return PCore.curScene:GetMainMgrName()
    end
    return nil
end

--获取当前的页面(可能是Mgr可能是View)
function PCore.GetCurPage()
    local view = PCore.GetCurView()
    if view then
        return view.ref 
    end
    local mgr = PCore.GetCurMgr()
    if mgr then
        return mgr.ref 
    end
    local mmgr = PCore.curScene.mmgr
    if mmgr then
        return mmgr.ref 
    end
    print("Pcore ref:cur mgr and view is nil")
end


--获取当前的页面的名字(可能是Mgr可能是View)
function PCore.GetCurPageName()
    local view = PCore.GetCurView()
    if view then
        return view.name 
    end
    local mgr = PCore.GetCurMgr()
    if mgr then
        return mgr.name 
    end
    local mmgr = PCore.curScene.mmgr
    if mmgr then
        return mmgr.name 
    end
    print("Pcore name:cur mgr and view is nil")
end

--修改指定View的参数(1.table页签切换参数改变)
function PCore.SetViewStartArags(name,sargs)
    if not PCore.curScene then return end
    local mgrlist = PCore.curScene.stack
    for idx=#mgrlist, 1, -1 do 
        local viewlist = mgrlist[idx].stack
        for idx=#viewlist, 1, -1 do 
            local view = viewlist[idx]
            if view.name == name then
                view.sargs = sargs
                return
            end
        end
    end
end

--修改指定Mgr的参数
function PCore.SetMgrStartArags(name,sargs)
    if not PCore.curScene then return end
    local mgrlist = PCore.curScene.stack
    for idx=#mgrlist, 1, -1 do 
        local mgr = mgrlist[idx]
        if mgr.name == name then
            mgr.sargs = sargs
            return 
        end
    end
end

---设置mgr是否经历OnPause和OnResume
function PCore.SetMgrBackGround(mgrname,background)
    if not PCore.curScene then return end
    local mgrlist = PCore.curScene.stack
    for idx=#mgrlist, 1, -1 do 
        local mgr = mgrlist[idx]
        if mgr.name == mgrname then
            mgr.ispause = background
            return 
        end
    end
end

--获取当前场景该Mgr所在的栈层
function PCore.GetMgrCell(name)
    if PCore.stack then
        local cnt = #PCore.curScene.stack
        for i=1,cnt do
            if PCore.curScene.stack[i].name == name then
                return i
            end
        end
    end
    return 0
end

--获取View是否在栈中打开
function PCore.IsViewOpened(name)
    if not PCore.curScene then return end
    local mgrlist = PCore.curScene.stack
    for idx=#mgrlist, 1, -1 do 
        local viewlist = mgrlist[idx].stack
        for idx=#viewlist, 1, -1 do 
            local view = viewlist[idx]
            if view.name == name then
                return true,view.ref
            end
        end
    end
    return false,nil
end

--获取Mgr是否在当前栈中打开
function PCore.IsMgrOpened(name)
    if not PCore.curScene then return end
    local mgrlist = PCore.curScene.stack
    for idx=#mgrlist, 1, -1 do 
        local mgr = mgrlist[idx]
        if mgr.name == name then
            return true,idx,idx == #mgrlist
        end
    end
    return false,nil,nil
end

--跳转到栈中指定Scene
function PCore.BackToMgr(name,args)
    if not PCore.curScene then return end
    PCore.curScene:BackToMgr(name,args)
    PCore.curMgr = PCore.curScene.cmgr
end

--添加事件
function PCore.AddPageEvt(evttp, func)
    PCore.listeners[evttp] = func
end

--删除事件
function PCore.RmvPageEvt(evttp)
    if PCore.listeners[evttp] then
        PCore.listeners[evttp] = nil
    end
end

--容错处理
function PCore.DoSafeFunc(func,handle)
    AppUser.DoSafeFunc(func)
    local errormsg = AppUser.GetLuaError()
    if errormsg then
        Utils.RemoteErrorLog("PageMgr.DoSafeFunc:"..errormsg)
        MessageInfo.ShowMsgError("page_error")
        if handle then handle() end
    end
end

--场景加载完毕事件
function PCore.AddSceneLoadedEvt(func)
    PCore.loaded = func
end

--场景加载完毕事件
function PCore.OnSceneLoadedEvt()
    if PCore.loaded then
        PCore.loaded()
        PCore.loaded = nil
    end
end

--分发事件
function PCore.Dispatch(evttp, ...)
    if evttp == nil then return end
    local func = PCore.listeners[evttp]
    if func then func(...) end
end

--清理所有事件
function PCore.ClearEvt()
    PCore.listeners = {}
end

--获取跳转
--name: mgr/scene(只支持Mgr)
--args: 未Pack,提供给Start使用
function PCore.GoTo(name,args)
    --Scene
    if string.find(name,"Scene") then
        PCore.EnterScene(name,args)
    end
    --Mgr
    if string.find(name,"Mgr") then
        --如果说是当前场下打开就回退到该Mgr
        if PCore.IsMgrOpened(name) then
            PCore.BackToMgr(name,args)
        else
            PCore.OpenMgr(name,args)
        end
    end
end

--红点相关
function PCore.RedPointEventDispath( tag )
    if tag == "Clear" then
        RedPointMgr.RemoveAllEvent()
    elseif tag == "Act" then
        Utils.Delay(RedPointMgr.ActEvents,0.5)
    end

end

--日志输出
function PLog(tag)
    if not ConstantConfig.enableLog then return end
    --
    local function Follow(scene)
        local ctn = {}
        local tscene = clone(scene)
    
        local include = {
            ["name"]      = true,
            ["stack"]     = true,
            ["ismain"]    = true,
            ["active"]    = true,
            ["closeType"] = true,
            ["lifeState"] = true,
            ["closelast"] = true,
        }
    
        local function stack(obj)
            for k,v in pairs(obj) do
                if not include[k] then
                    obj[k] = nil
                end
    
                if k == "stack" then
                    for k,v in pairs(v) do
                        stack(v)
                    end
                end
            end
            return obj
        end
        return stack(tscene)
    end 
    
    if PCore.stack then
        local stack = clone(PCore.stack)
        for idx=#stack,1,-1 do
            stack[idx] = Follow(stack[idx])
        end
        local viewname  = PCore.curView  == nil and "none" or PCore.curView.name 
        local mgrname   = PCore.curMgr   == nil and "none" or PCore.curMgr.name 
        local scenename = PCore.curScene == nil and "none" or PCore.curScene.name 
        WLog(tag.."页面栈信息:",stack,scenename.."->"..mgrname.."->"..viewname)
    end
end
    

