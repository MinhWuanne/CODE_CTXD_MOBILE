local UIPlayerViewer = class("UIPlayerViewer", require "src.app.common.view.UIDialogNew")

function UIPlayerViewer:ctor()
    self.super.ctor(self, DialogType.tishi)
end

function UIPlayerViewer:Start(playerId)
    self.layout = wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/ui_player_viewer.layout")
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout_player_viewer/Panel_player_viewer")

    self.uiPlayerPic = wolf.UnitUIMgr:GetUINode(self.root, "playerPic")
    self.lblPlayerName = wolf.UnitUIMgr:GetUINode(self.root, "playerName")
    self.lblFightPower = wolf.UnitUIMgr:GetUINode(self.root, "fightPower")
    
    self.btnMail = wolf.UnitUIMgr:GetUINode(self.root, "btnMail")
    self.btnShield = wolf.UnitUIMgr:GetUINode(self.root, "btnShield")

    UIbtn.MakeBtn(self.btnMail, "chat_mail", function()
        if nil ~= self.data then
            PageMgr.OpenView("src.app.mail.view.MailWriteView", Common.Pack(self.data["name"]))
        end
    end)
    UIbtn.MakeBtn(self.btnShield, "chat_shield", function()
        ChatMgr.ShieldPlayer(playerId, function()
            MessageInfo.ShowMsgError(string.format(wolf.TranslateMgr:GetInstance():GetText("chat_shield_success"), playerName))
        end)
    end)

    self.boxArmy1 = wolf.UnitUIMgr:GetUINode(self.root, "formation/army1/heros")
    self.boxArmy2 = wolf.UnitUIMgr:GetUINode(self.root, "formation/army2/heros")
    self.boxArmy3 = wolf.UnitUIMgr:GetUINode(self.root, "formation/army3/heros")

    self.boxArmy1:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:_SetHeroItem(1, event)
    end)
    self.boxArmy2:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:_SetHeroItem(2, event)
    end)
    self.boxArmy3:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:_SetHeroItem(3, event)
    end)

    local function Recv(evt_data)
        if self.isOver then return end

        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.data = recv_data.data
            self:_UpdateUI()
        end
    end
    Network.Send_A("player@getLineUp", {["id"] = playerId}, Recv)

    self.super.Start(self, self.root, "player_info_title")
end

function UIPlayerViewer:Over()
    self.super.Over(self)
    self.isOver = true
end

function UIPlayerViewer:_UpdateUI()
    local playerPic = UIicon.CreateItemData()
    playerPic.mode = 1
    playerPic.type = 9
    playerPic.btn = false
    playerPic.pic = self.data["pic"]
    UIicon.SetItem(self.uiPlayerPic, playerPic)

    self.lblPlayerName:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("player_info_name_lv"), self.data["name"], self.data["lv"]))
    self.lblFightPower:SetTextStr(self.data["fightPower"])

    self.boxArmy1:SetItemNum(3)
    self.boxArmy2:SetItemNum(3)
    self.boxArmy3:SetItemNum(3)
end

function UIPlayerViewer:_SetHeroItem(armyId, event)
    local item = event:GetData_object()
    local heroIdx = item:GetIndex()
    local ui = item:GetUIControl()

    ui.uiHeroPic = wolf.UnitUIMgr:GetUINode(ui, "heroPic")
    ui.imgLock = wolf.UnitUIMgr:GetUINode(ui, "lock")

    if  (2 == armyId and false == self.data["army2"]["success"]) or
        (3 == armyId and false == self.data["army3"]["success"])
    then
        ui.imgLock:Show()

        local heroPic = UIicon.CreateItemData()
        heroPic.mode = 1
        heroPic.type = 9
        heroPic.btn = false
        UIicon.SetItem(ui.uiHeroPic, heroPic)
    
    else
        ui.imgLock:Hide()

        local heroInfo = nil
        for _, t in pairs(self.data["armyHeros"]) do
            if t["armyId"] == armyId and t["index"] == heroIdx then
                heroInfo = t
                break
            end
        end
        
        if nil ~= heroInfo then
            local heroPic = UIicon.CreateItemData()
            heroPic.mode = 1
            heroPic.type = 9

            local heroData = Config.GetDataWithId("hero", "id")[tostring(heroInfo["heroId"])]

            local qualitySubLv = Utils.CalcQuality(heroInfo["qualLv"])
            if qualitySubLv > 1 then
                heroPic.name = heroInfo["name"] .. " +" .. qualitySubLv
            else
                heroPic.name = heroInfo["name"]
            end
            heroPic.usename = true

            heroPic.quality = tonumber(heroData["aptitude"])
            heroPic.pic = heroData["pic"]

            heroPic.qualLv = heroInfo["qual"]

            UIicon.SetItem(ui.uiHeroPic, heroPic)

        else
            local heroPic = UIicon.CreateItemData()
            heroPic.mode = 1
            heroPic.type = 9
            heroPic.btn = false
            UIicon.SetItem(ui.uiHeroPic, heroPic)
        end
    end
end

return UIPlayerViewer