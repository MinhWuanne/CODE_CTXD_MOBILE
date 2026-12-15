local CongratulateListView = class("CongratulateListView")

function CongratulateListView:ctor()
    self.list = {}
    self.requestID = nil
    --
    self.ui = wolf.UnitUIMgr:CreateUITemplate("panel_congratulate_list", true)
    --
    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetBoxItem(evt)
    end)
    --
    self.ui:Hide()
end

function CongratulateListView:Start()
    local function RefreshUI(list)
        if not list then
            print("--- server error ---")
        else
            self.list = list
            self.box:SetItemNum(#self.list)
            self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_Congratulate_List, RefreshUI)
    --
    TouchEffect.AddTouchFunc(Touch.press, "CongratulateListView", function (x, y)
        self:OnTouchPress(x, y)
    end)
end

function CongratulateListView:Over()
    self.list = {}
    self.ui:Hide()
    TouchEffect.RemoveTouchFunc(Touch.press, "CongratulateListView")
    DoEvent.RemoveEvent(Evt.Evt_Congratulate_List, self.requestID)
end

function CongratulateListView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local icon = wolf.UnitUIMgr:GetUINode(ui, "icon")
    local red = wolf.UnitUIMgr:GetUINode(ui, "red")
    local lbl_name = wolf.UnitUIMgr:GetUINode(ui, "lbl_name")

    local data = self.list[index]
    lbl_name:SetTextStr(data.playerName)
    red:SetVisible(not data.isReceived or not data.isDoBless)
    UIicon.SetItem(icon, UIicon.PlayerInfoHeroData(data), function()
        if data.isDoBless then
            CongratulateMgr.ShowCongratulateList(false)
            PageMgr.OpenMgr("CongratulateMgr", Common.Pack(data.vid))
        else
            CongratulateMgr.DoBless(data.vid, function()
                CongratulateMgr.ShowCongratulateList(false)
                PageMgr.OpenMgr("CongratulateMgr", Common.Pack(data.vid))
            end)
        end
    end)
end

function CongratulateListView:OnTouchPress(x, y)
    if self.ui:IsVisible() then
        local rect_more = self.ui:GetAABBRect()
        if  (x >= rect_more.x and x <= (rect_more.x + rect_more.w) and y >= rect_more.y and y <= (rect_more.y + rect_more.h)) then
            -- do nothing.
        else
            self:Over()
        end
    end
end

--
function CongratulateListView:GetUI()
    return self.ui
end

function CongratulateListView:SetParent(parent)
    parent:AddChild(self.ui)
end

function CongratulateListView:SetPos(x, y)
    self.ui:SetLocalPos(cc.p(x, y))
end

function CongratulateListView:GetSize()
    return self.ui:GetSize()
end

return CongratulateListView