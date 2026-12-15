local ArenaCelebrateView = class("ArenaCelebrateView")

function ArenaCelebrateView:ctor(ui)
    self.ui = ui

    self.sixteenList = nil
    self.requestID = nil

    self.page      = wolf.UnitUIMgr:GetUINode(self.ui, "page")
    self.btn_left  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
    self.btn_right = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
    UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.page, 260)
end

function ArenaCelebrateView:Start()
    local function RefreshUI(list)
        if not list then
            print("--- server error ---")
        else
            self.sixteenList = list
            self:UpdateUI()
            self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_Cross_Arena_Sixteen, RefreshUI)
    --
    UITitle.SetTitle("ArenaCelebrateMgr", "arenaCelebrate.layout", 0, "title_arenaCelebrate",nil,{"diamond","celeration","banquet"})
end

function ArenaCelebrateView:Intent()
    self.page:ClearPage()
    ArenaCelebrateMgr.sixteenCtrl:ResetInfo()
    local function RefreshUI(list)
        if not list then
            print("--- server error ---")
        else
            self.sixteenList = list
            self:UpdateUI()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_Cross_Arena_Sixteen, RefreshUI)
    UITitle.SetTitle("ArenaCelebrateMgr", "arenaCelebrate.layout", 0, "title_arenaCelebrate",nil,{"diamond","celeration","banquet"})
end

function ArenaCelebrateView:Over()
    self.ui:Hide()
    DoEvent.RemoveEvent(Evt.Evt_Cross_Arena_Sixteen, self.requestID)
end

function ArenaCelebrateView:UpdateUI()
    self:UpdateMasterRanks()
    self:UpdateOtherRanks()
end
-- 前2名玩家
function ArenaCelebrateView:UpdateMasterRanks()
    for i = 1, 2 do
        local item = self:UpdateMasterRankItem(i)
        self.page:AddPage(item)
        self.page:AddPage(10)
    end
end

function ArenaCelebrateView:GetQualityCupBg(quality)
    if 3 == quality then
        return "qingkong_icon_putong_bg"
    elseif 4 == quality then
        return "qingkong_icon_shedan_bg"
    elseif 5 == quality then
        return "qingkong_icon_hugu_bg"
    end 
end

function ArenaCelebrateView:UpdateMasterRankItem(rank)
    local item      = wolf.UnitUIMgr:CreateUITemplate("panel_celebrate_master_item", true)
    local btn       = wolf.UnitUIMgr:GetUINode(item, "btn")
    local lbl_buzz  = wolf.UnitUIMgr:GetUINode(item, "lbl_buzz")
    local rank_buzz = wolf.UnitUIMgr:GetUINode(item, "rank_buzz")
    local icon_buzz = wolf.UnitUIMgr:GetUINode(item, "icon_buzz")
    local lbl_name  = wolf.UnitUIMgr:GetUINode(item, "lbl_name")
    local icon_cup  = wolf.UnitUIMgr:GetUINode(item, "icon_cup")
    local rich_rank = wolf.UnitUIMgr:GetUINode(item, "rich_rank")
    local frame     = wolf.UnitUIMgr:GetUINode(item, "frame")
    local img_shine = wolf.UnitUIMgr:GetUINode(item, "img_shine")
    local img_hero  = wolf.UnitUIMgr:GetUINode(item, "clip/img_hero")
    local bg        = wolf.UnitUIMgr:GetUINode(item, "bg")
    --
    local data = self.sixteenList[rank]
    img_hero:SetImageInfo(data.heroPic)
    lbl_name:SetTextStr(data.name)
    icon_cup:SetImageInfo(data.wine.pic)
    icon_cup:SetVisible(true)
    img_shine:SetVisible(data.wine.quality==5)
    lbl_buzz:SetTextStr(string.format(Utils.GetString("arenaCelebrate_detail_info_4"), data.popularValue))
    rank_buzz:SetTextStr(string.format(Utils.GetString("arenaCelebrate_buzz_rank"), data.popularRank))
    icon_buzz:SetVisible(data.popularRank>=1 and data.popularRank <= 3)
    if data.popularRank>=1 and data.popularRank <= 3 then
        icon_buzz:SetImageInfo("qingkong_icon_huangguan"..data.popularRank)
    end

    if 1 == rank then
        frame:SetImageInfo("qingkong_guanjun_wujiang_kuang")
        bg:SetImageInfo("qingkong_guanjun_bg")
        lbl_name:SetTextTemplate("new_zhanli")
        lbl_buzz:SetTextTemplate("new_zhanli")
        rank_buzz:SetTextTemplate("new_zhanli")
        rich_rank:SetTextStr(string.format(Utils.GetString("arenaCelebrate_rank_font_info_1"), "new_special_gonggao", "wenzi_jianbian_huodetanchu", Utils.GetString("arenaCelebrate_rank_info_1")))
    elseif 2 == rank then
        frame:SetImageInfo("qingkong_yajun_wujiang_kuang")
        bg:SetImageInfo("qingkong_yajun_bg")
        lbl_name:SetTextTemplate("new_touxiang_caozuo")
        lbl_buzz:SetTextTemplate("new_touxiang_caozuo")
        rank_buzz:SetTextTemplate("new_touxiang_caozuo")
        rich_rank:SetTextStr(string.format(Utils.GetString("arenaCelebrate_rank_font_info_1"), "new_special_hd_tongyong_li", "wenzi_jianbian_huodong_shuoming", Utils.GetString("arenaCelebrate_rank_info_2")))
    end
    --
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        ArenaCelebrateMgr.ShowCelebrateDetailView(data.uniqueId, function()
            -- self:ReStart()
        end)
    end)
    --
    return item
end
-- 3-16名玩家
function ArenaCelebrateView:UpdateOtherRanks()
    local _t = {}
    for i = 3, 16 do
        local item = self:UpdateOtherRankItem(i)
        table.insert(_t, item)
    end
    --
    local panel = self:ArrayItems(_t)
    self.page:AddPage(panel)
end

function ArenaCelebrateView:UpdateOtherRankItem(rank)
    local item      = wolf.UnitUIMgr:CreateUITemplate("panel_celebrate_other_item", true)
    local btn       = wolf.UnitUIMgr:GetUINode(item, "btn")
    local lbl_buzz  = wolf.UnitUIMgr:GetUINode(item, "lbl_buzz")
    local rank_buzz = wolf.UnitUIMgr:GetUINode(item, "rank_buzz")
    local icon_buzz = wolf.UnitUIMgr:GetUINode(item, "icon_buzz")
    local lbl_name  = wolf.UnitUIMgr:GetUINode(item, "lbl_name")
    local icon_cup  = wolf.UnitUIMgr:GetUINode(item, "icon_cup")
    local lbl_rank  = wolf.UnitUIMgr:GetUINode(item, "lbl_rank")
    local img_shine = wolf.UnitUIMgr:GetUINode(item, "img_shine")
    local img_hero  = wolf.UnitUIMgr:GetUINode(item, "clip/img_hero")
    --
    local data = self.sixteenList[rank]
    img_hero:SetImageInfo(data.heroPic)
    img_hero:SetLocalPos(HeroConfig.GetPos(HeroConfig.GetHeroInfoByPic(data.heroPic), HeroConfig.TARGET.CircleCard))
    lbl_name:SetTextStr(data.name)
    icon_cup:SetImageInfo(data.wine.pic)
    icon_cup:SetVisible(true)
    img_shine:SetVisible(data.wine.quality==5)
    
    lbl_rank:SetTextStr(string.format(Utils.GetString("arenaCelebrate_rank_info_3"), rank))
    lbl_buzz:SetTextStr(string.format(Utils.GetString("arenaCelebrate_detail_info_4"), data.popularValue))
    rank_buzz:SetTextStr(string.format(Utils.GetString("arenaCelebrate_buzz_rank"), data.popularRank))
    icon_buzz:SetVisible(data.popularRank>=1 and data.popularRank <= 3)
    if data.popularRank>=1 and data.popularRank <= 3 then
        icon_buzz:SetImageInfo("qingkong_icon_huangguan"..data.popularRank)
    end
    --
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        ArenaCelebrateMgr.ShowCelebrateDetailView(data.uniqueId, function()
            -- self:ReStart()
        end)
    end)
    --
    return item
end

function ArenaCelebrateView:ArrayItems(array)
    local disX, disY = 10, 7
    local w, h = 250, 310
    local row, col = 2, math.ceil(#array/2)    
    --
    local panel = wolf.UnitUIMgr:CreateUITemplate("common_panel_template", true)
    UIHelper.SetUISize(panel, 250*col+disX*(col-1), 310*row+disY*(row-1))
    for i, item in ipairs(array) do
        local posx = (math.ceil(i/row)-1)*(w+disX)
        local posy = i%row*(h+disY)
        panel:AddChild(item)
        item:SetLocalPos(cc.p(posx, posy))
    end
    return panel
end

return ArenaCelebrateView