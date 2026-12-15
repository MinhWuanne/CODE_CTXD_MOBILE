local BoundlessDungeonHero = class("BoundlessDungeonHero")

function BoundlessDungeonHero:ctor()
    self.root = wolf.UnitUIMgr:GetUINode(BoundlessDungeonMgr.ui_layout, "Layout_hero/root")

    self.pnlCard = wolf.UnitUIMgr:GetUINode(self.root, "Panel_card")
    self.pnlInfo = wolf.UnitUIMgr:GetUINode(self.root, "Panel_info")

    self.attrView = require("src.app.hero.view.TabHeroAttr").new(self.pnlInfo)
end

function BoundlessDungeonHero:Start(chapter, level, hero_info, is_self, call_back)
    UITitle.SetTitleUIBack(function ( ... )
        PageMgr.CloseView()

        if call_back ~= nil then call_back() end
    end)

    local heroDef = clone(hero_info)
    heroDef.lv = 1
    local champId = HeroConfig.GetHeroInfoByPic(heroDef.pic)

    -- 背景
    local image_hero = wolf.UnitUIMgr:GetUINode(self.root, "hero_pic")
    image_hero:SetImageFileInfo("Data/Art/Frame/pic/hero/" .. heroDef.pic .. ".plist")
    image_hero:SetImageInfo(heroDef.pic)
    image_hero:SetLocalAlpha(150)

    -- 卡牌
    UIHeroCard.SetPanelCardUI(self.pnlCard, heroDef)

    -- 宿命
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.heroData = (require "src.app.drawCard.data.HeroDef").new()
            self.heroData:SetData(recv_data.data)
            
            -- 信息
            self.attrView:Start(champId, self.heroData, true)
        end
    end
    if not is_self then
        Network.Send_A("hero@getNpcHeroAttr", {["heroId"] = hero_info.id}, Recv)
    else
        Network.Send_A("hero@getAttr", {["champId"] = champId}, Recv)
    end 

    --
    self.root:Show()
end

function BoundlessDungeonHero:Over()
    self.root:Hide()

    self.attrView:Over()
    self.heroData = nil
end

return BoundlessDungeonHero