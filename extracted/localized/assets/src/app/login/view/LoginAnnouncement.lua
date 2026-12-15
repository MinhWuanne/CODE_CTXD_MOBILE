local LoginAnnouncement = class("LoginAnnouncement", require("src.app.common.view.UIDialogNew"))

--游戏公告
function LoginAnnouncement:ctor()
    self.super.ctor(self, DialogType.black)

    --
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/login_announcement.layout")
    self.announcement = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_announcement/root")
    self.announcement:Show()

    --
    self.content_lines = {}
    self.content_nodes = {}
    self.announcement_text = wolf.UnitUIMgr:GetUINode(self.announcement, "Page")
    --
    self.page_width = 900
    self.page_hight = 390
    self.callback   = nil
end

function LoginAnnouncement:Start(content, title, callback)
    if tostring(title) == "" then
        title = "login_announcement"
    end

    self.super.Start(self, self.announcement, title, true, false, false, function() self:OkClick() end)
    self._dialog_bg[self.dialog_type]:Hide()
    
    wolf.UnitUIMgr:GetUINode(self.announcement, "panel_title/label_title"):SetTextStr(title)
    UIbtn.MakeBtn(wolf.UnitUIMgr:GetUINode(self.announcement, "ui_btn_yellow"), "login_announcement_button", function() PageMgr.CloseView() end)

    if content ~= nil then
        self:InitAnnouncement(content)
    end

    self.callback = callback

    -- 埋点
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ShowAnnouncement)
end

function LoginAnnouncement:Over()
    self.announcement:Hide()
    self.content_lines = {}
    self.content_nodes = {}

    self.super.Over(self)
    --
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/login_announcement.layout")
end

function LoginAnnouncement:OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/login_announcement.layout")
end

function LoginAnnouncement:InitAnnouncement(content)
    self.content_lines = string.split(string.gsub(content, "\n\n", "\n \n"), "\n")
    local content_hight = 0

    self.announcement_text:ClearPage()
    for idx = 1,#self.content_lines do
        local line_text = Utils.GenerateHtmlStr({self.content_lines[idx],"new_common_24", 24})
        local line_size = UIHelper.CalcSizeRichText(line_text, self.page_width)

        if content_hight < self.page_hight then
            local richText = UIHelper.CreateRichText(line_text, self.page_width)
            richText:SetAnchorPoint(cc.p(0, 0.5))
            richText:SetHorAligment(HorAligment.left)
            self.content_nodes[idx] = richText
            self.announcement_text:AddPage(richText)
        else
            self.content_nodes[idx] = nil
            self.announcement_text:AddPage(line_size.y)
        end

        content_hight = content_hight + line_size.y
    end

    self.announcement_text:AddEventLua(Evt.Evt_Core_UI_Box_Page_Show, function(event) self:ShowAnnouncementPage(event) end)
    self.announcement_text:AddEventLua(Evt.Evt_Core_UI_Box_Page_Hide, function(event) self:HideAnnouncementPage(event) end)
end

function LoginAnnouncement:ShowAnnouncementPage(event)
    local index = event:GetData_int()
    local line_node = self.announcement_text:GetPageControl(index)
    index = index + 1
    
    if self.content_nodes[index] == nil then
        local line_text = Utils.GenerateHtmlStr({self.content_lines[index],"new_common_24", 24})
        local richText = UIHelper.CreateRichText(line_text, self.page_width)
        richText:SetAnchorPoint(cc.p(0, 0.5))
        richText:SetHorAligment(HorAligment.left)
        self.announcement_text:SetPage(event:GetData_int(), richText)
        self.content_nodes[index] = richText
    end
end

function LoginAnnouncement:HideAnnouncementPage(event)
    local index = event:GetData_int()
    local line_node = self.announcement_text:GetPageControl(index)
    index = index + 1

    if self.content_nodes[index] ~= nil then
        self.content_nodes[index]:LeaveParent()
        self.content_nodes[index] = nil
    end
end

function LoginAnnouncement:OkClick()
    if not SdkMgr.LoginOut then
        LoginMgr.GetLastLoginInfo(self.callback)
    end

    -- 埋点
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.AnnouncementOk)
end

return LoginAnnouncement
