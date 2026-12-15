PView = class("PView")

--创建
--name:页面的名字(全局唯一)，不是Path 如：LoginView
--sargs:start 参数
--cargs:ctor  参数
function PView:ctor(path,sargs,cargs,closelast)
    local list  = string.split(path,".")
    --页面名称
    self.name   = list[#list]
    --页面Path
    self.path   = path
    
    --start参数
    self.sargs  = sargs
    --ctor参数
    self.cargs  = cargs
    
    --关闭LastView
    self.closelast  = closelast
    --关闭方式
    self.closeType  = PCore.CLOSE_NONE
    --生命状态
    self.lifeState  = PCore.LIFE_NONE
    --活动属性
    self.active     = PCore.ACTIVE.NONE

    local func = function()
        self.ref    = (require(path)).new_safe(Common.Unpack(cargs))
    end
    PCore.DoSafeFunc(func,function()
        self:Over()
    end)
end

--页面重新激活
function PView:ReStart()
    self.ref = (require(self.path)).new_safe(Common.Unpack(self.cargs))
    self.lifeState = PCore.LIFE_START
    self.closeType = PCore.CLOSE_NONE
    local func = function()
        self.ref:Start(Common.Unpack(self.sargs))
        PCore.RedPointEventDispath("Act")
    end
    PCore.DoSafeFunc(func,PCore.CloseView)
    if PEvent.Regards[self.name] then
        PCore.Dispatch(PEvent.Regards[self.name]["STT"]) 
    end
end

--页面激活
function PView:Start()
    self.lifeState = PCore.LIFE_START
    self.closeType = PCore.CLOSE_NONE
    local func = function()
        self.ref:Start(Common.Unpack(self.sargs))
        PCore.RedPointEventDispath("Act")
    end
    PCore.DoSafeFunc(func,PCore.CloseView)
    if PEvent.Regards[self.name] then
        PCore.Dispatch(PEvent.Regards[self.name]["STT"]) 
    end
end

--页面销毁
function PView:Over(closeType)
    if self.lifeState == PCore.LIEF_OVER then 
        return 
    end
    self.lifeState = PCore.LIEF_OVER
    self.closeType = closeType
    PCore.DoSafeFunc(function()
        self.ref:Over()
    end,function()
        if self.ref.OverUI then
            self.ref:OverUI()
        end
    end)
    if PEvent.Regards[self.name] then
        PCore.Dispatch(PEvent.Regards[self.name]["END"]) 
    end
end

--页面关闭方式
function PView:SetCloseType(closeType)
    self.closeType = closeType
end

--页面操作(args的参数和start的参数一样)
function PView:Intent(args)
    if not self.ref.Intent then return end
    self.ref:Intent(Common.Unpack(args or self.sargs))
end

--获取当前页面状态
function PView:GetLifeState()
    return self.lifeState
end

--判断页面否是Self
--page:就是Page(Class)
function PView:IsPageSelf(page)
    return page.id == self.id
end

