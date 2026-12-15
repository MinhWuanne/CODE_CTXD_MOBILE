RedPointPool = RedPointPool or {}

---------------------------------------------------------------

--小红点
RpView = class("RpView")

function RpView:ctor()
    self.rtview = display.newFrame()
    self.rtview:NotReleaseByParent()
    self.rtview:SetAnchorPoint(cc.p(0.5, 0.5))
    self.rtview:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
    self.rtview:SetFrame("common_ts_1")
    self.rtview:SetNodeName("RP")

    self.name = display.newText()
    self.name:SetAnchorPoint(cc.p(0.5,0))
    self.name:Hide()
    self.rtview:SetRenderLayer(20)
    self.rtview:AddChild(self.name)
end

function RpView:Free()
    if self.rtview then
    	self.rtview:UnActive()
    	self.rtview = nil
        self.name   = nil
    end
end

function RpView:SetVisible(state)
    if self.rtview then
    	self.rtview:SetVisible(state)
    end
end

function RpView:SetParent(parent)
    if self.rtview then
        self.rtview:Show()
        parent:AddChild(self.rtview)
    end
end

function RpView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function RpView:SetLocalPos(pos)
    if self.rtview then
    	self.rtview:SetLocalPos(pos)
    end
end

function RpView:SetName(name)
    if self.name then
        self.name:SetTextStr(name)
    end
end

---------------------------------------------------------------

local _rp_pool     = {}
local _rp_pool_ogl = {}

function RedPointPool.Init()
    _rp_pool       = {}
    _rp_pool_ogl   = {}
    for idx=1,20 do
        local rpview = RpView.new()
    	table.insert(_rp_pool, rpview)
        table.insert(_rp_pool_ogl, rpview)
    end
end

function RedPointPool.Free()
    for k,rp in pairs(_rp_pool_ogl) do
        rp:Free()
    end
    _rp_pool_ogl = {}
    _rp_pool = {}
end

function RedPointPool.Start()
end

function RedPointPool.Over()
end

--借出小红点
function RedPointPool.BorrowRP()
    if #_rp_pool > 0 then
        local rpview = table.remove(_rp_pool)
        return rpview
    else
        local rpview = RpView.new()
        table.insert(_rp_pool, rpview)
        table.insert(_rp_pool_ogl, rpview)
        return RedPointPool.BorrowRP()
    end
end

--归还小红点
function RedPointPool.ReturnRP(rpview)
    rpview:LeaveParent()
    rpview:SetName(RedPointMgr.DEFAULT_ID)
    table.insert(_rp_pool, rpview)
end
