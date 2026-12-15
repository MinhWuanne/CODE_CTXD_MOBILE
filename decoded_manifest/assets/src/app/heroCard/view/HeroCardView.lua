local HeroCardView = class("HeroCardView")

function HeroCardView:ctor(ui)
    self.ui = ui
    
    self.heros_array = {}

    self.box_card       = wolf.UnitUIMgr:GetUINode(self.ui, "panel_card/box_card")
    self.btn_left       = wolf.UnitUIMgr:GetUINode(self.ui, "panel_card/btn_left")
    self.btn_right      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_card/btn_right")
    self.panel_tab      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
    self.btn_formation  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_formation")
    self.btn_chain      = wolf.UnitUIMgr:GetUINode(self.ui, "btn_chain")
    self.btn_chariot    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_chariot")

    self.box_card:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetHeroItem_(event) end)
    self.box_card:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, function(event) self:HideBoxItem_(event) end)
    
    local _tab_txt = {"soldier_recruit_also", "soldier_recruit_none"}
    self.tab_species = UITab.MakeTabVer(self.panel_tab, 206, 678, _tab_txt)

    local function SwitchTab(event)
        local index = event:GetData_int()
        PageMgr.SetMgrStartArags(HeroCardMgr.__cname, Common.Pack(index))
        RedPointMgr.ReturnAllHeroRp(RedPointType.YingXiongLieBiao, self.heros_array)
        self:UpdateUI_(index)
    end
    self.tab_species:AddEventLua(Evt.Evt_Core_UI_Tab_Change, SwitchTab)

    RedPointMgr.AddRdEvent("HeroCardMgr",RedPointType.YiZhaoMu,{},self.tab_species:GetTabControl(0))
    RedPointMgr.AddRdEvent("HeroCardMgr",RedPointType.WeiZhaoMu,{},self.tab_species:GetTabControl(1))
    RedPointMgr.AddRdEvent("HeroCardMgr",RedPointType.BuZhen,{},self.btn_formation)
    RedPointMgr.AddRdEvent("HeroCardMgr",RedPointType.ZhanChe,{},self.btn_chariot)

    local function ToHeroFormation()
        PageMgr.OpenMgr("HeroFormationMgr", Common.Pack(0, nil))
    end
    UnLockMgr.AddBtnEventLua(self.btn_formation, UnLock.EMBATTLE, ToHeroFormation, UnLockMgr.CR)

    local function ToChain()
        if HeroCardMgr.GetHeroBattleCnt() < 9 then
            MessageInfo.ShowMsgError("hero_armys_chain_opened_condition")
            return
        end
        PageMgr.OpenMgr("ChainMgr")
    end
    UnLockMgr.AddBtnEventLua(self.btn_chain, UnLock.CHAIN, ToChain, UnLockMgr.CR)
    UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box_card, 228)

    local function ToChariot(  )
        -- if HeroCardMgr.GetHeroBattleCnt() < 9 then
        --     MessageInfo.ShowMsgError("hero_armys_chain_opened_condition")
        --     return
        -- end
        
        local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            if #data > 0 then
                PageMgr.OpenMgr("ChariotQueMgr")
            else
                MessageInfo.ShowMsgError("chariot_que_none_limit_tip")
            end
        else
            MessageInfo.ShowMsgError("chariot_que_none_limit_tip")
        end
    end

        local ret = Network.Send_A_2("chariot@getPlayerChariotsList",{},recv)
    end
    UnLockMgr.AddBtnEventLua(self.btn_chariot, UnLock.ZCYC, ToChariot, UnLockMgr.CR)


    self.heroData = Config.GetDataWithId("hero", "id")
    --
    self.guideHero = false
end

function HeroCardView:DisposeUI()
end

function HeroCardView:Start(show_view)
    if nil == self.ui then return end    

    self.isOver = false
    self:SetUI_()
    self.ui:Show()
    show_view = show_view or HeroCardMgr.RECRUIT_TYPE.Recruit
    self.tab_species:InitTab(show_view)
end

function HeroCardView:Over()
    if self.ui then
        self.heros_array = {}
        self.ui:Hide()
        self.isOver = false
        self.ui = nil
    end
end

function HeroCardView:SetUI_()
    self.box_card:SetItemNum(0)
end

function HeroCardView:UpdateUI_(index)
    if nil == self.ui or not self.ui:IsVisible() then return end
    local function Callback()
        if index == HeroCardMgr.RECRUIT_TYPE.Recruit then
            self.heros_array = HeroCardMgr.hero_recruit
        elseif index == HeroCardMgr.RECRUIT_TYPE.NoRecruit then
            self.heros_array = HeroCardMgr.hero_unrecruit
        end
        self.box_card:SetItemNum(#(self.heros_array))
    end    
    HeroCardMgr.GetAllHeros(math.abs(index-1), Callback)
end

function HeroCardView:SetHeroItem_(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local btn_card_hero = wolf.UnitUIMgr:GetUINode(ui, "btn_card_hero")
    local img_juexing   = wolf.UnitUIMgr:GetUINode(btn_card_hero, "img_juexing")
    local panel_piece   = wolf.UnitUIMgr:GetUINode(btn_card_hero, "panel_piece")
    local panel_battle  = wolf.UnitUIMgr:GetUINode(btn_card_hero, "panel_battle")
    local img_yuanfen   = wolf.UnitUIMgr:GetUINode(btn_card_hero, "img_yuanfen")
    local panel_card    = wolf.UnitUIMgr:GetUINode(btn_card_hero, "panel_card")
    local img_shine     = wolf.UnitUIMgr:GetUINode(btn_card_hero, "img_shine")

    local piece_num       = wolf.UnitUIMgr:GetUINode(panel_piece, "piece_num")
    local panel_hero_card = wolf.UnitUIMgr:GetUINode(panel_card, "panel_hero_card")
    local label_lv        = wolf.UnitUIMgr:GetUINode(panel_hero_card, "label_lv")
    local label_name      = wolf.UnitUIMgr:GetUINode(panel_hero_card, "label_name")
    local label_name_n    = wolf.UnitUIMgr:GetUINode(panel_hero_card, "label_name_n")
    local img_bz          = wolf.UnitUIMgr:GetUINode(panel_hero_card, "img_bz")
    local img_frame       = wolf.UnitUIMgr:GetUINode(panel_hero_card, "img_frame")
    local img_hero        = wolf.UnitUIMgr:GetUINode(panel_hero_card, "clip/icon")

    local hero_def = self.heros_array[index]
    if not hero_def then return end
    --引导:招募蔡文姬
    if hero_def.recruit then
        if hero_def.champId == 40 then
            HeroCardMgr.SetCWJFrameBtn(btn_card_hero)
        elseif hero_def.champId == 34 then
            HeroCardMgr.SetGPFrameBtn(btn_card_hero)
        end
    end
    --引导:记录首个英雄
    if hero_def.recruit and index == 1 then
        HeroCardMgr.SetFirstHeroBtn(btn_card_hero)
    end

    img_juexing:SetVisible(hero_def.isJuexing~=0)
    label_name:SetVisible(hero_def.recruit)
    label_lv:SetVisible(hero_def.recruit)
    label_name_n:SetVisible(not hero_def.recruit)
    panel_battle:SetVisible(hero_def.recruit)
    panel_piece:SetVisible(not hero_def.recruit)
    img_shine:SetVisible(false)
    if not hero_def.recruit then -- 未招募
        img_yuanfen:SetVisible(hero_def.link ~= 0)

        piece_num:SetTextStr(hero_def.chipNum .. '/' .. hero_def.chipMax)
        label_name_n:SetTextStr(hero_def.name)
        if hero_def.chipNum >= hero_def.chipMax then
            UIHelper.RunImageDB(img_shine)
        else
            img_shine:Hide()
        end
    else
        img_yuanfen:SetVisible(false)
        panel_battle:SetVisible(hero_def.armyId ~= 0) -- 0: 表示未上阵

        if hero_def.armyId ~= 0 then
            RedPointMgr.AddRdEvent("HeroCardMgr",RedPointType.YingXiongLieBiao, {heroVid = hero_def.heroVid}, btn_card_hero,true)
        end

        label_lv:SetTextStr(string.format(Utils.GetString("hero_avatar_lv"), hero_def.lv))
        local quality = Utils.CalcQuality(hero_def.qualLv)
        local sub_quality = Utils.CalcSubQualityLv(hero_def.qualLv)
        if sub_quality == 0 then
            label_name:SetTextStr(hero_def.name)
        else
            label_name:SetTextStr(hero_def.name .. "+" .. sub_quality)
        end
    end

    local hero_data = self.heroData[tostring(hero_def.heroId)]
    img_bz:SetImageInfo(Utils.GetHeroArms(tonumber(hero_data.role)))
    img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(hero_data.aptitude))
    if hero_def.batch >= 1 then
        img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(hero_data.aptitude) .. "_" .. (hero_def.batch))
    else
        img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(hero_data.aptitude))
    end
    
    if hero_def.qualLv-1 == 0 then
        label_name:SetTextStr(hero_def.name)
    else
        label_name:SetTextStr(hero_def.name .. "+" .. hero_def.qualLv-1)
    end
    label_lv:SetTextTemplate("new_" .. Utils.GetColorByAptitude(hero_data.aptitude))
    label_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(hero_data.aptitude))
    label_name_n:SetTextTemplate("new_" .. Utils.GetColorByAptitude(hero_data.aptitude))

    img_hero:SetImageFileInfo("Data/Art/Frame/pic/miniCard.module")
    img_hero:SetImageInfo(hero_def.pic)
    img_hero:SetLocalScale(1.3)
    img_hero:SetLocalPos(cc.p(5, -15))

    local function CardClick()
        if not hero_def.recruit then
            if hero_def.chipMax <= hero_def.chipNum then
                local function Callback()
                    self:UpdateUI_(HeroCardMgr.RECRUIT_TYPE.NoRecruit)
                    PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(hero_def.champId))
                end
                HeroCardMgr.RecruitHero(hero_def.champId, Callback)
            else
                hero_def.type = hero_def.itemType
                PageMgr.OpenView("src.app.common.view.UIHeroInfoView", Common.Pack(hero_def.champId,
                    nil,
                    nil,
                    nil,
                    nil,
                    {cur = hero_def.chipNum,max = hero_def.chipMax}
                    ))
            end
        else
            PageMgr.OpenMgr("HeroMgr", Common.Pack(hero_def.heroVid))
        end
    end
    btn_card_hero:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, CardClick)

    --引导:记录首个橙色英雄
    if hero_def.recruit and tonumber(hero_data.aptitude) >= 5 and not self.guideHero then
        HeroCardMgr.SetFirstCSHeroBtn(btn_card_hero)
        self.guideHero = true
    end
end

function HeroCardView:SetBoxCurScroll(champId)
    local idx = 0
    for k, hero_def in ipairs(self.heros_array) do
        if hero_def.champId == champId then
            idx = k
        end
    end
    local item_len = self.box_card:GetItemLength()
    local space_len = self.box_card:GetSpaceLength()
    local len = (item_len+space_len)*(math.floor(idx/2))
    self.box_card:SetCurScroll(len)
end

function HeroCardView:HideBoxItem_(event)
    local index = event:GetData_int() + 1
    local hero_def = self.heros_array[index]
    RedPointMgr.ReturnHeroRpById(RedPointType.YingXiongLieBiao,hero_def.heroVid)
end
return HeroCardView