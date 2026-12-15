local AllStarGameRuleView = class("AllStarGameRuleView",require("src.app.common.view.UIDialogNew"))

function AllStarGameRuleView:ctor(root)
    self.label = nil

    self.super.ctor(self, DialogType.tishi)
    self.rule = root
    self.rule:Show()

    self.box = wolf.UnitUIMgr:GetUINode(self.rule, "box")
end

function AllStarGameRuleView:Start(str, callback)
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("all_star_game_rule_title")

    if str == "all_star_game_vote_tips" or
       str == "all_star_game_selected_force_tips" or
       str == "all_star_game_join_queue_tips" or
       str == "all_star_game_appoint_confirm_tips"
    then
        self.super.SetBtn(self, nil, function ( ... )
            if callback then
                callback()
            end
            PageMgr.CloseView()
        end)

        if str == "all_star_game_vote_tips" and AllStarGameEnterMgr.VoteRewardList then
            self.label = wolf.UnitUIMgr:GetUINode(self.rule, "label_more")
            self.box = wolf.UnitUIMgr:GetUINode(self.rule, "box")
            self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
                local objectData = event:GetData_object()
                local index = objectData:GetIndex() + 1
                local item = objectData:GetUIControl()

                local data = AllStarGameEnterMgr.VoteRewardList[index]
                UIicon.SetItem(item, UIicon.AllStarVoteRewardItem(data))
            end)
            self.box:Show()
            self.box:SetItemNum(#AllStarGameEnterMgr.VoteRewardList)
        else
            self.label = wolf.UnitUIMgr:GetUINode(self.rule, "label_one")
        end
    else
        self.label = wolf.UnitUIMgr:GetUINode(self.rule, "label_more")
    end
    self.label:Show()
    self.label:SetTextStr(str)
end

function AllStarGameRuleView:Over()
    self.rule:Hide()
    self.label:Hide()
    self.box:Hide()
    self.super.Over(self)
end

return AllStarGameRuleView