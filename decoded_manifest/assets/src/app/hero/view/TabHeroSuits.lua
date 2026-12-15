local TabHeroSuits = class("TabHeroSuits")

function TabHeroSuits:ctor(ui)
    self.ui = ui
    self.heroVid = HeroMgr.heroVid_NONE
    self.decoList = nil
    self.decoListID = nil
    self.fp_listener = nil

    self.decoIconList = {}
    self.select_list = {[1]=-1}
    self.DecoStatus = {NONE = 1, HAVE = 2, DRESS = 3}

    self.panel_suits = wolf.UnitUIMgr:GetUINode(self.ui, "panel_suits")
    self.panel_effects = wolf.UnitUIMgr:GetUINode(self.ui, "panel_effects")
    --
    self.tmp_deco    = wolf.UnitUIMgr:GetUINode(self.panel_effects, "tmp_deco")
    self.btn_switch  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_switch")
    self.btn_switch:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()        
        PageMgr.OpenMgr("SuitsMgr", Common.Pack(self.heroVid, nil, nil))
    end)
    --
    if not self.decoAttrDetail then
        self.decoAttrDetail = require("src.app.suits.view.SuitDecoDetailAttr").new()
        self.decoAttrDetail:Start()
        self.decoAttrDetail:SetParent(self.ui)
        self.decoAttrDetail:SetPos(cc.p(-131, -631))
    end
    --
    self.tmp_deco:Hide()
    self.ui:Hide()
end

function TabHeroSuits:Start(heroVid)
    local function RefreshUI(decoList)
        if not decoList then
            print("--- server error ---")
        else
            self.heroVid = heroVid
            self.decoList = decoList
            --
            if not self.decoAttrDetail then
                self.decoAttrDetail = require("src.app.suits.view.SuitDecoDetailAttr").new()
                self.decoAttrDetail:Start()
                self.decoAttrDetail:SetParent(self.ui)
                self.decoAttrDetail:SetPos(cc.p(-131, -631))
            end
            self.decoAttrDetail:SetUI(self.heroVid)
            self:UpdateUI()
            self.ui:Show()
        end
    end
    self.decoListID = DoEvent.RequestEvent(Evt.Evt_Suits_Deco_List, RefreshUI, heroVid)
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:DoFpTips()
        end)
    end
    AppUser.AddPush("push@setActivation", "TabHeroSuits", function(pushData) self:PushFunc(pushData) end)
end

function TabHeroSuits:Over()
    self.select_list = {[1]=-1}
    if self.decoAttrDetail then
        self.decoAttrDetail:Over()
        self.decoAttrDetail = nil
    end
    self.ui:Hide()
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    AppUser.RemovePush("push@setActivation", "TabHeroSuits")
    DoEvent.RemoveEvent(Evt.Evt_Suits_Deco_List, self.decoListID)
end

function TabHeroSuits:UpdateUI()
    for i = 1, 6 do
        self:UpdateDeco(i)
    end
end

function TabHeroSuits:UpdateDeco(pos)
    local icon_deco = wolf.UnitUIMgr:GetUINode(self.panel_suits, tostring(pos))
    --
    local status = HeroMgr.decoListCtrl:GetDecoLoadStatus(self.heroVid, pos)
    local function PlusFunc()
        self:ShowDecoSelectView(pos)
    end
    local function ClickFunc()
        PageMgr.OpenMgr("SuitsMgr", Common.Pack(self.heroVid, pos, nil))
    end
    if not self.decoIconList[pos] then
        self.decoIconList[pos] = require("src.app.suits.view.SuitsDeocItem").new(icon_deco)
    end
    local info = self.decoList[pos].info
    self.decoIconList[pos]:Start(info, pos, status, PlusFunc, ClickFunc)
end

function TabHeroSuits:ShowDecoSelectView(pos)
    local function ConfirmFunc(selectList)
        self.select_list = selectList
        if -1 ~= self.select_list[1] then
            --
            self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            local info = self:GetSelectDecoInfo(self.select_list[1])
            SuitsMgr.DressDeco(info, self.heroVid, pos, function(setType, isAchive)
                self.select_list = {[1]=-1}
                if isAchive then
                    self:RunSuitsEff(setType)
                end
                local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.heroVid)
                HeroMgr.GetHeroInfo(hero_def, function()
                    HeroMgr.heroView:UpdateLeftCallfunc(self.heroVid)
                end)
                self:UpdateDeco(pos)
                self.decoAttrDetail:SetUI(self.heroVid)
                PageMgr.CloseView()
            end)
        else
            PageMgr.CloseView()
        end
    end
    SuitsMgr.GetCanLoadDeco(pos, function(decoTypeList, decoList)
        self.decoTypeList = decoTypeList
        self.decoDressList = decoList
        PageMgr.OpenView("src.app.suits.view.SuitDecoSelectView", Common.Pack(
            decoTypeList,
            decoList,
            1,
            self.select_list,
            1,
            "suits_deco_select_info_1",
            ConfirmFunc))
    end)
end

function TabHeroSuits:RunSuitsEff(setType)
    local function PerformWithDelay(node, delay, callfunc)
        local delaytime = wolf.DoDelayTime:Create(delay)
        local callback = wolf.DoCallFunc:Create(callfunc)
        local sq = wolf.DoSequence:Create(delaytime, callback)
        node:RunAction(sq)
    end
    local function TintCircle(node, callfunc)
        node:Show()
        node:SetLocalAlpha(0)
        local fadein1 = wolf.DoFadeIn:Create(0.1)
        local fadeout1 = wolf.DoFadeOut:Create(0.1)
        local delay1 = wolf.DoDelayTime:Create(0.15)
        local fadein2 = wolf.DoFadeIn:Create(0.1)
        local fadeout2 = wolf.DoFadeOut:Create(0.1)
        local delay2 = wolf.DoDelayTime:Create(0.15)
        local fadein3 = wolf.DoFadeIn:Create(0.1)
        local fadeout3 = wolf.DoFadeOut:Create(0.1)
        local callback = wolf.DoCallFunc:Create(callfunc)
        local sq = wolf.DoSequence:Create(fadein1, fadeout1, delay1, fadein2, fadeout2, fadein3, fadeout3, callback)
        node:RunAction(sq)
    end
    --
    local img_liangshan = wolf.UnitUIMgr:GetUINode(self.panel_effects, "img_liangshan")
    local img_particle = wolf.UnitUIMgr:GetUINode(self.panel_effects, "img_particle")
    for i = 1, 6 do
        local status = HeroMgr.decoListCtrl:GetDecoLoadStatus(self.heroVid, i)
        local decoInfo = HeroMgr.decoListCtrl:GetDecoInfo(self.heroVid, i)
        if 3 == status and decoInfo.setType == setType then
            local img_shandian = wolf.UnitUIMgr:GetUINode(self.panel_effects, string.format("%d/img_shandian", i))
            local img_liuti = wolf.UnitUIMgr:GetUINode(self.panel_effects, string.format("%d/img_liuti", i))
            local img_zhuanquan = wolf.UnitUIMgr:GetUINode(self.panel_effects, string.format("%d/img_zhuanquan", i))
            --
            UIHelper.RunImageDB2(img_zhuanquan)
            PerformWithDelay(img_liangshan, 0.2, function() UIHelper.RunImageDB(img_liuti) end)
            PerformWithDelay(img_liangshan, 0.4, function() UIHelper.RunImageDB(img_shandian) end)
            PerformWithDelay(img_liangshan, 0.5, function() img_particle:Show() end)
            PerformWithDelay(img_liangshan, 1.2, function() TintCircle(img_liangshan, function()
                img_particle:Hide()
                img_liangshan:Hide()
            end) end)
        end
    end
end

function TabHeroSuits:GetSelectDecoInfo(vid)
    for _, _tInfo in pairs(self.decoDressList) do
        for _, info in ipairs(_tInfo) do
            if info.bagVid == vid then
                return info
            end
        end
    end
end

function TabHeroSuits:PushFunc(pushData)
    local name = pushData.data.name
    local num = pushData.data.num
    --
    local sub_title = string.format(Utils.GetString("suits_activity_info_3"), name, num)
    local _t_tips = {
        title = "suits_activity_info_2",
        sub_title = Utils.GenerateHtmlStr({sub_title, "new_zhanli", 24}),
        fightPower = ValueModify.GetValue(ValueModify.type.player_fight),
        fp_add = 0,
        attrs = nil,
        TipsType = 1,
        attr_pos = "suits_pt_2",
    }
    TipsMgr.AddTips(_t_tips)
end

function TabHeroSuits:DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local fp_add = cur_fp-self.pre_fp
    print("----------------DoFpTips-------------------")
    print(self.pre_fp)
    print(cur_fp)
    print("----------------DoFpTips-------------------")
    if fp_add > 0 then
        local _t_tips = {
            title = "",
            sub_title = "",
            fightPower = cur_fp,
            fp_add = fp_add,
            onlyfp = true,
            attrs = {
                att = -1,
                def = -1,
                maxHp = -1,
            },
            TipsType = 2,
            callback = function()                
                self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            end
        }
        TipsMgr.AddTips(_t_tips)
        --
        self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    end
end

return TabHeroSuits