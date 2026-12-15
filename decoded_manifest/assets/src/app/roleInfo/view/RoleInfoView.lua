local RoleInfoView =  class("RoleInfoView")


function RoleInfoView:ctor()
end

function RoleInfoView:Start()
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/role_info.layout", true)
    -- self.ui:Hide()
    wolf.UnitUIMgr:GetInstance():HideUI(self.ui)
    self.layout_blacklist = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_blacklist")
    local close = wolf.UnitUIMgr:GetUINode(self.layout_blacklist, "Panel_md_blacklist/close")
    close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:HideBlacklist()
    end)

    self.layout_nk = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_md_nk")
    close = wolf.UnitUIMgr:GetUINode(self.layout_nk, "Panel_md_nk/close")
    close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:HideNickname()
    end)

    local EditBox_input = wolf.UnitUIMgr:GetUINode(self.layout_nk, "Panel_md_nk/Panel_editBox/EditBox_input")
    EditBox_input:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function (  )
        RoleInfoMgr.nickName = EditBox_input:GetText()
    end)

    local function ChangeName(  )
        RoleInfoMgr.nickName = EditBox_input:GetText()
        if not ProductLine.UseJPSixWaves then
            RoleInfoMgr.TryToChangeNickName()
            return
        end
        local tipStr = Utils.GenerateHtmlStr({"role_info_nickname_only","new_common",24})
        PageMgr.OpenView("src.app.common.view.UIDialogBox", 
        Common.Pack("addiction_tips", tipStr, nil--[[txt2]], "addiction_know", RoleInfoMgr.TryToChangeNickName,"network_btn_cancel",function ( ... )
            -- body
        end))
    end

    local btn_ok = wolf.UnitUIMgr:GetUINode(self.layout_nk, "Panel_md_nk/btn_ok")
    btn_ok:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,ChangeName)
    wolf.UnitUIMgr:GetUINode(self.layout_nk, "Panel_md_nk/lbl_name_tip"):SetVisible(ProductLine.UseNation == "Japan")
    wolf.UnitUIMgr:GetUINode(self.layout_nk, "Panel_md_nk/lbl_name_tip"):SetVisible(false)

    local btn_random = wolf.UnitUIMgr:GetUINode(self.layout_nk, "Panel_md_nk/btn_random")
    UIbtn.MakeBtn(btn_random,"role_random_name",function (  )
        RoleInfoMgr.TryToGetRandomName(function ( name )
            RoleInfoMgr.nickName = name
            EditBox_input:SetText(name)
        end)
    end)

    local Label_info = wolf.UnitUIMgr:GetUINode(self.layout_nk, "Panel_md_nk/Label_info")
    if ProductLine.useEfun then
        Label_info:SetTextStr("role_info_nickname_only_mulity")
    end

    --头像界面
    self.layout_headview = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_headview")

    self.bug = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bug")

    close = wolf.UnitUIMgr:GetUINode(self.bug, "Panel_bug/close")
    close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:HideBug()
    end)

    local reports = nil
    local edit = wolf.UnitUIMgr:GetUINode(self.bug, "Panel_bug/edit")
    edit:AddEventLua(Evt.Evt_Core_UI_EditBox_Edit_End,function ()
        reports = edit:GetText()
    end)

    local btn_send = wolf.UnitUIMgr:GetUINode(self.bug, "Panel_bug/btn_send")
    btn_send:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        RoleInfoMgr.TryToReportBug(reports)
        edit:SetText("")
    end)

    self.layout_blacklist:Hide()
    self.layout_nk:Hide()
    self.layout_headview:Hide()
    self.bug:Hide()

    -- local btn_gm = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_main/Panel_main/ui_btn_lb")
    -- local function GmSystem()
    --     GmMgr.ShowGmSys()
    -- end
    -- UIbtn.MakeBtnLarge(btn_gm, 2, "GM", GmSystem)

    -- local closeButton = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_main/Panel_main/PushButton_close")
    -- local function Close()
    --     self.Hide()
    -- end
    -- closeButton:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Close)

    local tab = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_main/Panel_content/Panel_tab/Tab")
    local function ChangeTab(event)
        local index = event:GetData_int()
        if self.tab_index == index then
            self.tab_index = index
            RoleInfoMgr.SwitchViewByType(index)
            self:TabChange()
        else
            self.tab_index = index
            RoleInfoMgr.SwitchViewByType(index)
            self:TabChange()
        end

    end
    tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, ChangeTab)
    self.tab = tab

    local img_red = wolf.UnitUIMgr:GetUINode(self.tab, "3/img_red")
    MainUI.ShowCodeRed(img_red,"tab")
end

function RoleInfoView:Over()
    DownloadMgr.DeleteAllDownload("RoleInfoView")
    -- if self.layout_main then
    --     self:HideMainLayout()
    -- end
    local img_red = wolf.UnitUIMgr:GetUINode(self.tab, "3/img_red")
    MainUI.RemoveCodeRedNode("tab")
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
    self.ui = nil
end

function RoleInfoView:Show()
    -- self.CreateUI()
    -- print("RoleInfoView:Show@@@@@@@@@@@@@@@@@@@@@@@@@@@@@")

    local ishave,view = PageMgr.IsViewOpened("RoleInfoMainView")

    if ishave and not RoleInfoMgr.isJump then
        wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
            self.tab:InitTab(0)
            wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
        end, 0.4, true)
        return
    elseif RoleInfoMgr.isJump then
        local timer = nil
        timer = wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
            RoleInfoMgr.isJump = false
            PageMgr.OpenView("src.app.roleInfo.view.RoleInfoMainView", nil,{self.ui,self})
            self.tab:InitTab(0)
            wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
        end, 0.2, true)
        return
    end

    RoleInfoMgr.isJump = false
    PageMgr.OpenView("src.app.roleInfo.view.RoleInfoMainView", nil,{self.ui,self})
    self.tab:InitTab(0)
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
end

function RoleInfoView:Hide()
    self.ui:Hide()
end

function RoleInfoView:TabChange()
    print("TabChange")
    local tab = self.tab
    local tabItem = nil
    for i= 0, 3 do
        tabItem = tab:GetTabControl(i)
        local label = wolf.UnitUIMgr:GetUINode(tabItem, "label")
        
        if i == self.tab_index then
            label:SetTextTemplate("new_yeqian2")
        else
            label:SetTextTemplate("new_yeqian1")
        end
    end
    --
    if ProductLine.UseCostLimit == true then
        tab:GetTabControl(3):Show()
    else
        tab:GetTabControl(3):Hide()
    end
    --
    if 0 == self.tab_index then
        self.layout_main:ShowInfo()
    elseif 1 == self.tab_index then
        self.layout_main:ShowPush()
    elseif 2 == self.tab_index then
        self.layout_main:ShowSystem()
    elseif 3 == self.tab_index then
        self.layout_main:ShowTipsSetting()
    else
        -- do nothing.
    end
end

function RoleInfoView:HideMainLayout(  )
    PageMgr.CloseView()
    self.layout_main = nil
    print("RoleInfoView:HideMainLayout")
end

function RoleInfoView:ShowMainLayout( )
    if self.layout_main then
        return
    end

    if self.tab_index == 0 then
        RoleInfoMgr.LoadPlayInfo()
        return
    end

    PageMgr.OpenView("src.app.roleInfo.view.RoleInfoMainView", nil,{self.ui,self})
    self.tab:InitTab(self.tab_index)
    self:TabChange()
end

function RoleInfoView:ShowAddiction( )
    self.isChange = true
    self:HideMainLayout()
    wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
        PageMgr.OpenMgr("AddictionMgr")
    end, 0.25, true)
    
end

function RoleInfoView:HideAddiction( )
    self.isChange = false
    self.layout_blacklist:Hide()
    self:ShowMainLayout()
end

function RoleInfoView:HideBlacklist()
    self.isChange = false
    self.layout_blacklist:Hide()
    self:ShowMainLayout()
end

function RoleInfoView:ShowBlacklist(datas)
    self.isChange = true
    self:HideMainLayout()
    self.layout_blacklist:Show()

    local box_blacklist = wolf.UnitUIMgr:GetUINode(self.layout_blacklist, "Panel_md_blacklist/img_box_bg/box_blacklist")

    local function ItemShow( evt )
        local item = evt:GetData_object()
        local idx = item:GetIndex()
        local ui = item:GetUIControl()

        local data = datas[idx + 1]
        local playerId = data.playerId
        local playerLv = data.playerLv
        local playerPic = data.playerPic
        local playerName = data.playerName
        local forceId = data.forceId

        local name = wolf.UnitUIMgr:GetUINode(ui, "name")
        name:SetTextStr(playerName)

        local label_lv_value = wolf.UnitUIMgr:GetUINode(ui, "label_lv_value")
        label_lv_value:SetTextStr(tostring(playerLv))

        local btn_clear = wolf.UnitUIMgr:GetUINode(ui, "btn_clear")
        UIbtn.MakeBtn(btn_clear,"role_black_list_remove",function (  )
            RoleInfoMgr.DeleteMemberInBlackList( playerId,idx + 1 )
        end)

        local nation = wolf.UnitUIMgr:GetUINode(ui, "nation")
        local image_name = nil

        if SanNation.WEI == forceId then
            image_name = "common_zhenying_wei"
        elseif SanNation.SHU == forceId then
            image_name = "common_zhenying_shu"
        elseif SanNation.WU == forceId then
            image_name = "common_zhenying_wu"
        elseif SanNation.OTHER == forceId then
            image_name = nil
        else
            image_name = nil
        end

        if image_name then
            nation:SetImageInfo(image_name)
        end

        local hero = wolf.UnitUIMgr:GetUINode(ui, "hero")
        UIicon.SetItem(hero, UIicon.RolePics({pic = playerPic}))
    end

    box_blacklist:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        ItemShow(event)
    end)

    box_blacklist:SetItemNum(#datas)

    local btn_ok = wolf.UnitUIMgr:GetUINode(self.layout_blacklist, "Panel_md_blacklist/btn_ok")
    UIbtn.MakeBtn(btn_ok,"san_slg_common_ok",function (  )
        self:HideBlacklist()
    end)

end

function RoleInfoView:ShowNickname()
    self.isChange = true
    self:HideMainLayout()
    self.layout_nk:Show()
end

function RoleInfoView:HideNickname()
    self.isChange = false
    self.layout_nk:Hide()
    self:ShowMainLayout()
end

function RoleInfoView:ShowBug(  )
    self.isChange = true
    self.bug:Show()
    self:HideMainLayout()
end

function RoleInfoView:HideBug(  )
    self.isChange = false
    self.bug:Hide()
    self:ShowMainLayout()
end

function RoleInfoView:AddBugMessage( bugStr )
    print("AddBugMessage")
    print(bugStr)
    local Page_messages = wolf.UnitUIMgr:GetUINode( self.bug, "Panel_bug/img_bg/Page_messages")
    local node = wolf.UnitUIMgr:CreateUITemplate("Panel_message_mine")
    local width = 500
    local VERTICAL_SPACE = 15
    wolf.UnitUIMgr:GetUINode(node, "Image_bubble"):Hide()
    wolf.UnitUIMgr:GetUINode(node, "Image_bubble_voice"):Hide()

    local bubble = nil
    bubble = wolf.UnitUIMgr:GetUINode(node, "Image_bubble")
    local richStr = Utils.GenerateHtmlStr(
        {bugStr, "ui_content", 23}
        )
    local rich_text = UIHelper.CreateRichText(richStr, width)
    local rich_text_size = rich_text:GetSize()
    UIHelper.SetUISize(bubble, rich_text_size.x + 10 + 29, rich_text_size.y + 10 + 10)
    rich_text:SetLocalPos(cc.p(10, 10))
    bubble:AddChild(rich_text)
    bubble:Show()
    local l_space = 555 - bubble:GetRect().w
    if l_space < 0 then l_space = 0 end
    bubble:SetLocalPos(cc.p(47 + l_space, -40 - bubble:GetRect().h))

    local node_height = - bubble:GetLocalPos().y

    node_height = node_height + VERTICAL_SPACE
    UIHelper.SetUISize(node, nil, node_height)

    local child_count = node:GetChildNum()
    local child = nil
    for i = 0, child_count - 1 do
        child = node:GetChildAt(i)
        child:SetLocalPos(cc.p(child:GetLocalPos().x, child:GetLocalPos().y + node_height))
    end
    local btn_avatar = wolf.UnitUIMgr:GetUINode(node, "Btn_avatar")
    local pos = btn_avatar:GetLocalPos()
    btn_avatar:SetLocalPos(cc.p(pos.x + 120,pos.y))
    local image_avatar = wolf.UnitUIMgr:GetUINode(node, "Btn_avatar/RulesClip_mask/Image_avatar")
    -- image_avatar:Hide()
    local label_name = wolf.UnitUIMgr:GetUINode(node, "Label_name")
    local label_timestamp = wolf.UnitUIMgr:GetUINode(node, "Label_timestamp")

    label_name:SetTextStr("  ")

    local scroll_flag =  Page_messages:IsOnTail()
    Page_messages:AddPage(node)
    if scroll_flag then
        Page_messages:SetCurScroll(Page_messages:GetScrollLength(), true)
    end
end

return RoleInfoView
