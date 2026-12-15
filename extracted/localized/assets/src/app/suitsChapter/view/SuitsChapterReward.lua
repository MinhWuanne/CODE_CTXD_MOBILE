local SuitsChapterReward = class("SuitsChapterReward", require("src.app.common.view.UIDialogNew"))

function SuitsChapterReward:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.root = wolf.UnitUIMgr:GetUINode(SuitsChapterMgr.ui_layout, "Layout_reward/root")
    --
    self.content_lines = {}
    self.page_text = wolf.UnitUIMgr:GetUINode(self.root, "page")
    self.label_text = wolf.UnitUIMgr:GetUINode(self.root, "label")
end

function SuitsChapterReward:Start(is_reward, data)
    print("SuitsChapterReward")
    print(data)
    print(is_reward)
    if is_reward then
        self.super.Start(self, self.root, "suits_reward_title", true, true, false)
        self:_InitContent(data.levelList)
    else
        self.super.Start(self, self.root, "suits_level_title_rule", true, true, false)
        self:_InitRule()
    end

    self.root:Show()
end

function SuitsChapterReward:Over()
    self.content_lines = {}
    self.page_text:Hide()
    self.label_text:Hide()

    self.root:Hide()
    
    self.super.Over(self)
end

function SuitsChapterReward:_InitRule()
    self.label_text:ClearPage()
    for i = 1, 9999 do
        local content = wolf.TranslateMgr:GetInstance():GetText("suits_level_tips_rule" .. i)
        if content == "suits_level_tips_rule" .. i then
            break
        end
        local str = Utils.GenerateHtmlStr({content,"new_common", 21})
        local richText = UIHelper.CreateRichText(str, 900)
        richText:SetHorAligment(HorAligment.left)
        self.label_text:AddPage(richText)
    end
    self.label_text:Show()
end

function SuitsChapterReward:_InitContent(hero_list)
    self.content_lines = {}
    local list_count = #hero_list
    for idx = 1, list_count do
        local data = hero_list[idx]
        local line_text = string.gsub(Utils.GetString("suits_reward_hero"), "{1}", data.name)
        line_text = Utils.GenerateHtmlStr({line_text, "new_common_24", 24})
        line_text = line_text .. "<FRAME file=Data/Art/UI_new/icon_item.plist scale=0.3>zhanxunbi</FRAME>"
        line_text = line_text .. Utils.GenerateHtmlStr({tostring(SuitsChapterMgr.GetCurItemNumber(data.levelReward)), "new_common_24", 24})
        table.insert(self.content_lines, line_text)
    end

    self.page_text:Show()
    self.page_text:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:_ShowContentPage(event) end)
    self.page_text:SetItemNum(list_count)
    self.page_text:SetFirstItem(list_count)
end

function SuitsChapterReward:_ShowContentPage(event)
    local objectData = event:GetData_object()
    local index = objectData:GetIndex() + 1
    local item = objectData:GetUIControl()
    
    wolf.UnitUIMgr:GetUINode(item, "label"):SetTextStr(self.content_lines[index])
end

return SuitsChapterReward
