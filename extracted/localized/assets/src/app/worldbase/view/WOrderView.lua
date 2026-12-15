WOrderView = class("WOrderView")
local path = "Data/Art/Layout/world_order_view.layout"

function WOrderView:ctor() 
    --1.rootview
    self.rtview  = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/world_order_view.layout", true)
    wolf.UnitUIMgr:GetInstance():ShowUI(self.rtview)
    --2.UITitle
    UITitle.SetTitle("WOrderMgr", "world_order_view.layout", 0, "title_junling")
    --3.UITab
    self.uitab   = UITab.MakeTabHorDlg(wolf.UnitUIMgr:GetUINode(self.rtview, "rootview/ivbg1"),520,{"world_ui_jlxq"})
    --4.UI
    self.porder  = wolf.UnitUIMgr:GetUINode(self.rtview, "rootview/panel1")
    self.boxlist = wolf.UnitUIMgr:GetUINode(self.rtview, "rootview/boxlist")
    self.lbhint1 = wolf.UnitUIMgr:GetUINode(self.rtview, "rootview/lbhint1")
    self.btnshop = wolf.UnitUIMgr:GetUINode(self.rtview, "rootview/btnshop")
    self.btnshop:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
        WOrderMgr.ShowOrderShop(function( ... )
            self:ShowOrder()
        end)
    end)
    self:ShowOrder()
end

function WOrderView:ShowOrder()
    self.datalist = {}
    local function AdpterItem(uiroot,data)
        local btnlook = wolf.UnitUIMgr:GetUINode(uiroot, "btnSearch") 
        btnlook:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
            UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.NORMAL, data.playerId)
        end)

        local pnplayer = wolf.UnitUIMgr:GetUINode(uiroot, "pnplayer") 
        local lboffice = wolf.UnitUIMgr:GetUINode(uiroot, "lboffice")
        local ivicon   = wolf.UnitUIMgr:GetUINode(pnplayer, "pnrole/clip/icon") 
        local lbname   = wolf.UnitUIMgr:GetUINode(pnplayer, "name") 
        local lblevel  = wolf.UnitUIMgr:GetUINode(pnplayer, "level") 
        local lbonline = wolf.UnitUIMgr:GetUINode(pnplayer, "online") 
        local pnrwd    = wolf.UnitUIMgr:GetUINode(uiroot, "reward") 
        local lbhint    = wolf.UnitUIMgr:GetUINode(uiroot, "lbhint") 
        
        lbhint:SetVisible(#data.tokens == 0)
        UIicon.SetIcon(ivicon, 102, data.pic)
        lbname:SetTextStr(data.playerName)
        lblevel:SetTextStr(data.playerLv..Utils.GetString("world_order_4"))
        lboffice:SetTextStr(data.officialNick)

        local msg      = data.isOnline and "world_order_2" or "world_order_3"
        lbonline:SetTextTemplate(data.isOnline and "new_ts2" or "new_ts4")
        lbonline:SetTextStr(Utils.GetString(msg))

        for i=1,4 do
            local icon = wolf.UnitUIMgr:GetUINode(pnrwd, "icon_"..i.."/reward_1") 
            if i <= #data.tokens then
                local rwd = data.tokens[i]

                local cfg = WTokenMgr.GetTokenById(rwd.tokenId)
                local item = {}
                item.type = 18
                item.id   = rwd.tokenId
                item.num  = rwd.leftNum
                item.pic  = cfg.pic
                item.name = cfg.name
                UIicon.SetItem(icon, UIicon.BoxToken2ItemData(item), nil)
                icon:Show()
            else
                icon:Hide()
            end
        end
    end

    local function UpdateItem(event)
        local item  = event:GetData_object()
        local index = item:GetIndex() + 1
        AdpterItem(item:GetUIControl(),self.datalist[index])
    end

    Network.Send_B("token@getTokens", {}, function(recvdata)
        local result = Network.RecvEvt(recvdata)
        if UserDefine.MsgRecvOK == result.state then
            self.datalist = result.data
            table.sort(self.datalist, function(a, b)
                if a.officialLevel == 0 then
                    a.officialLevel = 100
                end
                if b.officialLevel == 0 then
                    b.officialLevel = 100
                end
                return a.officialLevel < b.officialLevel
            end)
            self.lbhint1:SetVisible(#result.data == 0)
            if self.boxlist ~= nil then
                self.boxlist:SetItemNum(#result.data)
                self.boxlist:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show,UpdateItem)
                self.boxlist:RefreshItem()
            end
        end
    end)
end

function WOrderView:Over()
    if self.rtview then
        self.rtview:ClearChild()
        self.rtview:LeaveParent()
        wolf.UnitUIMgr:GetInstance():RemoveUI(path)
        self.rtview = nil
        self.boxlist = nil
    end
    self.datalist = {}
end



