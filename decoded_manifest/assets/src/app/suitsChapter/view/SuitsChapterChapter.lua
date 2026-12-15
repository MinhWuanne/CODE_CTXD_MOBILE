local SuitsChapterChapter = class("SuitsChapterChapter")

function SuitsChapterChapter:ctor()
    self.root = wolf.UnitUIMgr:GetUINode(SuitsChapterMgr.ui_layout, "Layout_chapter/root")
    self.root:Show()

    self.box = wolf.UnitUIMgr:GetUINode(self.root, "box_chapter")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local item = objectData:GetUIControl()

        self:_UpdateChapterItem(item, index)
    end)
end

function SuitsChapterChapter:Start(chapter)
    self.chapter = chapter

    UITitle.SetTitleUIBack(function ( ... )
        SuitsChapterMgr.CurChapter = nil
        PageMgr.CloseView()
        PageMgr.CloseMgr()
    end)

    SuitsChapterMgr.SendGetChapter(function()
        self:_Display()
    end)
end

function SuitsChapterChapter:Over()
    self.root:Hide()
end

function SuitsChapterChapter:_Display()
    --
    self.box:SetItemNum(#SuitsChapterMgr.DataChapter.sectionList)

    if self.chapter == nil then
        self.chapter = SuitsChapterMgr.DataChapter.curSection
    end
    if self.chapter == 0 then
        self.chapter = SuitsChapterMgr.DataChapter.passSection + 1
    end
    self.box:SetFirstItem(self.chapter - 2)
end

function SuitsChapterChapter:_UpdateChapterItem(item, index)
    local section_info = SuitsChapterMgr.DataChapter.sectionList[index]
    local panel_info = wolf.UnitUIMgr:GetUINode(item, "panel_info")
    local is_select  = false
    local is_enable  = false

    if SuitsChapterMgr.DataChapter.curSection == 0 then
        if (SuitsChapterMgr.DataChapter.passSection + 1) == index 
            or (SuitsChapterMgr.DataChapter.passSection == #SuitsChapterMgr.DataChapter.sectionList and SuitsChapterMgr.DataChapter.passSection == index) then
            wolf.UnitUIMgr:GetUINode(item, "image_bg_select"):Show()
            wolf.UnitUIMgr:GetUINode(panel_info, "image_line_t"):Hide()
            wolf.UnitUIMgr:GetUINode(panel_info, "image_line_b"):Hide()
            panel_info:SetLocalPos(cc.p(0, 20))
            is_select = true
        else
            wolf.UnitUIMgr:GetUINode(item, "image_bg_select"):Hide()
            wolf.UnitUIMgr:GetUINode(panel_info, "image_line_t"):Show()
            wolf.UnitUIMgr:GetUINode(panel_info, "image_line_b"):Show()
            panel_info:SetLocalPos(cc.p(0, 0))
        end
    else
        if SuitsChapterMgr.DataChapter.curSection == index then
            wolf.UnitUIMgr:GetUINode(item, "image_bg_select"):Show()
            wolf.UnitUIMgr:GetUINode(panel_info, "image_line_t"):Hide()
            wolf.UnitUIMgr:GetUINode(panel_info, "image_line_b"):Hide()
            panel_info:SetLocalPos(cc.p(0, 20))
            is_select = true
        else
            wolf.UnitUIMgr:GetUINode(item, "image_bg_select"):Hide()
            wolf.UnitUIMgr:GetUINode(panel_info, "image_line_t"):Show()
            wolf.UnitUIMgr:GetUINode(panel_info, "image_line_b"):Show()
            panel_info:SetLocalPos(cc.p(0, 0))
        end
    end

    if SuitsChapterMgr.DataChapter.isCalculate then
        wolf.UnitUIMgr:GetUINode(item, "image_bg_select/image_select"):Hide()
    else
        wolf.UnitUIMgr:GetUINode(item, "image_bg_select/image_select"):Show()
    end

    if SuitsChapterMgr.DataChapter.passSection >= (index - 1) then
        wolf.UnitUIMgr:GetUINode(panel_info, "image_type"):UIActive()
        wolf.UnitUIMgr:GetUINode(panel_info, "image_lock"):Hide()
        is_enable = true
    else
        wolf.UnitUIMgr:GetUINode(panel_info, "image_type"):UIForbid()
        wolf.UnitUIMgr:GetUINode(panel_info, "image_lock"):Show()
    end

    if section_info.sectionCanReward then
        wolf.UnitUIMgr:GetUINode(panel_info, "image_new"):Show()
    else
        wolf.UnitUIMgr:GetUINode(panel_info, "image_new"):Hide()
    end

    wolf.UnitUIMgr:GetUINode(panel_info, "label_title"):SetTextTemplate(self:_GetTextStyle(is_select))
    wolf.UnitUIMgr:GetUINode(panel_info, "label_title"):SetTextStr(section_info.intro)
    wolf.UnitUIMgr:GetUINode(panel_info, "label_title_reward"):SetTextTemplate(self:_GetTextStyle(is_select))

    local text_reward = Utils.GenerateHtmlStr({Utils.GetString("suits_chapter_reward"), self:_GetTextStyle(is_select), 24})
    text_reward = text_reward .. "<FRAME file=Data/Art/UI_new/icon_item.plist scale=0.3>zhanxunbi</FRAME>"
    text_reward = text_reward .. Utils.GenerateHtmlStr({tostring(SuitsChapterMgr.GetCurItemNumber(section_info.sectionReward)), self:_GetTextStyle(is_select), 24})
    wolf.UnitUIMgr:GetUINode(panel_info, "label_reward_1"):SetTextStr(text_reward)
    local text_limit = string.gsub(Utils.GetString("suits_chapter_reward_limit"), "{1}", tostring(SuitsChapterMgr.GetMaxItemNumber(section_info.sectionReward)))
    wolf.UnitUIMgr:GetUINode(panel_info, "label_reward_2"):SetTextTemplate(self:_GetTextStyle(is_select))
    wolf.UnitUIMgr:GetUINode(panel_info, "label_reward_2"):SetTextStr(text_limit)

    local image_type = "taozhuang_huanzhou_xinxi_icon1"
    if section_info.pic == "1" or section_info.pic == "2" or section_info.pic == "3" then
        image_type = "taozhuang_huanzhou_xinxi_icon" .. section_info.pic
    end
    wolf.UnitUIMgr:GetUINode(panel_info, "image_type"):SetImageInfo(image_type)

    wolf.UnitUIMgr:GetUINode(item, "btn_select"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ()
        if is_enable then
            SuitsChapterMgr.ShowView(SuitsChapterViewType.View_Level, index)
        else
            MessageInfo.ShowMsgError(Utils.GetString("suits_chapter_limit"))
        end
    end)
end

function SuitsChapterChapter:_GetTextStyle(is_select)
    if is_select then
        return "new_common"
    else
        return "new_xuanshang"
    end
end

return SuitsChapterChapter