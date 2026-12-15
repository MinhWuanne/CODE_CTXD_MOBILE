local DrawCardHistoryView = class("DrawCardHistoryView", require("src.app.common.view.UIDialogNew"))

function DrawCardHistoryView:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.root = wolf.UnitUIMgr:GetUINode(DrawCardMgr.layout, "Layout_history/root")

    --
    self.content_lines = {}
    self.announcement_text = wolf.UnitUIMgr:GetUINode(self.root, "page")
end

function DrawCardHistoryView:Start(data)
    self.super.Start(self, self.root, "draw_card_log", true, true, false)

    self:InitAnnouncement(data.drawInfoList)

    self.root:Show()
end

function DrawCardHistoryView:Over()
    self.content_lines = {}

    self.root:Hide()
    
    self.super.Over(self)
end

function DrawCardHistoryView:InitAnnouncement(drawInfoList)
    self.content_lines = {}
    local list_count = #drawInfoList
    for idx = 1, list_count do
        local data = drawInfoList[list_count - idx + 1]
        local line_text = "[" .. data.name .. "]  "
        if data.type == 1 then
            line_text = line_text .. wolf.TranslateMgr:GetInstance():GetText("draw_card_history_normal")
        else
            line_text = line_text .. wolf.TranslateMgr:GetInstance():GetText("draw_card_history_special")
        end
        line_text = Utils.GenerateHtmlStr({line_text, "new_common_24", 24})
        line_text = line_text .. Utils.GenerateHtmlStr({data.heroName , "new_" .. Utils.GetQuality(data.aptitude), 24})

        table.insert(self.content_lines, line_text)
    end

    self.announcement_text:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:ShowAnnouncementPage(event) end)
    self.announcement_text:SetItemNum(list_count)
    self.announcement_text:SetFirstItem(list_count)
end

function DrawCardHistoryView:ShowAnnouncementPage(event)
    local objectData = event:GetData_object()
    local index = objectData:GetIndex() + 1
    local item = objectData:GetUIControl()
    
    wolf.UnitUIMgr:GetUINode(item, "label"):SetTextStr(self.content_lines[index])
end

return DrawCardHistoryView
