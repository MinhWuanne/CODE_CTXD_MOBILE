local UIItemAccess = class("UIItemAccess", require "src.app.common.view.UIDialogNew")

function UIItemAccess:ctor()
    self.super.ctor(self, DialogType.tishi)
end

function UIItemAccess:Start(type, itemData, techPointNeeded, jumpCallback)
    self.type = type

    if ItemAccessType.item == self.type then
        self.itemData = itemData
    elseif ItemAccessType.tech_point == self.type then
        self.techPointNeeded = techPointNeeded
    end

    self.jumpCallback = jumpCallback

    self.layout = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/item_access_2.layout")
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_item_access/Panel_item_access")

    self.panel_reset_tips = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_item_access/panel_access_tips")

    self.containerInfo = wolf.UnitUIMgr:GetUINode(self.root, "Container_info")

    local title
    if ItemAccessType.item == self.type then
        title = "item_access_title_item"
        self.containerInfo.pnlItemInfo = wolf.UnitUIMgr:GetUINode(self.containerInfo, "Panel_item_info")
        self.containerInfo.pnlItemInfo.lblName = wolf.UnitUIMgr:GetUINode(self.containerInfo.pnlItemInfo, "Label_name")
        self.containerInfo.pnlItemInfo.lblStock = wolf.UnitUIMgr:GetUINode(self.containerInfo.pnlItemInfo, "Label_stock")
        self.containerInfo.pnlItemInfo.uiItem = wolf.UnitUIMgr:GetUINode(self.containerInfo.pnlItemInfo, "UI_item")
        self.containerInfo:SetIndex(0)

        self.containerInfo.pnlItemInfo.pnlGM = wolf.UnitUIMgr:GetUINode(self.containerInfo.pnlItemInfo, "Panel_GM")
        if ConstantConfig.enableGM then
            self.containerInfo.pnlItemInfo.pnlGM:Show()
            self.containerInfo.pnlItemInfo.pnlGM.inputNum = wolf.UnitUIMgr:GetUINode(self.containerInfo.pnlItemInfo.pnlGM, "EditBox_num")
            self.containerInfo.pnlItemInfo.pnlGM.btnAccess = wolf.UnitUIMgr:GetUINode(self.containerInfo.pnlItemInfo.pnlGM, "Btn_access")
            UIbtn.MakeBtn(self.containerInfo.pnlItemInfo.pnlGM.btnAccess, "GM", function()

                local params = nil
                if self.itemData.id == 0 or self.itemData.id == nil then
                    params = "itemTypeWT " .. self.itemData.type
                else
                    params = "itemWT " .. self.itemData.id
                end

                Network.Send_A("gmCommand", {command = params .. "," .. self.containerInfo.pnlItemInfo.pnlGM.inputNum:GetText()}, function()
                    Network.Send_A("item@getItemAccess", {["type"] = self.itemData.type, ["itemId"] = self.itemData.id}, function(evt_data)
                        local recv_data = Network.RecvEvt(evt_data)
                        self.accessData.stock = recv_data.data.item.num
                        self.accessData.accesses = recv_data.data.accessList
                        self:_UpdateUI()
                    end)
                end)
            end)
        end
    elseif ItemAccessType.tech_point == self.type then
        title = "item_access_title_tech_point"
        self.containerInfo.pnlTechPointInfo = wolf.UnitUIMgr:GetUINode(self.containerInfo, "Panel_tech_point_info")
        self.containerInfo.pnlTechPointInfo.lblStock = wolf.UnitUIMgr:GetUINode(self.containerInfo.pnlTechPointInfo, "Label_stock")
        self.containerInfo:SetIndex(1)
    elseif ItemAccessType.lv == self.type then
        title = "item_access_title_lv"
        self.containerInfo.pnlLvInfo = wolf.UnitUIMgr:GetUINode(self.containerInfo, "Panel_lv_info")
        self.containerInfo.pnlLvInfo.uiPlayerPic = wolf.UnitUIMgr:GetUINode(self.containerInfo.pnlLvInfo, "UI_player_pic")
        self.containerInfo.pnlLvInfo.lblPlayerName = wolf.UnitUIMgr:GetUINode(self.containerInfo.pnlLvInfo, "Label_name")
        self.containerInfo.pnlLvInfo.lblPlayerLv = wolf.UnitUIMgr:GetUINode(self.containerInfo.pnlLvInfo, "Label_lv")
        self.containerInfo.pnlLvInfo.lblExp = wolf.UnitUIMgr:GetUINode(self.containerInfo.pnlLvInfo, "exp_bar/value")
        self.containerInfo.pnlLvInfo.progressExp = wolf.UnitUIMgr:GetUINode(self.containerInfo.pnlLvInfo, "exp_bar/progress")
        self.containerInfo:SetIndex(2)
    elseif ItemAccessType.power == self.type then
        title = "item_access_title_power"
        self.containerInfo:SetIndex(3)
    end

    self.boxAccesses = wolf.UnitUIMgr:GetUINode(self.root, "Box_accesses")
    self.boxAccesses:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:_SetAccessItem(event) end)

    self.super.Start(self, self.root, title, true, true, false)

    if ItemAccessType.item == self.type then
        self.containerInfo.pnlItemInfo.lblName:SetTextStr(self.itemData.name)
        self.containerInfo.pnlItemInfo.lblName:SetTextTemplate("new_" .. Utils.GetQuality(self.itemData.quality))

        self.itemData.usename = false
        local num  = self.itemData.num
        local need = self.itemData.need
        self.itemData.num = -1
        self.itemData.need = -1
        UIicon.SetItem(self.containerInfo.pnlItemInfo.uiItem, self.itemData)
        self.itemData.num = num
        self.itemData.need = need
    
    elseif ItemAccessType.tech_point == self.type then
    
    elseif ItemAccessType.lv == self.type then
        self.containerInfo.pnlLvInfo.lblPlayerName:SetTextStr(PlayerData.name)
        self.containerInfo.pnlLvInfo.lblPlayerLv:SetTextStr(PlayerData.player_lv)

        local playerItemData = UIicon.CreateItemData()
        playerItemData.mode = 1
        playerItemData.type = 9
        playerItemData.pic = PlayerData.playerPic
        UIicon.SetItem(self.containerInfo.pnlLvInfo.uiPlayerPic, playerItemData)
        DownloadMgr.AddDownloadPic("UIItemAccess", PlayerData.playerPic, self.containerInfo.pnlLvInfo.uiPlayerPic, 1)

    elseif ItemAccessType.power == self.type then
    end

    if ItemAccessType.item == self.type then
        local function Recv(evt_data)
            if self.isOver then return end

            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.accessData = {}
                self.accessData.stock = recv_data.data.item.num
                self.accessData.accesses = recv_data.data.accessList
                self:_UpdateUI()
            end
        end
        Network.Send_A("item@getItemAccess", {["type"] = self.itemData.type, ["itemId"] = self.itemData.id}, Recv)
    
    elseif ItemAccessType.tech_point == self.type then
        local function Recv(evt_data)
            if self.isOver then return end

            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.accessData = {}
                self.accessData.stock = recv_data.data.item.num
                self.accessData.accesses = recv_data.data.accessList
                self:_UpdateUI()
            end
        end
        Network.Send_A("item@getItemAccess", {["type"] = 19, ["itemId"] = 0}, Recv)
    
    elseif ItemAccessType.lv == self.type then
        local function Recv(evt_data)
            if self.isOver then return end

            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.accessData = {}
                self.accessData.playerExp = recv_data.data.playerExp
                self.accessData.playerExpNextLv = recv_data.data.nextLvNeedExp
                self.accessData.accesses = recv_data.data.accessList
                self:_UpdateUI()
            end
        end
        Network.Send_A("player@getUpLvWays", {}, Recv)
    
    elseif ItemAccessType.power == self.type then
    end
end

function UIItemAccess:Over()
    DownloadMgr.DeleteAllDownload("UIItemAccess")

    self.super.Over(self)
    self.isOver = true
end

function UIItemAccess:OnHideOver()
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUIMult(self.layout)
end

function UIItemAccess:_UpdateUI()
    if ItemAccessType.item == self.type then
        if self.itemData.need > 0 then
            self.containerInfo.pnlItemInfo.lblStock:SetTextStr(self.accessData.stock .. "/" .. self.itemData.need)
        else
            self.containerInfo.pnlItemInfo.lblStock:SetTextStr(tostring(self.accessData.stock))
        end
    elseif ItemAccessType.tech_point == self.type then
        self.containerInfo.pnlTechPointInfo.lblStock:SetTextStr(self.accessData.stock .. "/" .. self.techPointNeeded)
    elseif ItemAccessType.lv == self.type then
        self.containerInfo.pnlLvInfo.progressExp:SetMaxNum(self.accessData.playerExpNextLv)
        self.containerInfo.pnlLvInfo.progressExp:SetCurNum(0, true)
        self.containerInfo.pnlLvInfo.progressExp:SetCurNum(self.accessData.playerExp, false)
        self.containerInfo.pnlLvInfo.lblExp:SetTextStr(self.accessData.playerExp .. "/" .. self.accessData.playerExpNextLv)
    elseif ItemAccessType.power == self.type then
    end

    self.boxAccesses:SetItemNum(#self.accessData.accesses)
    if self._showOverDone then
        GuideMgr.CheckShow()
    end
end

function UIItemAccess:_SetAccessItem(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    local accessData = self.accessData.accesses[index + 1]

    local param = string.split(string.split(accessData["accessTips"], ";")[1], ",")
    local dest = param[1]

    local lblText = wolf.UnitUIMgr:GetUINode(ui, "label_text")
    
    local strDestName = ""
    if "ChapterMgr" == dest then
        if 1 == tonumber(param[2]) then
            strDestName = "item_access_ChapterMgr_1"
        elseif 2 == tonumber(param[2]) then
            strDestName = "item_access_ChapterMgr_2"
        end
    else
        strDestName = "item_access_" .. dest
    end

    local destIntroFontTemplate
    if accessData["opened"] then
        destIntroFontTemplate = "new_common"
    else
        destIntroFontTemplate = "new_red"
    end

    lblText:SetTextStr(Utils.GenerateHtmlStr(
        {wolf.TranslateMgr:GetInstance():GetText(strDestName) .. " :  ", "new_common", 24}, {accessData["intro"], destIntroFontTemplate, 24}))

    local containerState = wolf.UnitUIMgr:GetUINode(ui, "container_state")
    if accessData["opened"] then
        containerState:SetIndex(0)

        containerState.btn = wolf.UnitUIMgr:GetUINode(containerState, "btn_jump")
        if accessData["accessTips"] then
            containerState.btn:Show()
            UIbtn.MakeBtn(containerState.btn, "item_access_jump", function()
                local tipsdata = accessData["accessTips"]
                self:CanAccessJump(tipsdata, function (jumpStr)
                    PageMgr.CloseView()
                    if nil ~= self.jumpCallback then
                        self.jumpCallback()
                        self.jumpCallback = nil
                    end

                    if jumpStr then
                        JumpMgr.Jump(jumpStr)
                    else
                        JumpMgr.Jump(tipsdata)
                    end
                end)
            end)
        else
            containerState.btn:Hide()
        end

        if strDestName == "item_access_ChapterMgr_2" then
            self.guidebtn = wolf.UnitUIMgr:GetUINode(containerState.btn, "btn")
        end
    else
        containerState:SetIndex(1)

        containerState.lblOpenCondition = wolf.UnitUIMgr:GetUINode(containerState, "Panel_not_open/label")
        if accessData["notOpenedReason"] then
            containerState.lblOpenCondition:SetTextStr(accessData["notOpenedReason"])
        else
            containerState.lblOpenCondition:SetTextStr("item_access_no_open")
        end
    end

    local images_bg = wolf.UnitUIMgr:GetUINode(ui, "Images_bg")
end

function UIItemAccess:ShowOver()
    self._showOverDone = true
    if self.accessData ~= nil then
        GuideMgr.CheckShow()
    end
end


function UIItemAccess:GetZhuXianBtn()
    return self.guidebtn
end

function UIItemAccess:CanAccessJump(jumpStr, callback)
    local jumpStr = JumpMgr.GetAccessString( jumpStr )
    local jumpWithLv = string.split(jumpStr, ";")
    local array = string.split(jumpWithLv[1], ",")
    if array[1] == "EquipmentReplicaMgr" then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                if recv_data.data.status == 0 then
                    if callback then
                        callback()
                    end
                elseif recv_data.data.status == 1 then
                    MessageInfo.ShowMsgError("T_COLISUM_BEYOND_MAX_CHALLENGE_TIME")
                elseif recv_data.data.status == 2 then
                    PageMgr.OpenView("src.app.common.view.UIDialogNew", Common.Pack(self.panel_reset_tips, "message_box_title", true, true),{DialogType.tishi})
                    PageMgr.GetCurPage():SetBtn(nil, function ( ... )
                        PageMgr.CloseView()
                        if callback then
                            callback(array[1])
                        end
                    end)
                end
            end
        end

        local cId = tonumber(array[2])
        Network.Send_A_2("tumulus@canFight", {id = cId}, Recv)
    elseif array[1] == "ArenaMgr" then
        local arenaType = tonumber(array[2])
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                if recv_data.data.isOpen then
                    if callback then
                        callback()
                    end
                else
                    MessageInfo.ShowMsgError("item_access_ArenaMgr_tips_"..arenaType)
                end
            end
        end

        local interface = ""
        if arenaType == 1 then
            --本服擂台
            interface = "arenaState"
        elseif arenaType == 2 then
            --跨服擂台
            interface = "cross@arenaState"
        end
        Network.Send_A_2(interface, {}, Recv)
    else
        if callback then
            callback()
        end
    end
end

return UIItemAccess