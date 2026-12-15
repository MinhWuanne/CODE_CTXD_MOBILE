local SecretArenaChallengeKing = class("SecretArenaChallengeKing", require("src.app.common.view.UIDialogNew"))

function SecretArenaChallengeKing:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

    self.ui = ui

    self.btn_challenge  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_challenge")
    self.btn_rule 		= wolf.UnitUIMgr:GetUINode(self.ui, "btn_rule")
    self.box            = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.rich_title 	= wolf.UnitUIMgr:GetUINode(self.ui, "rich_title")
    self.rich_fp 		= wolf.UnitUIMgr:GetUINode(self.ui, "img_fp/rich_fp")
    self.lbl_name 		= wolf.UnitUIMgr:GetUINode(self.ui, "img_name/lbl_name")
    self.img_hero 		= wolf.UnitUIMgr:GetUINode(self.ui, "hero")
    --
    UIbtn.MakeBtn(self.btn_challenge, "emperor_bat_challenge", function()
        PageMgr.CloseStackViews("SecretArenaChallengeKing")
    	SecretArenaMgr.ShowBattleView(nil, nil, true)
    end)
    self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		local first, second = UIHelper.GetRule("secretArena_challenge_king_rule_", 5)
		PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
    end)
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetBoxItem(event)
    end)
end

function SecretArenaChallengeKing:Start()
    self.super.Start(self, self.ui, "kindom_battle_dialogbox_info_5", true, nil, false)

    self.kingInfo = SecretArenaMgr.secretArenaCtrl:GetSecretArenaKingInfo()
    -- self.recordList = SecretArenaMgr.secretArenaCtrl:GetSecretArenaRecords()
    self.box:SetItemNum(0)
    SecretArenaMgr.GetKingRecords(function(data)
        self.recordList = data.battleRecords
        self:UpdateUI()
    end)
end

function SecretArenaChallengeKing:Over()
    self.super.Over(self)
end

function SecretArenaChallengeKing:UpdateUI()
	self.rich_title:SetTextStr("secretArena_info_4")
	self.rich_fp:SetTextStr(string.format(Utils.GetString("kindom_battle_dialogbox_info_26"), self.kingInfo.fightPower))
	self.lbl_name:SetTextStr(self.kingInfo.kingName)
    self.img_hero:SetImageFileInfo("Data/Art/Action/role/hero_big/" .. self.kingInfo.pic .. ".action")
    self.img_hero:SetImageInfo("idle_5")
    --
    self.box:SetItemNum(#self.recordList)
end

function SecretArenaChallengeKing:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local info = self.recordList[index]
    --
    local rich_info = wolf.UnitUIMgr:GetUINode(ui, "rich_info")
    rich_info:SetTextStr(string.format(Utils.GetString("secretArena_info_14"), os.date(Utils.GetString("secretArena_info_16"), tonumber(info.date)/1000), info.serverName .. info.playerName))
end

return SecretArenaChallengeKing