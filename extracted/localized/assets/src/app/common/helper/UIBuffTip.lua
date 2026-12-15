UIBuffTip = UIBuffTip or {}

UIBuffViewTip = class("UIBuffViewTip")
local path = "Data/Art/Layout/nation_buff_detail.layout"

function UIBuffViewTip:ctor()
    self.rootview = wolf.UnitUIMgr:GetInstance():GetUI(path, true)
    self.btnclose = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/btnclose") 
    self.btnclose:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        UIBuffTip.isshow = false
        self.rootview:PlayHide()
    end)
    self.rootview:AddEventLua(Evt.Evt_Core_UI_Hide_Over, function()
        self:Over()
    end)

    self.lbtitle = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/lbtitle")
    self.lbname1 = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/pnltk/lbname1")
    self.lbdesc1 = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/pnltk/lbdesc1")

    self.ivbg    = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/pnltk/ivbg")
    self.img_buff= wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/pnltk/img_buff")
    self.rootview:Hide()
end

function UIBuffViewTip:Start(buff_data)
    self.rootview:Hide()
    self.rootview:PlayShow()
    print("UIBuffViewTip")
    print(buff_data)
    local tips = Config.GetData("tips")
    local item = nil
    self.data = clone(buff_data)
    for i=1,#tips do
        item = tips[i]
        if tonumber(item.type) == tonumber(buff_data.type) and tonumber(item.item_id) == tonumber(buff_data.id) then
            break
        end
        item = nil
    end
    print(item)
    self.data.name = item.name
    self.data.intro = item.first_intro
    self.data.extra_intro = item.second_intro

    if self.data == nil then return end

    self.lbname1:SetTextStr(self.data.name)
    self.lbdesc1:SetTextStr(self.data.intro)
    self.lbtitle:SetTextStr(self.data.extra_intro)

    self.ivbg:UseShader(ShaderType.to_color, true, "60,28,101,1")
    local hero_title = wolf.UnitUIMgr:GetUINode(self.img_buff, "item_hero_title")
    hero_title:Hide()
    if self.data.buff_type == 1 then
        self.data.id = 10156
    end
    local pic_name = "nation_buff_img_"..self.data.buff_type.."_"..self.data.id
    if self.data.buff_type == 2 then
        pic_name = "nation_buff_img_chenghao"
        self:ShowHeroTitle(buff_data)
    end

    self.img_buff:SetImageInfo(pic_name)
    wolf.UnitUIMgr:GetUINode(self.img_buff, "container_label"):SetIndex(self.data.buff_type - 1)
end

function UIBuffViewTip:ShowHeroTitle( data )
    local hero_title = wolf.UnitUIMgr:GetUINode(self.img_buff, "item_hero_title")

    local img_bg = wolf.UnitUIMgr:GetUINode(hero_title, "img_bg")
    img_bg:SetImageInfo(data.pic)

    local label = wolf.UnitUIMgr:GetUINode(hero_title, "label")
    label:SetTextTemplate(data.intro)
    label:SetTextStr(self.data.name)

    --计算位置
    local size = label:GetSize()
    local pos = label:GetLocalPos()
    pos.x = pos.x + size.x / 2
    pos.y = pos.y + size.y / 2 + 5
    img_bg:SetAnchorPoint(cc.p(0.5,0.5))
    img_bg:SetLocalPos(pos)

    hero_title:Show()
end


function UIBuffViewTip:Over()
    if self.rootview then
        self.rootview:BreakPlay()
        self.rootview:LeaveParent()
        wolf.UnitUIMgr:GetInstance():RemoveUI(path)
        self.rootview = nil
        self.rtlb     = nil
    end
    UIBuffTip.isshow = false
end

function UIBuffTip.Init()
    UIBuffTip.isshow = false
end

function UIBuffTip.Start()
end

function UIBuffTip.Over()
end

function UIBuffTip.Free()
end

function UIBuffTip.ShowBuffTip(buff_data)
    if UIBuffTip.isshow then return end
    UIBuffTip.isshow = true
    if UIBuffTip.view then
        UIBuffTip.view:Over()
        UIBuffTip.view = nil
    end
    UIBuffTip.view = UIBuffViewTip.new()
    UIBuffTip.view:Start(buff_data)
end
