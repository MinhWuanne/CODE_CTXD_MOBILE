
UICoverMgr = UICoverMgr or {}

UICoverMgr.START      = 0
UICoverMgr.DEFAULT    = -1

UICoverMgr.ST = 0.3
UICoverMgr.LT = 0.3

CoverView = class("CoverView")

function CoverView:ctor()
    self.rtview = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/guide_cover.layout", true)
    wolf.UnitUIMgr:GetInstance():ShowUI(self.rtview)
    self.rtview:Hide()
    self.ivdebug = wolf.UnitUIMgr:GetUINode(self.rtview,"rootview/debug")
    self.ivdebug:SetVisible(ConstantConfig.isDebug)
end

function CoverView:Show()
    if self.rtview then
        self.rtview:Show()
        wolf.UnitUIMgr:GetInstance():ToTop(self.rtview)
    end
end

function CoverView:Hide()
    if self.rtview then
        self.rtview:Hide()
    end
end

function CoverView:Free()
    self.rtview = nil
end

function UICoverMgr.Init()
    UICoverMgr.rootview = nil
    UICoverMgr.limit    = 2
    UICoverMgr.cursor   = UICoverMgr.DEFAULT 
    UICoverMgr.timer    = UICoverMgr.DEFAULT 

    UICoverMgr.isfunc   = true
end

function UICoverMgr.Free() 
    UICoverMgr.rootview = nil
end

function UICoverMgr.ShowDelay(limit)
    if not UICoverMgr.isfunc then return end
         
    if not UICoverMgr.rootview then
        UICoverMgr.rootview = CoverView.new() 
    end

    UICoverMgr.limit = limit

    if limit > 0 then
        UICoverMgr.cursor =  UICoverMgr.START
    end
end

function UICoverMgr.Show() 
    if not UICoverMgr.isfunc then return end

    UICoverMgr.cursor  = UICoverMgr.DEFAULT 
    UICoverMgr.timer   = UICoverMgr.DEFAULT 

    if not UICoverMgr.rootview then
        UICoverMgr.rootview = CoverView.new() 
    end
    UICoverMgr.rootview:Show()
end

function UICoverMgr.Close() 
    if not UICoverMgr.isfunc then return end

    UICoverMgr.cursor  = UICoverMgr.DEFAULT 
    UICoverMgr.timer   = UICoverMgr.DEFAULT 
    if UICoverMgr.rootview then
        UICoverMgr.rootview:Hide()
    end
end

function UICoverMgr.Update(delta) 
    if not UICoverMgr.isfunc then return end
    if UICoverMgr.rootview == nil then return end

    if UICoverMgr.cursor == UICoverMgr.START then 
        UICoverMgr.timer = UICoverMgr.timer + delta

        if UICoverMgr.timer <= UICoverMgr.limit then
            UICoverMgr.rootview:Show()
        else
            UICoverMgr.rootview:Hide()
            UICoverMgr.cursor = UICoverMgr.DEFAULT 
            UICoverMgr.timer  = UICoverMgr.DEFAULT 
        end
    end
end