local NationPreviewView = class("NationPreviewView",require("src.app.common.view.UIDialogNew"))

NationPreviewView.Constant = 
{
    MaxRule = 7, --规则的条数
    RuleContentPageWidth = 970,
    RuleContentSize = 24,
}

--rule
function NationPreviewView:ctor()
    self.root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/nation_tip.layout")
    self.super.ctor(self, DialogType.tishi)
    self.last_nation_idx = NationMgr.view.lv
    print("NationPreviewView:ctor")
    print(NationMgr.view.lv)
    self.rule = wolf.UnitUIMgr:GetUINode(self.root, "Layout_tip/panel_tip")
    self.rule:Show()
    self.box_items = wolf.UnitUIMgr:GetUINode(self.rule, "img_bg/box_items")
    self.box_items:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowNationItem(event)
    end)
end

function NationPreviewView:Start(datas)
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("nation_preview_title")

    local label_lv = wolf.UnitUIMgr:GetUINode(self.rule, "label_lv")
    label_lv:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_level_tip"),tostring(datas._level)))
    self.lv = datas._level
    local progressBar_self_exp = wolf.UnitUIMgr:GetUINode(self.rule, "panel_exp/pro_exp")
    progressBar_self_exp:SetMaxNum(datas._max)
    progressBar_self_exp:SetCurNum(datas._cur , true)

    local label = wolf.UnitUIMgr:GetUINode(progressBar_self_exp, "label")
    label:SetTextStr(datas._cur.."/"..datas._max)

    self:SwitchPrivilege()

end

function NationPreviewView:Over()
    self.rule:Hide()

    self.super.Over(self)
end

function NationPreviewView:OnHideOver(  )
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.root)
end

function NationPreviewView:SwitchPrivilege( idx )
    idx = idx or self.last_nation_idx
    local datas = NationMgr.GetNationIntros()
    local data = datas[idx]
    self.data = data
    self:ShowPrivilege(data)
    local left_btn = wolf.UnitUIMgr:GetUINode(self.rule, "panel_left_btn/btn")
    left_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:SwitchPrivilege(idx - 1)
    end)
    left_btn:Show()
    local right_btn = wolf.UnitUIMgr:GetUINode(self.rule, "panel_right_btn/btn")
    right_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:SwitchPrivilege(idx + 1)
    end)
    right_btn:Show()

    if idx - 1 < 1 then
        left_btn:Hide()
    end

    if idx + 1 > #datas then
        right_btn:Hide()
    end
    self.last_vip_idx = idx
end

local function GetNationBoxImgName( f_id )
    print("GetNationBoxImgName")
    print(f_id)
    local img_name = ""
    -- 1.魏;2.蜀;3.吴;4.群
    if f_id == 1 then
        img_name = "common_tuzhang_bg3"
    elseif f_id == 2 then 
        img_name = "common_tuzhang_bg2"
    elseif f_id == 3 then
        img_name = "common_tuzhang_bg1"
    else
        img_name = "common_tuzhang_bg3"
    end
    print(img_name)
    return img_name
end

--rule
function NationPreviewView:ShowPrivilege(data)
    local img_bg = wolf.UnitUIMgr:GetUINode(self.rule, "img_bg")
    local label_lv = wolf.UnitUIMgr:GetUINode(img_bg, "label_lv")
    label_lv:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("nation_level_tip"),tostring(data.level)))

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

    local panel_reward = wolf.UnitUIMgr:GetUINode(img_bg, "panel_reward")
    local reward = nil
    local item = nil
    for i=1,#data.reward do
        reward = data.reward[i]
        item = wolf.UnitUIMgr:GetUINode(panel_reward, "item"..i)
        reward = UIicon.SacrificeRwdData(reward)
        UIicon.SetItem(item, reward)
    end

    self:LayoutRewards(#data.reward,panel_reward)

    local img_has = wolf.UnitUIMgr:GetUINode(img_bg, "panel_reward/img_has")
    if self.lv >= data.level then
        img_has:Show()
    else
        img_has:Hide()
    end
    local label_des_title = wolf.UnitUIMgr:GetUINode(img_bg, "label_des_title")
    label_des_title:Show()
    if #data.reward < 1 then
        label_des_title:Hide()
        img_has:Hide()
    end

    local panel_frist_reward = wolf.UnitUIMgr:GetUINode(img_bg, "panel_frist_reward")
    --local reward = nil
    --local item = nil
    for i=1,#data.firstRewards do
        reward = data.firstRewards[i]
        item = wolf.UnitUIMgr:GetUINode(panel_frist_reward, "item"..i)
        reward = UIicon.SacrificeRwdData(reward)
        UIicon.SetItem(item, reward)
    end

    self:LayoutRewards(#data.firstRewards,panel_frist_reward)

    local img_nation = wolf.UnitUIMgr:GetUINode(img_bg, "panel_frist_reward/img_nation")
    local label_frist_des_title = wolf.UnitUIMgr:GetUINode(img_bg, "label_frist_des_title")
    label_frist_des_title:Show()
    if  data.receivedNation ~= 0 then
        local img = wolf.UnitUIMgr:GetUINode(img_nation, "img")
        img:SetImageInfo(GetNationBoxImgName(data.receivedNation))--"icon_guojia_"..Utils.GetForceName(data.receivedNation).."guo"
        local label = wolf.UnitUIMgr:GetUINode(img_nation, "label")
        label:SetTextStr(Utils.GetNationName_2(data.receivedNation))
        label:SetTextTemplate(Utils.GetForceFontTemplate(data.receivedNation))
        img_nation:Show()
    else
        img_nation:Hide()
    end

    if #data.reward < 1 then
        label_frist_des_title:Hide()
        img_nation:Hide()
    end
end

function NationPreviewView:ShowNationItem( evt )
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

function NationPreviewView:LayoutRewards( count , panel )
    local interval = 10
    local posX = interval
    for i=1,4 do
        local item = wolf.UnitUIMgr:GetUINode(panel, "item"..i)
        if i > count then
            item:Hide()
        else
            item:SetLocalPos(cc.p(posX,item:GetLocalPos().y))
            item:Show()
            posX = posX + item:GetSize().x + interval
        end
    end

end


return NationPreviewView