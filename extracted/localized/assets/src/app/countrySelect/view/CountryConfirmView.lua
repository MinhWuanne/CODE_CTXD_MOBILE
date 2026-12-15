local CountryConfirmView = class("CountryConfirmView")

function CountryConfirmView:ctor(ui)
	self.ui = ui

	self.forceId = nil
	self.isRandom = nil
	self.timer = nil
	self.curSound = nil

    self.con_select   = wolf.UnitUIMgr:GetUINode(self.ui, "con_select")
    self.panel_nation = wolf.UnitUIMgr:GetUINode(self.ui, "panel_nation")
    self.nation_mask  = wolf.UnitUIMgr:GetUINode(self.ui, "nation_mask")
    --
    for i = 1, 3 do
    	wolf.UnitUIMgr:GetUINode(self.panel_nation, "img_"..Utils.GetForceName(i)):Hide()
    end
    CountrySelectMgr.view:SetCountryVisible(false)
    self.ui:Hide()
end

function CountryConfirmView:Start(forceId, isRandom)
	self.forceId = forceId
	self.isRandom = isRandom
	--
    local btn_confirm = nil
    local btn_cancel = nil
    local img_hero = nil
    if self.isRandom then
        self.con_select:SetIndex(CountrySelectMgr.nation_select.RANDOM)
        local lbl_reward = wolf.UnitUIMgr:GetUINode(self.con_select:GetControlByIndex(CountrySelectMgr.nation_select.RANDOM), "bg/lbl_num")
        btn_confirm = wolf.UnitUIMgr:GetUINode(self.con_select:GetControlByIndex(CountrySelectMgr.nation_select.RANDOM), "btn_confirm")
        btn_cancel = wolf.UnitUIMgr:GetUINode(self.con_select:GetControlByIndex(CountrySelectMgr.nation_select.RANDOM), "btn_cancel")

        lbl_reward:SetTextStr(CountrySelectMgr.random_reward[1].num)
        self:SetRandomSelectAction()
        --
        self.curSound = AudioMgr.UISound["Country_suiji"]
        AudioMgr.PlaySound(AudioMgr.UISound["Country_suiji"])
    else
        self.con_select:SetIndex(forceId-1)
        wolf.UnitUIMgr:GetUINode(self.panel_nation, "img_"..Utils.GetForceName(self.forceId)):Show()
        btn_confirm = wolf.UnitUIMgr:GetUINode(self.con_select:GetControlByIndex(forceId-1), "panel_nation/btn_confirm")
        btn_cancel = wolf.UnitUIMgr:GetUINode(self.con_select:GetControlByIndex(forceId-1), "panel_nation/btn_cancel")
        img_hero = wolf.UnitUIMgr:GetUINode(self.con_select:GetControlByIndex(forceId-1), "img_hero")

        --
        self.curSound = AudioMgr.UISound["Country_"..Utils.GetForceName(forceId)]
        AudioMgr.PlaySound(AudioMgr.UISound["Country_"..Utils.GetForceName(forceId)])
        local _tConfig = {
            {
                champid = 52,
                flipX = false,
                off = cc.p(890, 68)
            },
            {
                champid = 47,
                flipX = false,
                off = cc.p(800, 18)
            },
            {
                champid = 57,
                flipX = true,
                off = cc.p(70, 28)
            }
        }
        UICreature.Set("CountryConfirmView", img_hero, false, _tConfig[forceId].champid, HeroConfig.TARGET.Creature, _tConfig[forceId].flipX, _tConfig[forceId].off, false)
    end

    local function Confirm()
        CountrySelectMgr.isSelView = false
        self.forceId = forceId
        if self.curSound then
            AudioMgr.StopSound(self.curSound)
        end
        if self.isRandom then
            self.forceId = CountrySelectMgr.random_force
        end
        if self.timer then
            wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
            self.timer = nil
        end

        self.forceId = self.forceId and self.forceId or 0
        local function Callback(playerId)
            self.playerId = playerId
            self.ui:Hide()
            self:ConfirmNation(self.forceId, self.isRandom)
        end
        CountrySelectMgr.SetRoleForceId(self.forceId, Callback)
    end
    UIbtn.MakeBtn(btn_confirm, "san_slg_common_ok", Confirm)
    UIbtn.MakeBtn(btn_cancel, "san_slg_common_back", function()
    	PageMgr.CloseStackView("CountryConfirmView")
    end)
    --
    self.ui:Show()
end

function CountryConfirmView:Over()
    CountrySelectMgr.isSelView = false
    if self.timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
        self.timer = nil
    end
    CountrySelectMgr.view:SetCountryVisible(true)
    if self.curSound then
        AudioMgr.StopSound(self.curSound)
        self.curSound = nil
    end
	self.ui:Hide()
end

function CountryConfirmView:SetRandomSelectAction()
    if self.timer then return end
    local forceId = 1
    local function DelayTime()
        local nation = Utils.GetNationType(forceId)
        for i = 0, self.panel_nation:GetChildNum()-1 do
            self.panel_nation:GetChildAt(i):Hide()
        end
        self.panel_nation:GetChildByName("img_"..nation):Show()
        forceId = forceId + 1
        if forceId > 3 then forceId = 1 end
    end
    self.timer = wolf.TimerMgr:GetInstance():CreateTimer(DelayTime, 0.15, false)
end

function CountryConfirmView:ConfirmNation()
    if self.isRandom then
        self.con_select:SetIndex(CountrySelectMgr.random_force-1)
    end
    wolf.UnitUIMgr:GetUINode(self.con_select:GetControlByIndex(self.forceId-1), "panel_nation"):Hide()

    local nation = Utils.GetNationType(self.forceId)
    for i = 0, self.panel_nation:GetChildNum()-1 do
        self.panel_nation:GetChildAt(i):Hide()
    end
    self.panel_nation:GetChildByName("img_"..nation):Show()

    StoryMgr.Show(CountrySelectMgr.GutID[self.forceId], function()
        if ProductLine.UseMainland then
            CountrySelectMgr.GetRoleInfo(self.playerId)
        else
            self:SetUserName()
        end
    end)
end

function CountryConfirmView:SetUserName()
    self.userNameView = require("src.app.countrySelect.view.RoleNameInfo").new(CountrySelectMgr.view.ui_name)
    self.userNameView:Start(function()
        CountrySelectMgr.GetRoleInfo(self.playerId)
    end)
end

return CountryConfirmView