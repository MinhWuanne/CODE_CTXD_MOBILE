local NationUpgradeView = class("NationUpgradeView")

--rule
function NationUpgradeView:ctor()
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/nationUpgrade.layout",true)
    local btn_close = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/btn_close")
    btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function (  )
        PageMgr.CloseView()
    end)
    self.box_items = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_nation_info/box_items")
    self.box_items:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowNationItem(event)
    end)
end

function NationUpgradeView:Start(data,cb)
    self.data = data
    local forceid = PlayerData.force
    local img_nation = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/img_nation")
    local pos = img_nation:GetLocalPos()
    img_nation:SetImageInfo("img_force_"..forceid)
    img_nation:SetLocalPos(pos)
    local label_lv = wolf.UnitUIMgr:GetUINode(img_nation, "img_bg/label")
    label_lv:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_upgrade_tip"),tostring(data.level)))

    local panel_nation_info = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_nation_info")
    local label_title = wolf.UnitUIMgr:GetUINode(panel_nation_info, "label_title")
    label_title:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_level_title"),tostring(data.level)))

    local intros = data.intro

    if type(intros) ~= "table" then
        local temp = string.split(intros,";")
        intros = {}
        for i=1,#temp do
            local str = temp[i]
            str = string.split(str,",")
            local intro = {}
            intro.pic = string.gsub(str[1]," ","")
            intro.title = str[2]
            intro.desc = str[3]
            intros[i] = intro
        end
    end
    
    self.data.intro = intros
    self.box_items:SetItemNum(#intros)
    
    local panel_reward = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_nation_reward")
    local reward = nil
    for i=1,#data.reward do
        reward = data.reward[i]
        local item = wolf.UnitUIMgr:GetUINode(panel_reward, "item"..i)
        reward = UIicon.SacrificeRwdData(reward)
        UIicon.SetItem(item, reward)
    end

    self:LayoutRewards(#data.reward)
    wolf.UnitUIMgr:GetInstance():ToTop(self.ui)
    self.cb = cb
end

function NationUpgradeView:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
    if self.cb then
        self.cb()
    end
end


function NationUpgradeView:LayoutRewards( count )
    local panel_reward = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_nation_reward")
    local item = wolf.UnitUIMgr:GetUINode(panel_reward, "item1")
    local interval = 10
    local size = panel_reward:GetSize()
    local items_size =  count *  ( item:GetSize().x + interval ) + interval
    local posX = (size.x - items_size) / 2 + interval
    for i=1,4 do
        item = wolf.UnitUIMgr:GetUINode(panel_reward, "item"..i)
        if i > count then
            item:Hide()
        else
            item:SetLocalPos(cc.p(posX,item:GetLocalPos().y))
            item:Show()
            posX = posX + item:GetSize().x + interval
        end
    end
end

function NationUpgradeView:ShowNationItem( evt )
    local item = evt:GetData_object()
    local idx = item:GetIndex()
    local ui = item:GetUIControl()

    local data = self.data.intro[idx + 1]
    local target_size = cc.p(120,120)
    local label_name = wolf.UnitUIMgr:GetUINode(ui, "label_name")
    label_name:SetTextStr(data.title)
    local label_des = wolf.UnitUIMgr:GetUINode(ui, "label_des")
    label_des:SetTextStr(data.desc)
    local img_icon = wolf.UnitUIMgr:GetUINode(ui, "img_icon")
    img_icon:SetImageInfo(data.pic)
    local scaleX = target_size.x / img_icon:GetSize().x
    local scaleY = target_size.y / img_icon:GetSize().y
    img_icon:SetLocalScale(cc.p(scaleX,scaleY))    
end

return NationUpgradeView