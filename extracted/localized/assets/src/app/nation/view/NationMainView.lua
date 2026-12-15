local NationMainView = class("NationMainView")

function NationMainView:ctor( )
    Utils.DebugLog("NationMgr","NationMainView:ctor()")
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/nation.layout")
    self:HideView()
    -- wolf.UnitUIMgr:GetInstance():HideUI(self.ui)
    local panel_gurad_tip = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_tip_gurad/panel_gurad_tip")
    panel_gurad_tip:Hide()
    
    local close = wolf.UnitUIMgr:GetUINode(panel_gurad_tip, "close")
    close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        panel_gurad_tip:Hide()
    end)

    local Layout_center = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")

    local btn_Officer = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/btn_Officer")
    btn_Officer:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        NationMgr.EnterOfficer()
    end)
    local edit_announcement = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_announcement/img_annoucement_bg/edit_announcement")

    self.can_write = false
    local isWrite = false
    local label_text = nil
    edit_announcement:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_Start,function ( ... )
        isWrite = true
    end)

    edit_announcement:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
        local text = edit_announcement:GetText()
        self:setAnnouncement(label_text)
        NationMgr.TryToPublishAnnouncement(text)
        isWrite = false
    end)

    local btn_write = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_announcement/btn_write")
    btn_write:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        if not self.can_write then
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_announcement_edit_tip"))
            return
        end

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips3")
            return
        end

        if isWrite then
            edit_announcement:CloseKeyboard()
        else
            edit_announcement:OpenKeyboard()
        end
    end)

    local btn_union = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/btn_union")
    btn_union:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        NationMgr.ShowUnionTip(false)
    end)
    
    local btn_task = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/btn_task")
    btn_task:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        NationMgr.EnterTask()
    end)

    local btn_corps = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/btn_corps")
    btn_corps:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        NationMgr.EnterCorps()
    end)
    
    local img_bg = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg")
    local btn_store = wolf.UnitUIMgr:GetUINode(img_bg, "btn_store")
    btn_store:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        NationMgr.EnterNationStore()
    end)

    local img_bg = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg")
    local btn_upgrade = wolf.UnitUIMgr:GetUINode(img_bg, "panel_info/btn_upgrade")
    UIbtn.MakeBtn(btn_upgrade, "capital_building_upgrade", function (  )
        NationMgr.TryToUpgradeNationLevel()
    end)


    local btn_help = wolf.UnitUIMgr:GetUINode(img_bg, "panel_info/btn_help")
    UIbtn.MakeBtn(btn_help, "nation_privilege", function (  )
        NationMgr.LoadNationPrivilege()
    end)

    local btn = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_counsellor/panel_btn/btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        self:ShowAppointment()
    end)

    local isWriteQQ = false
    local img_qq_bg = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement/panel_bottom/img_qq_bg")
    local edit_qq = wolf.UnitUIMgr:GetUINode(img_qq_bg, "edit_qq")
    edit_qq:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_Start,function ( ... )
        isWriteQQ = true

    end)
    edit_qq:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_Start,function ( ... )
        isWriteQQ = true
    end)
    edit_qq:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
        if not self.can_write then
            self:SetQQStr(self.qqStr)
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_announcement_edit_tip"))
            return
        end

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            self:SetQQStr(self.qqStr)
            MessageInfo.ShowMsgError("SendMsgTips3")
            return
        end

        local text = edit_qq:GetText()
        self:SetQQStr(self.qqStr)
        NationMgr.TryToSaveQQ(text)
        isWriteQQ = false
    end)

    if ProductLine.efunRPIN or ProductLine.UseBT then
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement/panel_bottom"):Hide()
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement_imp/panel_bottom"):Hide()
    elseif ProductLine.UseJPSixWaves then
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement/panel_bottom/img_wx_bg"):Hide()
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement_imp/panel_bottom/img_wx_bg"):Hide()
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement/panel_bottom/img_qq_bg"):Hide()
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement_imp/panel_bottom/img_qq_bg"):Hide()
    end

    if ProductLine.efunXM then
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement/panel_bottom/img_qq_bg/label_title"):SetTextStr("nation_qq_tip_hw")
        -- wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement/panel_bottom/img_wx_bg/label_title"):SetTextStr("nation_wx_tip_hw")
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement/panel_bottom/img_qq_bg/edit_qq"):SetText("nation_announcement_edit_qq_hw")
        -- wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement/panel_bottom/img_wx_bg/edit_wx"):SetText("nation_announcement_edit_wx_hw")
    end

    local btn = wolf.UnitUIMgr:GetUINode(img_qq_bg, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        if not self.can_write then
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_announcement_edit_tip"))
            return
        end

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips3")
            return
        end

        if isWriteQQ then
            edit_qq:CloseKeyboard()
        else
            edit_qq:OpenKeyboard()
        end
    end)
    btn:Hide()

    self.btn_mail = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/btn_mail")
    UIbtn.MakeBtn(self.btn_mail, "nation_mail_tip", function (  )
        PageMgr.OpenView("src.app.mail.view.MailWriteView",{" ",true})
    end)

    local btn_official = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/btn_official")
    btn_official:Hide()

    local isWriteWX = false
    local img_wx_bg = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement/panel_bottom/img_wx_bg")
    local edit_wx = wolf.UnitUIMgr:GetUINode(img_wx_bg, "edit_wx")
    edit_wx:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_Start,function ( ... )
        isWriteWX = true
    end)
    edit_wx:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
        if not self.can_write then
            self:SetWXStr(self.wxStr)
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_announcement_edit_tip"))
            return
        end

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips3")
            self:SetWXStr(self.wxStr)
            return
        end

        local text = edit_wx:GetText()
        self:SetWXStr(self.wxStr)
        NationMgr.TryToSaveWX(text)
        isWriteWX = false
    end)

    local btn = wolf.UnitUIMgr:GetUINode(img_wx_bg, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        if not self.can_write then
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_announcement_edit_tip"))
            return
        end

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips3")
            return
        end

        if isWriteWX then
            edit_wx:CloseKeyboard()
        else
            edit_wx:OpenKeyboard()
        end
    end)
    btn:Hide()

    --王朝
    local edit_announcement_imp = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_announcement_imp/img_annoucement_bg/edit_announcement")

    self.can_write = false
    local isWrite = false
    local label_text = nil
    edit_announcement_imp:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_Start,function ( ... )
        isWrite = true
    end)

    edit_announcement_imp:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
        local text = edit_announcement_imp:GetText()
        self:setAnnouncement(label_text)
        NationMgr.TryToPublishAnnouncement(text)
        isWrite = false
    end)

    local btn_write = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_announcement_imp/btn_write")
    btn_write:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        if not self.can_write then
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_announcement_edit_tip"))
            return
        end

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips3")
            return
        end

        if isWrite then
            edit_announcement_imp:CloseKeyboard()
        else
            edit_announcement_imp:OpenKeyboard()
        end
    end)

    if ProductLine.useMobo == true then
        btn_write:Hide()
    end

    local img_bg = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg")

    local btn_help = wolf.UnitUIMgr:GetUINode(img_bg, "panel_info_imp/btn_help")
    UIbtn.MakeBtn(btn_help, "nation_privilege", function (  )
        NationMgr.LoadNationPrivilege()
    end)

    local isWriteQQ = false
    local img_qq_bg = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement_imp/panel_bottom/img_qq_bg")
    local edit_qq = wolf.UnitUIMgr:GetUINode(img_qq_bg, "edit_qq")
    edit_qq:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_Start,function ( ... )
        isWriteQQ = true

    end)
    edit_qq:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
        if not self.can_write then
            self:SetQQStr(self.qqStr)
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_announcement_edit_tip"))
            return
        end

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            self:SetQQStr(self.qqStr)
            MessageInfo.ShowMsgError("SendMsgTips3")
            return
        end

        local text = edit_qq:GetText()
        self:SetQQStr(self.qqStr)
        NationMgr.TryToSaveQQ(text)
        isWriteQQ = false
    end)

    local btn = wolf.UnitUIMgr:GetUINode(img_qq_bg, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        if not self.can_write then
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_announcement_edit_tip"))
            return
        end

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips3")
            return
        end

        if isWriteQQ then
            edit_qq:CloseKeyboard()
        else
            edit_qq:OpenKeyboard()
        end
    end)
    btn:Hide()

    local isWriteWX = false
    local img_wx_bg = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_announcement_imp/panel_bottom/img_wx_bg")
    local edit_wx = wolf.UnitUIMgr:GetUINode(img_wx_bg, "edit_wx")
    edit_wx:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_Start,function ( ... )
        isWriteWX = true
    end)
    edit_wx:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
        if not self.can_write then
            self:SetWXStr(self.wxStr)
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_announcement_edit_tip"))
            return
        end

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            self:SetWXStr(self.wxStr)
            MessageInfo.ShowMsgError("SendMsgTips3")
            return
        end

        local text = edit_wx:GetText()
        self:SetWXStr(self.wxStr)
        NationMgr.TryToSaveWX(text)
        isWriteWX = false
    end)

    local btn = wolf.UnitUIMgr:GetUINode(img_wx_bg, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        if not self.can_write then
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_announcement_edit_tip"))
            return
        end

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips3")
            return
        end

        if isWriteWX then
            edit_wx:CloseKeyboard()
        else
            edit_wx:OpenKeyboard()
        end
    end)
    btn:Hide()
    local panel_des = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/panel_des")
    local btn_help = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_info_imp/btn_help")
    UIbtn.MakeBtn(btn_help, "nation_dynasty_tip", function (  )
        PageMgr.OpenView("src.app.dynasty.view.DynastyRule", nil,{panel_des})
    end)

    local edit_title = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_info_imp/edit_title")
    local isWrite = false
    local label_text = nil
    edit_title:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_Start,function ( ... )
        isWrite = true
        label_text = edit_title:GetText()
    end)

    edit_title:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
        local text = edit_title:GetText()
        self:SetDynastyName(label_text)
        NationMgr.TryToChangeDynastyName(text)
        isWrite = false
    end)

    local btn_write = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_info_imp/btn_write")
    btn_write:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        if not self.can_write then
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_announcement_edit_tip"))
            return
        end

        if ProductLine.UseMainland and not ProductLine.enableSendMsg then
            MessageInfo.ShowMsgError("SendMsgTips3")
            return
        end

        if isWrite then
            edit_title:CloseKeyboard()
        else
            edit_title:OpenKeyboard()
        end
    end)

    if ProductLine.useMobo == true then
        btn_write:Hide()
    else
        btn_write:Show()
    end

end

function NationMainView:Destory(  )
    self:HideView()
    DownloadMgr.DeleteAllDownload("NationMainView")
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end
--

function NationMainView:ShowViewByData( data ,isTop)
    Utils.DebugLog("NationMgr","NationMainView:ShowViewByData")
    local expInfo = data.nations
    local guradInfo = {}
    guradInfo.exp = data.defNpcExp
    guradInfo.max_exp = data.defNpcExpCeil
    guradInfo.lv = data.defNpcLv
    local isShowUpgrade = data.showNationUpgrade
    self.can_write = isShowUpgrade
    local taskInfo = {id = data.taskId, left = data.nextTaskCd}
    local nextTaskTime = data.nextTaskTime
    self:ShowNationLevel(expInfo,isShowUpgrade)
    self:ShowTaskView(taskInfo)
    self:ShowGurad(guradInfo)
    self:RefreshRedPoint()
    self:SetUnionStatue()
    local Layout_center = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")
    Layout_center:Show()

    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
    -- if isTop then
    --     wolf.UnitUIMgr:GetInstance():ToTop(self.ui)
    -- end

    self.isKing = data.isKing

    if self.isKing then
        self.btn_mail:Show()
    else
        self.btn_mail:Hide()
    end

    local info = data.nations[PlayerData.force].playerDto
    if info then
        info.headframe = data.nations[PlayerData.force].headframe
    end
    self:ShowConsellorPanel(info)
end

function NationMainView:ShowNationLevel( info,isShowUpgrade )

    local force = ValueModify.GetValue(ValueModify.type.nation)
    local idx = 1
    local data = nil
    local other_infos = {}
    for i=1,#info do
        data = info[i]
        if data.forceId == force then
            idx = i
            break
        end
        other_infos[#other_infos + 1] = data
    end

    for i=idx + 1,#info do
        other_infos[#other_infos + 1] = info[i]
    end

    local Layout_center = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")
    local img_bg = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg")
    self.dynastyOpen = data.dynastyOpen and VersionMgr.IsEnable(VersionMgr.FuncEnum.WC)
    self.sign_str = ""
    if self.dynastyOpen then
        wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_announcement"):Hide()
        wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_info"):Hide()
        wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_announcement_imp"):Show()
        wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_info_imp"):Show()
        self.sign_str = "_imp"
    end


    -- local rich_nation_level = wolf.UnitUIMgr:GetUINode(img_bg, "rich_nation_level")

    local label_nation_level = wolf.UnitUIMgr:GetUINode(img_bg, "panel_info/label_nation_level")
    label_nation_level:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_level_tip"),wolf.TranslateMgr:GetInstance():GetText("san_slg_num_"..data.lv)))
    local btn_corps = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/btn_corps")
    if data.lv > 2 and WorldMgr.IsLegionEnable() then
        btn_corps:Show()
    else
        btn_corps:Hide()
    end
    
    -- local nationLevelStr = Utils.GenerateHtmlStr(
    --         {string.format(wolf.TranslateMgr:GetInstance():GetText("nation_level_tip"),wolf.TranslateMgr:GetInstance():GetText("san_slg_num_"..data.lv)), "ui_title", 35},
    --         {tips, "ui_content", 20}
    --     )
    -- rich_nation_level:SetTextStr(nationLevelStr)

    local img_flag = wolf.UnitUIMgr:GetUINode(img_bg, "panel_info/img_nation_self")
    local flag_name = self:GetNationFlag(force)
    if flag_name then
        img_flag:SetImageInfo(flag_name)
    end
    Utils.GetNationAlias(img_flag, force, data.forceName)
    local label_lv = wolf.UnitUIMgr:GetUINode(img_bg, "panel_info/img_pro_bg_self/img_box/label_lv")
    label_lv:SetTextStr(tostring(data.lv))
    self.lv = data.lv
    local cur = data.exp
    local max = data.expCeil
    local progressBarLayer = wolf.UnitUIMgr:GetUINode(img_bg, "panel_info/img_pro_bg_self/progressBarLayer")
    progressBarLayer:SetIndex(force - 1)

    local progressBar_self_exp = progressBarLayer:GetCurControl()
    progressBar_self_exp:SetMaxNum(max)
    progressBar_self_exp:SetCurNum(cur , true)
    self.exp = cur
    self.expCeil = max
    local label = wolf.UnitUIMgr:GetUINode(progressBar_self_exp, "label")
    label:SetTextStr(cur.."/"..max)

    local btn_upgrade = wolf.UnitUIMgr:GetUINode(img_bg, "panel_info/btn_upgrade")
    if isShowUpgrade then
        btn_upgrade:Show()
    else
        btn_upgrade:Hide()
    end

    self:ShowExp(other_infos)

    local notice = data.notice
    self:setAnnouncement(notice)

    local qq = data.qq
    self:SetQQStr(qq)

    local weixin = data.weixin
    self:SetWXStr(weixin)

    if self.dynastyOpen then
        self:UpdateDynastyUI(data,other_infos)
    end
end

function NationMainView:ShowExp( expInfo )
    local data = nil
    local force = nil
    local cur = nil
    local level = nil
    local max = nil
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")
    local progress = nil
    local label = nil
    local rich_force = nil

    for i=1,#expInfo do
        data = expInfo[i]
        force = data.forceId
        cur = data.exp
        level = data.lv
        max = data.expCeil   
        -- local name = "rich_nation_other"..i
        -- rich_force = wolf.UnitUIMgr:GetUINode(layout, "rich_nation_other"..i)
        -- local forceStr = Utils.GenerateHtmlStr(
        --     {Utils.GetAreaName(force),"ui_country_"..Utils.GetAreaType(force), 23},
        --     {"Lv"..level, "ui_number_special4", 22}
        -- )
        -- rich_force:SetTextStr(forceStr)
        local img_flag = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_info/img_nation_other_"..i)
        local flag_name = self:GetNationFlag(force)
        if flag_name then
            img_flag:SetImageInfo(flag_name)
        end
        Utils.GetNationAlias(img_flag, force, data.forceName)
        local label_lv = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_info/img_pro_bg_other_"..i.."/img_box/label_lv")
        label_lv:SetTextStr(tostring(level))
        local progressBarLayer = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_info/img_pro_bg_other_"..i.."/progressBarLayer")
        progressBarLayer:SetIndex(force - 1)
        progress = progressBarLayer:GetCurControl()
        progress:SetMaxNum(max)
        progress:SetCurNum(cur,true)

        label =  wolf.UnitUIMgr:GetUINode(progress, "label")
        label:SetTextStr(cur.."/"..max)
    end

end

function NationMainView:ShowGurad( info )

    local level = info.lv
    local cur_exp = info.exp
    local max_exp = info.max_exp
    local Layout_center = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")
    local btn_gurad = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/btn_gurad")
    btn_gurad:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowGuradTip()
    end)

    local label = wolf.UnitUIMgr:GetUINode(btn_gurad, "img_title_bg/label")
    label:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_gurad_tip"),level))

    local panel_exp = wolf.UnitUIMgr:GetUINode(btn_gurad, "panel_exp")
    local progress = wolf.UnitUIMgr:GetUINode(panel_exp, "pro_exp")
    progress:SetMaxNum(max_exp)
    progress:SetCurNum(cur_exp,true)

    label = wolf.UnitUIMgr:GetUINode(progress, "label")
    label:SetTextStr(cur_exp.."/"..max_exp)

    -- local rich_gurad = wolf.UnitUIMgr:GetUINode(img_bg, "panel_info/rich_gurad")
    -- local guradStr = Utils.GenerateHtmlStr(
    --         {"nation_gurad_tip", "new_ts1", 24},
    --         {level, "new_ts1", 24},
    --         {"tech_tech_condition_3_2","new_ts1",24},
    --         {" ( "..cur_exp.."/"..max_exp.." )","new_ts1",24}
    --     )
    -- rich_gurad:SetTextStr(guradStr)
end

function NationMainView:ShowTaskView( taskInfo )
    local taskId = taskInfo.id
    local leftTime = nil
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")

    local rich_nation_task_tip = wolf.UnitUIMgr:GetUINode(layout, "img_bg/img_task_info_bg/rich_nation_task_tip")

    if self.dynastyOpen then
        rich_nation_task_tip = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_dynasty/img_task_info_bg/rich_nation_task_tip")
    end

    local textStr = nil
    if not taskId then
        leftTime = taskInfo.left
        textStr = "nation_task_tip_1"
    else
        textStr = "nation_task_tip_2"
    end

    textStr = Utils.GenerateHtmlStr(
            {textStr, "new_common2_18", 25}
        )
    rich_nation_task_tip:SetTextStr(textStr)

    self:SetTimerUI(leftTime)
end

function NationMainView:SetUnionStatue( )
    local Layout_center = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")
    local datas = NationMgr.GetUnion()
    --[[
    +leagueMode [1]
+forceId1 [1]
+forceId3 [2]
+forceId2 [3]
    ]]
    local btn_union = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/btn_union")
    btn_union:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        NationMgr.ShowUnionTip(false)
    end)
    btn_union:Show()

    if not datas or PlayerData.player_lv < 20 then 
        btn_union:Hide()
        return
    end

    local union_datas = {datas.forceId1, datas.forceId2, datas.forceId3}
    local title = wolf.TranslateMgr:GetInstance():GetText(Utils.GetNationName(union_datas[1]))
    title = title..wolf.TranslateMgr:GetInstance():GetText(Utils.GetNationName(union_datas[2]))
    title = title..wolf.TranslateMgr:GetInstance():GetText("nation_union_title"..datas.leagueMode)

    local label = wolf.UnitUIMgr:GetUINode(btn_union, "img_title_bg/label")
    label:SetTextStr(title)
end

function NationMainView:ShowConsellorPanel( info )
    local hero_item = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_counsellor/hero_item")
    local panel_statue = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_counsellor/panel_statue")
    local label_statue = wolf.UnitUIMgr:GetUINode(panel_statue, "label_statue")
    local btn_help = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_counsellor/btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        PageMgr.OpenMgr("NationCounsellorMgr")
    end)

    if not ProductLine.UseMainland then
        btn_help:Hide()
    end

    self.counsellor = info
    if not info then
        hero_item:Hide()
        panel_statue:Show()
        return
    end

    local data = UIicon.RolePicsWithName({pic = info.pic, headframe = info.headframe})
    data.tip = false
    data.btn = true
    UIicon.SetItem(hero_item, data,function ( ... )
        self:ShowAppointment()
    end)
    DownloadMgr.AddDownloadPic("NationMainView", info.pic, hero_item, 1)
    hero_item:Show()
    panel_statue:Hide()
end

function NationMainView:ShowAnnouncementView( announcementInfo )
    -- body
end

function NationMainView:ShowUpgradeInfo( info )
    
end

function NationMainView:ShowUpgradeHelpView(  )
    -- body
end

function NationMainView:ShowNationTask( info )
    -- body
end

function NationMainView:SetTimerUI( leftTime )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")
    local ui_timer = wolf.UnitUIMgr:GetUINode(layout, "img_bg/img_task_info_bg/timer_task")
    if self.dynastyOpen then
        ui_timer = wolf.UnitUIMgr:GetUINode(layout, "img_bg/panel_dynasty/img_task_info_bg/timer_task")
    end
    if not leftTime then
        ui_timer:Hide()
        ui_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
        return
    end
    ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, nil)
    local totalMilsec =24 * 3600 * 1000
    ui_timer:Show()
    ui_timer:SetProgressTime(totalMilsec/1000)
    ui_timer:SetMaxNum(totalMilsec)
    ui_timer:SetCurNum(leftTime, true)
    ui_timer:SetCurNum(0, false)
    ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, NationMgr.LoadViewInfo)
end

function NationMainView:setAnnouncement( text ) 

    local Layout_center = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")

    local edit_announcement = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_announcement"..self.sign_str.."/img_annoucement_bg/edit_announcement")

    if text then
        edit_announcement:SetText(text)
    else
        edit_announcement:SetText("")
    end
end

function NationMainView:SetDynastyName( name )
    local Layout_center = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")

    local edit_title = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_info_imp/edit_title")

    if not name or  string.len(name) < 1 then
        name = Utils.GetNationName(ValueModify.GetValue(ValueModify.type.nation))
    end

    if name then
        edit_title:SetText(name)
    else
        edit_title:SetText("")
    end
end

function NationMainView:SetQQStr( text )
    local Layout_center = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")

    local edit_qq = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_announcement"..self.sign_str.."/panel_bottom/img_qq_bg/edit_qq")
    self.qqStr = text
    if text then
        edit_qq:SetText(text)
    else
        edit_qq:SetText(" ")
    end
end

function NationMainView:SetWXStr( text )
    local Layout_center = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")

    local edit_wx = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/panel_announcement"..self.sign_str.."/panel_bottom/img_wx_bg/edit_wx")
    self.wxStr = text
    if text then
        edit_wx:SetText(text)
    else
        edit_wx:SetText(" ")
    end
end

function NationMainView:GetNationFlag( forceId )

    if SanNation.WEI == forceId then
        return "common_zhenying_wei"
    elseif SanNation.SHU == forceId then
        return "common_zhenying_shu"
    elseif SanNation.WU == forceId then
        return "common_zhenying_wu"
    elseif SanNation.OTHER == forceId then
        return nil
    else
        return nil
    end

end

function NationMainView:RefreshRedPoint( )
    local Layout_center = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")
    local img_red = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/img_name_bg/img_red")
    if RedPointMgr.GetStoreState(RedPointType.GuoJiaShangDian) then
        img_red:Hide()
    else
        img_red:Hide()
    end

    img_red = wolf.UnitUIMgr:GetUINode(Layout_center, "img_bg/btn_task/img_red")
    local datas = WNTaskMgr.GetRedPointDatas()
    if datas and (datas.task or datas.edict) then
        img_red:Show()
    else
        img_red:Hide()
    end 

end

function NationMainView:ShowNationPreviewView(  )
    local datas = {["_level"] = self.lv , ["_max"] = self.expCeil, _cur = self.exp}
    PageMgr.OpenView("src.app.nation.view.NationPreviewView", {datas},{self.ui})
end

function NationMainView:ShowUpgradeTip( )
    MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("nation_upgrade_suc"))
end

function NationMainView:ShowGuradTip( )
    local panel_gurad_tip = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_tip_gurad/panel_gurad_tip")
    panel_gurad_tip:Show()
end

function NationMainView:ShowAppointment()
    if not self.isKing then
        MessageInfo.ShowMsgError("nation_appointment_tip")
        return
    end

    PageMgr.OpenView("src.app.nation.view.NationCounsellorView", nil,{self.ui})
end

function NationMainView:HideView( )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center")
    local ui_timer = wolf.UnitUIMgr:GetUINode(layout, "img_bg/img_task_info_bg/timer_task")
    ui_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
    wolf.UnitUIMgr:GetInstance():HideUI(self.ui)
end

function NationMainView:IsVisible( )
    return self.ui:IsVisible()
end

--[[
    王朝
]]
function NationMainView:UpdateDynastyUI( data,other_data )
    --info
    local panel_info_imp = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_info_imp")
    
    local star = data.star
    local panel_star = wolf.UnitUIMgr:GetUINode(panel_info_imp, "panel_star")
    for i=1,5 do
        local node = wolf.UnitUIMgr:GetUINode(panel_star, "star"..i)
        if i <= star then
            node:SetImageInfo("common_xing1")
        else
            node:SetImageInfo("common_xing2")
        end
    end

    local name = data.forceName or ""
    self:SetDynastyName(name)

    local force = data.forceId
    local section = data.section
    local label_lv = wolf.UnitUIMgr:GetUINode(panel_info_imp, "img_pro_bg_self/img_box/label_lv")
    label_lv:SetTextStr(tostring(section))
    local cur = data.exp
    local max = data.expCeil
    local progressBarLayer = wolf.UnitUIMgr:GetUINode(panel_info_imp, "img_pro_bg_self/progressBarLayer")
    progressBarLayer:SetIndex(force - 1)

    local progressBar_self_exp = progressBarLayer:GetCurControl()
    progressBar_self_exp:SetMaxNum(max)
    progressBar_self_exp:SetCurNum(cur , true)
    self.exp = cur
    self.expCeil = max
    local label = wolf.UnitUIMgr:GetUINode(progressBar_self_exp, "label")
    label:SetTextStr(cur.."/"..max)

    --level,exp
    for i=1,2 do
        local img_nation_other = wolf.UnitUIMgr:GetUINode(panel_info_imp, "img_nation_other_"..i)
        local data = other_data[i]
        local force = data.forceId
        local lv = data.lv
        local star = data.star
        local section = data.section
        local cur = data.exp
        local max = data.expCeil
        local dynastyOpen = data.dynastyOpen
        local flag_name = self:GetNationFlag(force)
        if flag_name then
            img_nation_other:SetImageInfo(flag_name)
        end
        Utils.GetNationAlias(img_nation_other, force, data.forceName)


        local label_level = wolf.UnitUIMgr:GetUINode(img_nation_other, "label_level")
        if dynastyOpen then
            label_level:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_dynasty_level_tip"),tostring(section),tostring(star)))
        else
            label_level:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_level_tip"),wolf.TranslateMgr:GetInstance():GetText("san_slg_num_"..lv)))
        end

        local label_exp = wolf.UnitUIMgr:GetUINode(img_nation_other, "label_exp")
        label_exp:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_exp_tip"),cur,max))
    end 

    local panel_line_left = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_line_left")
    local pos = panel_line_left:GetLocalPos()
    panel_line_left:SetLocalPos(cc.p(pos.x,288))

    local panel_line_right = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_line_right")
    local pos = panel_line_right:GetLocalPos()
    panel_line_right:SetLocalPos(cc.p(pos.x,288))

    local panel_dynasty = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_center/img_bg/panel_dynasty")
    local btn_task = wolf.UnitUIMgr:GetUINode(panel_dynasty, "btn_task")
    btn_task:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        NationMgr.EnterTask()
    end)

    local btn_corps = wolf.UnitUIMgr:GetUINode(panel_dynasty, "btn_corps")
    btn_corps:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        NationMgr.EnterCorps()
    end)

    local img_nation_corps = wolf.UnitUIMgr:GetUINode(panel_dynasty, "img_nation_corps")

    if WorldMgr.IsLegionEnable() then
        btn_corps:Show()
        img_nation_corps:Show()
    else
        btn_corps:Hide()
        img_nation_corps:Hide()
    end

    local btn_buff_store = wolf.UnitUIMgr:GetUINode(panel_dynasty, "btn_buff_store")
    btn_buff_store:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
       NationMgr.TryToShowBuffView()
    end)

    local btn_store = wolf.UnitUIMgr:GetUINode(panel_dynasty, "btn_store")
    btn_store:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        NationMgr.EnterNationStore()
    end)

    local btn_official = wolf.UnitUIMgr:GetUINode(panel_dynasty, "btn_official")
    btn_official:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        NationMgr.EnterOfficer()
    end)

    local btn_stargazing = wolf.UnitUIMgr:GetUINode(panel_dynasty, "btn_stargazing")
    btn_stargazing:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        NationMgr.ShowDynastyStargazing()
    end)

    local btn_pve = wolf.UnitUIMgr:GetUINode(panel_dynasty, "btn_pve")
    btn_pve:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        NationMgr.ShowPVE()
    end)

    panel_dynasty:Show()
end

return NationMainView