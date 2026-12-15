local MailView = class("MailView")

function MailView:ctor(ui)
	self.ui = ui

    self.mail_type = MailMgr.SHOW_TAB.SYSMAIL
    self.mail_list = {}
    self.rpName = {"tbtn_sys", "tbtn_privy", "tbtn_charge"}

    self.sysID = nil
    self.priyID = nil
    self.chargeID = nil

    self.panel_tab = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
    local _tTabText = {"mail_type_system", "mail_type_privy", "san_slg_common_charge"}
    self.tab_mail, self.tbtns = UITab.MakeTabVer(self.panel_tab, 196, 678, _tTabText)
    self:_CreateTabRp()

	self.btn_onekey   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/btn_onekey")
    self.btn_write    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/btn_write")
	self.lbl_cnt      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/lbl_cnt")
    --
    self.box_mail     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_list/box_mail")
	self.lbl_empty    = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_empty")

    UIbtn.MakeBtn(self.btn_onekey, "mail_onekey_recv", function() self:OneKeyRecv() end)
    UIbtn.MakeBtn(self.btn_write, "mail_write", function() self:WriteMail() end)

    self.tab_mail:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt) self:_SwitchMailTab(evt) end)
    self.box_mail:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:RefreshMailItem(evt) end)
end

function MailView:Start(mail_type)
    if not self.ui or self.ui:IsVisible() then return end
    self.mail_type = mail_type or MailMgr.SHOW_TAB.SYSMAIL

    self:_SetUI()
    self.tab_mail:InitTab(self.mail_type)
end

function MailView:Over()
    if self.ui then
        self.ui:Hide()
        self.ui = nil
    end
    DownloadMgr.DeleteAllDownload("MailView")
    DoEvent.RemoveEvent(Evt.Evt_SysMails_List, self.sysID)
    DoEvent.RemoveEvent(Evt.Evt_PriyMails_List, self.priyID)
    DoEvent.RemoveEvent(Evt.Evt_ChargeMails_List, self.chargeID)
end

function MailView:_SetUI()
    self.box_mail:SetItemNum(0)
end

-- 创建页签红点
function MailView:_CreateTabRp()
    for k, tbtn in ipairs(self.tbtns) do
        local rp = display.newFrame()
        rp:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
        rp:SetAnchorPoint(cc.p(0.5, 0.5))
        rp:SetFrame("common_ts_1")
        tbtn:AddChild(rp)
        rp:SetLocalPos(cc.p(15, tbtn:GetSize().y-15))
        rp:SetNodeName(self.rpName[k])
        rp:Hide()
    end
end

-- 设置红的显示
function MailView:SetRpVisibleByIdx(tab_idx, visible)
    local tbtn = self.tbtns[tab_idx+1]
    if tbtn then
        local rp = tbtn:GetChildByName(self.rpName[tab_idx+1]):SetVisible(visible)
    end
end

-- 设置页签红点
function MailView:SetTabRp()
    for i = 0, 2 do
        local un_r_cnt, max_cnt, cur_cnt = 0, 0, 0
        if MailMgr.SHOW_TAB.SYSMAIL == i then
            un_r_cnt, max_cnt, cur_cnt = MailMgr.sysMailCtrl:GetSysMailCnt()
        elseif MailMgr.SHOW_TAB.PRIVYMAIL == i then
            un_r_cnt, max_cnt, cur_cnt = MailMgr.privyMailCtrl:GetPrivyMailCnt()
            if MailMgr.hasUnreadPrivateMail then
                un_r_cnt = 1
            end
        elseif MailMgr.SHOW_TAB.CHARGEMAIL == i then
            un_r_cnt = MailMgr.sysMailCtrl:GetChargeMailUnreadCnt()
        end

        self:SetRpVisibleByIdx(i, un_r_cnt~=0)
    end
end

function MailView:_GetMailList(mail_type)
    if MailMgr.SHOW_TAB.SYSMAIL == mail_type then
        return MailMgr.sysMailCtrl:GetMailList()
    elseif self.mail_type == MailMgr.SHOW_TAB.PRIVYMAIL then
        return MailMgr.privyMailCtrl:GetMailList()
    elseif self.mail_type == MailMgr.SHOW_TAB.CHARGEMAIL then
        return MailMgr.chargeMailCtrl:GetMailList()
    end
end

function MailView:_GetMailReadFlag(mail_data)
    if MailMgr.SHOW_TAB.SYSMAIL == self.mail_type then
        return mail_data.isRead
    elseif self.mail_type == MailMgr.SHOW_TAB.PRIVYMAIL then
        return mail_data.hasRead
    elseif self.mail_type == MailMgr.SHOW_TAB.CHARGEMAIL then
        return mail_data.isRead
    end
end

function MailView:_SwitchMailTab(evt)
    local index = evt:GetData_int()
    self.mail_type = index
    local function RefreshUI(mail_type)
        if nil == mail_type then
            print("--- server error ---")
        else
            self:UpdateUI(mail_type)
            self.ui:Show()
        end
    end
    if self.mail_type == MailMgr.SHOW_TAB.SYSMAIL then
        self.sysID = DoEvent.RequestEvent(Evt.Evt_SysMails_List, RefreshUI)
    elseif self.mail_type == MailMgr.SHOW_TAB.PRIVYMAIL then
        self.priyID = DoEvent.RequestEvent(Evt.Evt_PriyMails_List, RefreshUI)
    elseif self.mail_type == MailMgr.SHOW_TAB.CHARGEMAIL then
        self.chargeID = DoEvent.RequestEvent(Evt.Evt_ChargeMails_List, RefreshUI)
    end
    PageMgr.SetMgrStartArags(MailMgr.__cname, Common.Pack(index))
end

function MailView:GetCurMailType()
    return self.mail_type
end

function MailView:UpdateUI(mail_type)
    if self.mail_type ~= mail_type then return end
    self.mail_list = self:_GetMailList(mail_type)
    local un_r_cnt, max_cnt, cur_cnt = 0, 0, 0
    if MailMgr.SHOW_TAB.SYSMAIL == mail_type then
        un_r_cnt, max_cnt, cur_cnt = MailMgr.sysMailCtrl:GetSysMailCnt()
    elseif self.mail_type == MailMgr.SHOW_TAB.PRIVYMAIL then
        un_r_cnt, max_cnt, cur_cnt = MailMgr.privyMailCtrl:GetPrivyMailCnt()
    elseif self.mail_type == MailMgr.SHOW_TAB.CHARGEMAIL then
        un_r_cnt, max_cnt, cur_cnt = MailMgr.chargeMailCtrl:GetChargeMailCnt()
    end
    self.lbl_cnt:SetTextStr(un_r_cnt .. "/" .. max_cnt)
    -- self.lbl_cnt:SetVisible(self.mail_type ~= MailMgr.SHOW_TAB.CHARGEMAIL)

    self.btn_onekey:SetVisible(MailMgr.SHOW_TAB.SYSMAIL == mail_type)    
    self.btn_write:SetVisible(MailMgr.SHOW_TAB.PRIVYMAIL == mail_type)
    self.lbl_empty:SetVisible(cur_cnt == 0)
    self:SetTabRp()

    self.box_mail:SetItemNum(#self.mail_list)
end

function MailView:RefreshMailItem(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    local btn               = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local lbl_intro         = wolf.UnitUIMgr:GetUINode(btn, "lbl_intro")
    local lbl_time          = wolf.UnitUIMgr:GetUINode(btn, "lbl_time")
    local lbl_expire_time   = wolf.UnitUIMgr:GetUINode(btn, "lbl_expire_time")
    local lbl_name          = wolf.UnitUIMgr:GetUINode(btn, "lbl_name")
    local mail_icon         = wolf.UnitUIMgr:GetUINode(btn, "mail_icon")
    local img_icon          = wolf.UnitUIMgr:GetUINode(btn, "img_icon")

    local mail_data = self.mail_list[index + 1]
    if not mail_data then return end

    local time_str = Utils.TimeToGMT(tonumber(mail_data.mailTime)/1000)
    lbl_time:SetTextStr(os.date("%m-%d   %H:%M", time_str))


    if mail_data.expireTime then
        local time_str = Utils.TimeToGMT(tonumber(mail_data.expireTime)/1000)
        local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("mail_expire_time_format"),os.date("%y-%m-%d   %H:%M", time_str))
        lbl_expire_time:SetTextStr(texts)
    end

    

    if self:_GetMailReadFlag(mail_data) then
        img_icon:SetImageInfo("youjian_icon_yikaiqi")
    else
        img_icon:SetImageInfo("youjian_icon_weikaiqi")
    end

    lbl_name:SetTextStr(mail_data.fromName or mail_data.targetName)
    local str = mail_data.title or mail_data.content
    local intro = Utils.SubUtf8String(str, 1, 20, true)
    lbl_intro:SetTextStr(intro)
    if lbl_intro.SetTextTemplate then lbl_intro:SetTextTemplate("new_ts2") end

    if self.mail_type == MailMgr.SHOW_TAB.SYSMAIL then
        mail_icon:SetVisible(mail_data.hasAttachment)
        if mail_data.hasAttachment then
            if 9 == mail_data.attachment.type then
                mail_data.attachment.type = 9
                mail_data.attachment.itemId = mail_data.attachment.itemId
                mail_data.attachment.name = mail_data.attachment.name
                mail_data.attachment.pic = mail_data.attachment.heroInfo.pic
                mail_data.attachment.quality = mail_data.attachment.heroInfo.aptitude
                mail_data.attachment.num = mail_data.attachment.num
            end
            UIicon.SetItem(mail_icon, UIicon.FogRwdData2ItemData(mail_data.attachment))
        else
        end
    elseif self.mail_type == MailMgr.SHOW_TAB.PRIVYMAIL then
        mail_data.mode = 0
        UIicon.SetItem(mail_icon, UIicon.MailPrivAvatar(mail_data))
        DownloadMgr.AddDownloadPic("MailView", mail_data.targetPic, mail_icon, index)
    elseif self.mail_type == MailMgr.SHOW_TAB.CHARGEMAIL then
        mail_icon:SetVisible(false)
    end

    local function SelectItem()
        if MailMgr.SHOW_TAB.SYSMAIL == self.mail_type or MailMgr.SHOW_TAB.CHARGEMAIL == self.mail_type then
            MailMgr.ShowMailContent(mail_data.vid)
            if MailMgr.SHOW_TAB.SYSMAIL == self.mail_type then
                if not mail_data.hasAttachment then
                    MailMgr.sysMailCtrl:SetMailReadFlag(mail_data.vid)
                end
            else
                MailMgr.chargeMailCtrl:SetMailReadFlag(mail_data.vid)
            end
            if not mail_data.hasAttachment then
                self:UpdateUI(self.mail_type)
            end
        else
            MailMgr.ShowPrivyMailContent(mail_data.targetId)
            MailMgr.privyMailCtrl:SetMailReadFlag(mail_data.targetId)
            self:UpdateUI(self.mail_type)
        end
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectItem)
end

-- 写邮件
function MailView:WriteMail()
    PageMgr.OpenView("src.app.mail.view.MailWriteView")
end

function MailView:OneKeyRecv()
    MailMgr.GetAllAttachment()
end

return MailView
