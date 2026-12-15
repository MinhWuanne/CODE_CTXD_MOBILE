MeteorPool = MeteorPool or {}
MeteorPool.pic = "ctx_shenglin"

MeteorView = class("MeteorView")
function MeteorView:ctor()
    self.ivlx = display.newFrame()
    self.ivlx:NotReleaseByParent()
    self.ivlx:SetFileInfo("Data/Art/UI_new/show/ui_show.plist")
    self.ivlx:SetFrame(MeteorPool.pic)
    self.ivlx:SetAnchorPoint(cc.p(1,0.5))
    self.ivlx:Hide()
end

function MeteorView:SetParent(parent)
    if parent then
        parent:AddChild(self.ivlx)
    end
end

function MeteorView:Show(from,to,rotate,scale,time,ar,cb)
    self.ivlx:SetLocalPos(from)
    self.ivlx:SetLocalScale(scale)
    self.ivlx:SetLocalRotate(rotate)
    self.ivlx:SetAnchorPoint(ar)
    self.ivlx:Show()

    local action = wolf.DoMoveBy:Create(time, cc.pSub(to,from))
    self.ivlx:RunAction(action)    
    action:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        if cb then cb() end
    end)
end

function MeteorView:ShowCross(from,to,rotate,scale,time,ar,cb)
    self.ivlx:SetLocalPos(from)
    self.ivlx:SetLocalRotate(rotate)
    self.ivlx:SetAnchorPoint(ar)
    self.ivlx:Show()
    self.ivlx:SetLocalScale(cc.p(-0.2,0.2))
    self.ivlx:SetLocalAlpha(255)

    local a1  = wolf.DoSpawn:Create(wolf.DoMoveBy:Create(time,cc.pSub(to,from)),wolf.DoScaleTo:Create(time,scale.x,scale.y),wolf.DoEaseExponentialIn:Create(wolf.DoFadeOut:Create(time)))
    local seq = wolf.DoSequence:Create(a1, wolf.DoCallFunc:Create(function ()
        if cb then cb() end
    end))
    self.ivlx:RunAction(seq)
end

function MeteorView:LeaveParent()
    if self.ivlx then
        self.ivlx:Hide()
        self.ivlx:LeaveParent()
        self.ivlx:SetLocalRotate(0)
        self.ivlx:SetLocalScale(cc.p(1,1))
        self.ivlx:SetLocalPos(cc.p(0,0))
    end
end

function MeteorView:Free()
    if self.ivlx then
        self:LeaveParent()
        self.ivlx:UnActive()
        self.ivlx = nil
    end
end

function MeteorPool.Init()
    MeteorPool.Start()
end

function MeteorPool.Free()
    MeteorPool.Over()
end

function MeteorPool.Start()
    MeteorPool.viewpool = {}
    for idx=1,35 do
        table.insert(MeteorPool.viewpool,MeteorView.new())
    end
end

function MeteorPool.Over()
    if MeteorPool.viewpool then
        for k,rp in pairs(MeteorPool.viewpool) do
            rp:Free()
        end
        MeteorPool.viewpool = {}
    end
end

function MeteorPool.SetPic(pic)
    MeteorPool.pic = pic or "ctx_shenglin"
end

local index = 1
function MeteorPool.BorrowMeteor(parent)
    if #MeteorPool.viewpool > 0 then
        local LxView = table.remove(MeteorPool.viewpool)
        -- print("借出流星,剩余:"..#MeteorPool.viewpool)
        LxView:SetParent(parent)
        return LxView
    else
        local LxView = MeteorView.new()
        index = index + 1
        LxView:SetParent(parent)
        table.insert(MeteorPool.viewpool,LxView)
        -- print("创建流星数量：" .. index)
        return MeteorPool.BorrowMeteor()
    end
end

function MeteorPool.ReturnMeteor(LxView)
    LxView:LeaveParent()
    table.insert(MeteorPool.viewpool, LxView)
    -- print("歸還流星,剩余:"..#MeteorPool.viewpool)
end



