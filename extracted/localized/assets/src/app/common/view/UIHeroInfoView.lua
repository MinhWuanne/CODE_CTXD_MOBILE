local UIHeroInfoView = class("UIHeroInfoView")

function UIHeroInfoView:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/ui_hero_info.layout")

    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_hero_info/Panel_hero_info")

    self.pnlCard = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_card")
    self.pnlInfo = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_info")

    self.hero_bg = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_hero_info/Panel_hero_bg/panel_hero")
    self.hero_pic = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_hero_info/Panel_hero_bg/hero_pic")
    self.pnl_chip_pro = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_hero_info/Panel_hero_info/Panel_chip_pro")
    self.pnl_chip_pro:Show()
    local btn_add = wolf.UnitUIMgr:GetUINode(self.pnl_chip_pro, "btn_add")
    btn_add:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( )
        PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SoliderUpstarData(self.heroDef), nil))
    end)

    self.attrView = require("src.app.hero.view.TabHeroAttr").new(self.pnlInfo)
end

function UIHeroInfoView:Start(champId, closeFunc, uiTitlePic, curPage, getHeroByPageFunc,chipDef)
    self.champId = champId
    self.chipDef = chipDef
    if closeFunc and "function" == type(closeFunc) then
        self.closeFunc = closeFunc
    end

    if curPage and getHeroByPageFunc and "function" == type(getHeroByPageFunc) then
        self.curPage = curHeroPos
        self.getHeroByPageFunc = getHeroByPageFunc
    end

    self:_ResetUI()

    self:_ChangeHero(self.champId)
    self:_CheckPageState()

    UITitle.SetTitle("UIHeroInfoView", "ui_hero_info.layout", 0, uiTitlePic or "title_jiuguan")
end

function UIHeroInfoView:Over()
    print("UIHeroInfoViewOver")
    if self.layout then
        self.attrView:Over()
        wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
        self.layout = nil

        self.champId = -1
        self.heroDef = nil

        if self.closeFunc then
            self.closeFunc()
        end
        local curMgr = PageMgr.GetCurMgrName()
        if curMgr and UITitle.pagelist and UITitle.pagelist[curMgr] then
            UITitle.ShowTitle(curMgr)
        end
        HeroConfig.ResetHeroConfig()
    end
end

function UIHeroInfoView:_ChangeHero(champId)
    self.champId = champId
    self:_GetHeroInfo(function() self:_UpdateUI() end)
end

function UIHeroInfoView:_ResetUI()
    self.pnlCard:Hide()
end

function UIHeroInfoView:_GetHeroInfo(callback)
    local champId = self.champId

    local function Recv(evt_data)
        if self.champId ~= champId then return end

        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.heroDef = (require "src.app.drawCard.data.HeroDef").new()
            self.heroDef:SetData(recv_data.data.heroInfo)
            self.heroDef.itemId = recv_data.data.itemId
            if self.chipDef then
                self.heroDef.itemId = recv_data.data.heroInfo.chipId
                self.heroDef.type = 102
            end

            self.heroData = (require "src.app.drawCard.data.HeroDef").new()
            self.heroData:SetData(recv_data.data)
            if callback then callback() end
        end
    end

    Network.Send_A("hero@getAttr", {["champId"] = self.champId}, Recv) 
end

function UIHeroInfoView:_UpdateUI()
    self.pnlCard:Show()
    local hero_datas = Config.GetDataWithId("hero", "champ_id")             
    self.heroDef.quality = tonumber(hero_datas[tostring(self.champId)].aptitude)
    UIHeroCard.SetPanelCardUI(self.pnlCard, self.heroDef)
    HeroConfig.UpdateHeroPic(self.hero_pic, self.champId, false, true,nil,self.hero_bg)
    self.hero_pic:Hide()
    self.hero_bg:SetLocalAlpha(150)

    if self.chipDef then
        local label = wolf.UnitUIMgr:GetUINode(self.pnl_chip_pro, "label")
        --
        label:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("card_chip_title")..self.chipDef.cur.."/"..self.chipDef.max)
        local ProgressBar_chip = wolf.UnitUIMgr:GetUINode(self.pnl_chip_pro, "ProgressBar_chip")
        ProgressBar_chip:SetMaxNum(self.chipDef.max)
        ProgressBar_chip:SetCurNum(self.chipDef.cur , true)
        self.pnl_chip_pro:Show()
        -- self.pnlCard:SetUIState(false)
    else
        -- self.pnlCard:SetUIState(true)
        self.pnl_chip_pro:Hide()
    end

    self.attrView:Start(self.champId, self.heroData, true)
end

function UIHeroInfoView:_CheckPageState()
    if self.curPage then
        local champId, heroDef = self:getHeroByPageFunc(self.curPage - 1)
        if not champId and not heroDef then
        else
        end

        local champId, heroDef = self:getHeroByPageFunc(self.curPage + 1)
        if not champId and not heroDef then
        else
        end
    else

    end
end

function UIHeroInfoView:_PageUp()
    self.curHeroPos = self.curHeroPos - 1
    self:_ChangeHero(self:getHeroByPageFunc(self.curPage))
    self:_CheckPageState()
end

function UIHeroInfoView:_PageDown()
    self.curHeroPos = self.curHeroPos + 1
    self:_ChangeHero(self:getHeroByPageFunc(self.curPage))
    self:_CheckPageState()
end

return UIHeroInfoView