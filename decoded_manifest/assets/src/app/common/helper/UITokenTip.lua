UITokenTip = UITokenTip or {}

UIViewTip = class("UIViewTip")
local path = "Data/Art/Layout/world_token_detail.layout"

function UIViewTip:ctor()
    self.rootview = wolf.UnitUIMgr:GetInstance():GetUI(path, true)
    self.btnclose = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/btnclose") 
    self.btnclose:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        UITokenTip.isshow = false
        self.rootview:PlayHide()
    end)
    self.rootview:AddEventLua(Evt.Evt_Core_UI_Hide_Over, function()
        self:Over()
    end)

    self.lbtitle = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/lbtitle")
    self.lbname1 = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/pnltk/lbname1")
    self.lbdesc1 = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/pnltk/lbdesc1")

    self.ivbg    = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/pnltk/ivbg")
    self.ivtk    = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/pnltk/ivtoken")

    self.pnbuy   = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/pnlbuy")
    self.rtlb    = wolf.UnitUIMgr:GetUINode(self.pnbuy,    "rtlb") 
    self.rootview:Hide()
end

function UIViewTip:Start(tokenid)
    self.rootview:Hide()
    self.rootview:PlayShow()

    self.tokencfg = Config.GetData("token")
    for k,v in pairs(self.tokencfg) do
        if tonumber(v.id) == tonumber(tokenid) then
            self.data = v
        end
    end
    if self.data == nil then return end

    self.lbname1:SetTextStr(self.data.name)
    self.lbdesc1:SetTextStr(self.data.intro)
    self.lbtitle:SetTextStr(self.data.extra_intro)

    self.ivbg:UseShader(ShaderType.to_color, true, "60,28,101,1") 
    self.ivtk:SetImageInfo(self.data.pic)

    self.ivtk:SetLocalPos(cc.p(45+15,155+15))
    self.ivtk:SetLocalScale(cc.p(1.2,1.2))
    self.pnbuy:Hide()
end

function UIViewTip:ReleaseTimer()
    if self.timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
        self.timer = nil
    end
end

function UIViewTip:CreateTimer(func)
    self:ReleaseTimer()
    self.timer = wolf.TimerMgr:GetInstance():CreateTimer(func, 1, false)
end

function UIViewTip:ShowBuy(itemInfo,buyFunc)
    self.pnbuy:Show()
    wolf.UnitUIMgr:GetUINode(self.pnbuy, "lbnum"):SetTextStr(itemInfo.buyInfo.num)
    local ivcost = wolf.UnitUIMgr:GetUINode(self.pnbuy, "ivcost")
    local btbuy  = wolf.UnitUIMgr:GetUINode(self.pnbuy, "btn")
    btbuy:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
        self:Over()
        buyFunc()
    end)
    UIicon.SetIcon(ivcost, itemInfo.buyInfo.type)
    ivcost:SetLocalScale(cc.p(0.5,0.5))

    local time = itemInfo.GetTime()
    itemInfo.countdownTime = time > 0 and time or 0

    local function ShowBuyTimes(itemInfo)
        local font = itemInfo.maxTimes == itemInfo.boughtTimes and "new_ts4" or "new_ts1"
        local time = " "..(itemInfo.maxTimes - itemInfo.boughtTimes).."/"..itemInfo.maxTimes
        self.rtlb:SetTextStr(Utils.GenerateHtmlStr({"store_buy_tips_2", "new_ts1", 20},{time, font, 20}))
        btbuy:SetUIState((itemInfo.maxTimes - itemInfo.boughtTimes) > 0 and true or false)
    end

    local function ShowCntDown(itemInfo)
        local downtime = itemInfo.countdownTime/1000
        local msgtitle = Utils.GetString("store_tips_4")
        self.rtlb:SetTextStr(Utils.GenerateHtmlStr({Utils.Time2MS(downtime)..msgtitle, "new_ts4", 20}))

        self:ReleaseTimer()
        self:CreateTimer(function()
            downtime = downtime - 1
            if downtime >= 0 then
                if self.rtlb then
                    self.rtlb:SetTextStr(Utils.GenerateHtmlStr({Utils.Time2MS(downtime)..msgtitle, "new_ts4", 20}))
                end
            else
                self:ReleaseTimer()
                ShowBuyTimes(itemInfo)
            end
        end)
    end

    if itemInfo.pass then
        if itemInfo.countdownTime and itemInfo.countdownTime > 0 then 
            btbuy:SetUIState(false)
            ShowCntDown(itemInfo)
        else
            ShowBuyTimes(itemInfo)
        end
    else
        btbuy:SetUIState(false)

        local limit = string.gsub(itemInfo.limit, "^%s*(.-)%s*$", "%1")
        self.rtlb:SetTextStr(Utils.GenerateHtmlStr({limit, "new_ts3", 20}))
    end
end

function UIViewTip:Over()
    self:ReleaseTimer()
    if self.rootview then
        self.rootview:BreakPlay()
        self.rootview:LeaveParent()
        wolf.UnitUIMgr:GetInstance():RemoveUI(path)
        self.rootview = nil
        self.rtlb     = nil
    end
    UITokenTip.isshow = false
end

function UITokenTip.Init()
    UITokenTip.isshow = false
end

function UITokenTip.Start()
end

function UITokenTip.Over()
end

function UITokenTip.Free()
end

function UITokenTip.ShowTokenTip(tokenid)
    if UITokenTip.isshow then return end
    UITokenTip.isshow = true
    if UITokenTip.view then
        UITokenTip.view:Over()
        UITokenTip.view = nil
    end
    UITokenTip.view = UIViewTip.new()
    UITokenTip.view:Start(tokenid)
end


function UITokenTip.BuyToken(data,buyFunc)
    if UITokenTip.isshow then return end
    UITokenTip.isshow = true
    if UITokenTip.view then
        UITokenTip.view:Over()
        UITokenTip.view = nil
    end
    UITokenTip.view = UIViewTip.new()
    UITokenTip.view:Start(data.itemId)
    UITokenTip.view:ShowBuy(data,buyFunc)
end