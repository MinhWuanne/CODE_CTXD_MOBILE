PMgr = class("PMgr")
--创建
--name:页面的名字(全局唯一)，不是Path 如：LoginMgr 
--sargs:start 参数
--cargs:ctor  参数
function PMgr:ctor(name,sargs,ismain)
    --页面名称
    self.name       = name
    --对应引用
    self.ref        = GPageMap[name]

    --start参数
    self.sargs      = sargs
    --是否MainMgr
    self.ismain     = ismain or false
    --Mgr stack(所有的ClZ都有归属的MGRR)
    self.stack      = {}
    --当前的View
    self.cview      = nil

    --关闭方式(自然返回关闭,切换场景关闭)
    self.closeType  = PCore.CLOSE_NONE
    --生命状态
    self.lifeState  = PCore.LIFE_NONE
    --活动属性
    self.active     = self.ref.__active or PCore.ACTIVE.OVER 
    --页面打开title模式
    self.mode       = TitleType.normal

    --是否pause
    self.ispause    = false
end

--页面激活
function PMgr:Start()
    self.lifeState = PCore.LIFE_START
    self.closeType = PCore.CLOSE_NONE

    local func = function()
        self.ref.Start(Common.Unpack(self.sargs))
        self:ReStartViews()
        PCore.RedPointEventDispath("Act")
    end

    PCore.DoSafeFunc(func,function(...)
        if self.ismain == true then
            PCore.AddSceneLoadedEvt(self.DoException)
        else
            PCore.Back()
        end
    end)
end

--页面销毁
function PMgr:Over(closeType)
    if self.lifeState == PCore.LIEF_OVER then 
        return 
    end

    self.lifeState = PCore.LIEF_OVER
    self.closeType = closeType

    for idx=#self.stack, 1, -1 do
        local view = self.stack[idx]
        if view.closeType ~= PCore.CLOSE_LAST then
            view:Over(self.closeType)
        else
            view:Over(PCore.CLOSE_LAST)
        end
    end

    PCore.DoSafeFunc(function()
        self.ref.Over()
        self.cview = nil
        PCore.RedPointEventDispath("Clear")
    end,function()
        if self.ref.OverUI then
            self.ref.OverUI()
        end
        self.cview = nil
        PCore.RedPointEventDispath("Clear")
    end)
end

--页面操作
function PMgr:IntentWithFreeMm(startargs)
    if self.ref.Intent == nil then return end

    local lastmgr = PCore.GetCurMgrName()
    PResc.FreeMemory(function ()
        print("XP:Back home Page")
        PCore.DoSafeFunc(function()
            self.ref.Intent(Common.Unpack(startargs or self.sargs))
        end)
    end,lastmgr,true)
end

function PMgr:Intent(startargs)
    if self.ref.Intent == nil then return end
    PCore.DoSafeFunc(function()
        self.ref.Intent(Common.Unpack(startargs or self.sargs))
    end)
end

function PMgr:Hide()
    if self.ref.Hide == nil then return end
    self.lifeState = PCore.LIEF_HIDE
    PCore.DoSafeFunc(function()
        self.ref.Hide()
    end)
end

function PMgr:Show()
    if self.ref.Show == nil then return end
    self.lifeState = PCore.LIEF_SHOW
    PCore.DoSafeFunc(function()
        self.ref.Show()
        self:ReStartViews()
    end,self.DoException)
end

--销毁
function PMgr:Free()
    for k,v in pairs(self) do
        v = nil
    end
end

--页面异常处理
function PMgr:DoException()
    local name = PCore.GetCurSceneName()
    Utils.Delay(function()
        if name == "WorldScene" then
            PageMgr.ReLogin()
            return
        end
        if name == "CapitalScene" then
            PCore.EnterScene("WorldScene")
            return
        end
        if name ~= "WorldScene" and name ~= "LoginScene" then
            PCore.BackScene()
            return
        end
    end,1/30)
end

--获取当前页面状态
function PMgr:GetLifeState()
    return self.lifeState
end

--判断页面否是Self
--page:就是Page(Class)
function PMgr:IsPageSelf(page)
    return page.id == self.id
end

--主Mgr是否有过OnPause
function PMgr:IsPagePaused()
    return self.ispause
end

--stack 入栈(只允许MGR调用)
--page：只允许是CLZ的Page
function PMgr:PushView(pview)
    table.insert(self.stack,pview)
    --if AView 弹出 BView,BView 强制关闭 AView
    if self.cview and pview.closelast then
        if self.cview.active == PCore.ACTIVE.NONE then
            self.cview:Over(PCore.CLOSE_LAST)
        end
    end
    self.cview = pview
end

--stack 出栈(只允许MGR调用)
function PMgr:PopView(closeType,showlast)
    local closelast = false
    if #self.stack > 0 then
        if self.cview then
            closelast = self.cview.closelast
            self.cview:Over(closeType)
            table.remove(self.stack)
        end
    end
    if #self.stack > 0 then
        local function RemoveCloseView()
            --删掉当前已经关闭AView记录
            table.remove(self.stack)
            if #self.stack > 0 then
                self.cview = self.stack[#self.stack]
                UITitle.ShowTitle(self.cview.name, self.mode)
            else
                self.cview = nil
            end 
        end

        self.cview = self.stack[#self.stack]
        --if AView进入BView,BView强制关闭AView,BView返回时,要显示AView
        if closelast then
            if showlast then
                self.cview:ReStart()
            else
                RemoveCloseView()
            end
        end
    else
        UITitle.ShowTitle(self.name, self.mode)
        self.cview = nil
    end
end

function PMgr:SetTitleMode(mode)
    self.mode = mode
end

--删除栈中的View(不调用下个View的Start)
function PMgr:CloseStackView(name)
    for idx=#self.stack, 1, -1 do 
        local view = self.stack[idx]
        if view.name == name then
            view:Over()
            table.remove(self.stack,idx)
            return 
        end
    end
    WLog("Warning:没有找到指定View"..name)
end

--关闭栈中所有的View
function PMgr:CloseViews()
    for idx=#self.stack, 1, -1 do 
        self.stack[idx]:Over()
    end
    self.stack = {}
end

--启动栈中本Mgr的View
function PMgr:ReStartViews()
    for i,view in ipairs(self.stack) do
        if view.closeType ~= PCore.CLOSE_LAST then
            view:ReStart()
        end
        self.cview = view
    end
end

--是否是主Mgr
function PMgr:IsMainMgr()
    return self.ismain
end

--是否over状态
function PMgr:IsOverLife()
    return self.lifeState == PCore.LIEF_OVER
end
