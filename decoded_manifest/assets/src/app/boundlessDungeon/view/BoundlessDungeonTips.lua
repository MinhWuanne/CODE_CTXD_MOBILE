local BoundlessDungeonTips = class("BoundlessDungeonTips", require("src.app.common.view.UIDialogNew"))

function BoundlessDungeonTips:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.root = wolf.UnitUIMgr:GetUINode(BoundlessDungeonMgr.ui_layout, "Layout_tips/root")

    local rich_text = wolf.UnitUIMgr:GetUINode(self.root, "text/rich_text")
    rich_text:SetTextStr(Common.DialogBox_Str("boundless_dungeon_battle_no_help"))

    local button_1 = wolf.UnitUIMgr:GetUINode(self.root, "dialog/btn/ui_btn_yellow")
    UIbtn.MakeBtn(button_1, "boundless_dungeon_battle_back", function() self:_DoCancelBattle() end)
    local button_2 = wolf.UnitUIMgr:GetUINode(self.root, "dialog/btn/ui_btn_blue")
    UIbtn.MakeBtn(button_2, "boundless_dungeon_battle_go_on", function() self:_DoGoOnBattle() end)
end

function BoundlessDungeonTips:Start(chapter, level)
    self.chapter = chapter
    self.level = level

    self.super.Start(self, self.root, "", true, true, false)

    self.root:Show()
end

function BoundlessDungeonTips:Over()
    self.root:Hide()

    self.super.Over(self)
end

function BoundlessDungeonTips:OnHideOver()
    if self.start_battle ~= nil then
        BoundlessDungeonMgr.SendStartBattle(self.chapter, self.level)
    end
end

function BoundlessDungeonTips:_DoGoOnBattle()
    self.start_battle = true
    PageMgr.CloseView()
end

function BoundlessDungeonTips:_DoCancelBattle()
    PageMgr.CloseView()
end

return BoundlessDungeonTips
