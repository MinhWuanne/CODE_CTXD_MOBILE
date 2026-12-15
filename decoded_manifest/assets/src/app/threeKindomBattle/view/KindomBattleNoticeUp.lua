local KindomBattleNoticeUp = class("KindomBattleNoticeUp", require("src.app.common.view.UIDialogNew"))

function KindomBattleNoticeUp:ctor(ui)
    self.super.ctor(self, DialogType.huode)

    self.change = 0
    self.level = 0
    self.rank = 0

    self.ui = ui
    self.ui:Hide()

    self.img_open = wolf.UnitUIMgr:GetUINode(self.ui, "img_open")
    self.img_icon = wolf.UnitUIMgr:GetUINode(self.ui, "img_icon")
    self.richText = wolf.UnitUIMgr:GetUINode(self.ui, "text")

    --
    self.img_icon:Hide()
    self.richText:Hide()
    self.richText:SetLocalAlpha(0)
end

function KindomBattleNoticeUp:Start(change, level, rank)
    self.change, self.level, self.rank = change, level, rank

    self:Show(change, level, rank)
    --
    self:SetDownTipsVisible(false)
    self.super.SetActionStep(self, false, function() self:ShowAcion() end)
    self.super.Start(self, self.ui, "kindom_battle_dialogbox_info_18", true, true, true)
end

function KindomBattleNoticeUp:Over()
    self.super.Over(self)
end

--是否晋级 =0不变 >0降级 <0晋级 level段位 rank排名
function KindomBattleNoticeUp:Show(change, level, rank)
    local icon_name = ThreeKindomBattleMgr.GetImageByLevel(level)
    self.img_icon:SetImageInfo(icon_name)
    if 0 == change then
        local str1 = Utils.GenerateHtmlStr({"kindom_battle_dialogbox_info_11", "new_common", 30})
        -- local str2 = Utils.GenerateHtmlStr({"kindom_battle_duanwei_" .. ThreeKindomBattleMgr.GetDWIdxByLevel(level), "new_ts1", 30})
        local str2 = Utils.GenerateHtmlStr({Utils.GetString(ThreeKindomBattleMgr.group_info.lvTitle), "new_ts1", 30})
        self.richText:SetTextStr(str1 .. str2)
    elseif change > 0 then
        local str1 = Utils.GenerateHtmlStr({"kindom_battle_dialogbox_info_12", "new_common", 30})
        -- local str2 = Utils.GenerateHtmlStr({"kindom_battle_duanwei_" .. ThreeKindomBattleMgr.GetDWIdxByLevel(level), "new_ts1", 30})
        local str2 = Utils.GenerateHtmlStr({Utils.GetString(ThreeKindomBattleMgr.group_info.lvTitle), "new_ts1", 30})
        self.richText:SetTextStr(str1 .. str2)
    end
    local rt_widht = self.richText:GetRichText():GetContentSize().x
    UIHelper.SetUISize(self.richText, rt_widht)
    local width = self.img_icon:GetSize().x + rt_widht
    local total_width = self.ui:GetSize().x
    self.img_icon:SetLocalDeltaPos(cc.p((total_width-width)/2, 0))
    self.richText:SetLocalDeltaPos(cc.p((total_width-width)/2, 0))
end

function KindomBattleNoticeUp:ShowAcion()
    --
    self.o_icon_pos = self.img_icon:GetLocalPos()
    self.img_icon:SetLocalPos(cc.p(self.ui:GetSize().x/2, self.o_icon_pos.y))
    self.img_open:SetLocalPos(cc.p(self.ui:GetSize().x/2, self.o_icon_pos.y))
    --
    local function ShowText()
        local fade = wolf.DoFadeIn:Create(0.3)
        local close = wolf.DoCallFunc:Create(function()
            self.super.DoAfterAction(self)
            self:SetDownTipsVisible(true)
        end)
        self.richText:RunAction(wolf.DoSequence:Create(fade, close))
    end
    local function MoveIcon()
        local move = wolf.DoMoveTo:Create(0.3, self.o_icon_pos)
        local callback = wolf.DoCallFunc:Create(ShowText)
        self.img_icon:RunAction(wolf.DoSequence:Create(move, callback))
    end
    if self.change < 0 then -- 晋级
        self.img_icon:SetImageInfo(ThreeKindomBattleMgr.GetImageByLevel(self.level+1))
        self.img_icon:SetLocalPos(cc.p(self.ui:GetSize().x/2, self.o_icon_pos.y))
        self.img_icon:Show()
        --
        AudioMgr.PlaySound(AudioMgr.UISound.Grade_Promote)
        --
        Utils.Delay(function()
            self.img_icon:SetImageInfo(ThreeKindomBattleMgr.GetImageByLevel(self.level))
            self.img_icon:SetLocalPos(cc.p(self.ui:GetSize().x/2, self.o_icon_pos.y))
            UIHelper.RunImageDB(self.img_open, MoveIcon)
        end, 0.5)
    else
        UIHelper.RunImageDB(self.img_open, MoveIcon)
    end
end

return KindomBattleNoticeUp