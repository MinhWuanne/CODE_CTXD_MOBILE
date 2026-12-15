local UIPlayerInfoView = class("UIPlayerInfoView", require("src.app.common.view.UIDialogNew"))

function UIPlayerInfoView:ctor( )
	self.super.ctor(self, DialogType.tishi)
    self.datas = nil
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/ui_player_info.layout",true)
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_content")
    self.panel_formation = wolf.UnitUIMgr:GetUINode(self.root, "panel_formation")
    self.panel_chariot = wolf.UnitUIMgr:GetUINode(self.panel_formation, "panel_chariot")
    self.tab = wolf.UnitUIMgr:GetUINode(self.panel_formation, "panel_tab/tab")
    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function (event)
        local idx = event:GetData_int()
        if self.treasureIntroNode then
            self.treasureIntroNode:SetVisible(false)
        end
        self:SwitchForamtionView(idx)
    end)
    self.tab_idx = -1
    self.box = wolf.UnitUIMgr:GetUINode(self.panel_formation, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowHeroItem(event)
    end)

    self.panel_equip = wolf.UnitUIMgr:GetUINode(self.root, "panel_equip")
    self.hero_idx = -1
    self.static_data = Config.GetData("hero")
end

function UIPlayerInfoView:Start( datas )
	self.datas = datas
	self.super.Start(self, self.root, true, true, nil, false, false, self.bg)
    self:SetTitle("player_info_title")

    --设置些不变的值
    local label_level = wolf.UnitUIMgr:GetUINode(self.panel_formation, "label_level")
    local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("hero_avatar_lv"),Utils.GetValueStr(datas.lv))
    label_level:SetTextStr(texts)

    local label_name = wolf.UnitUIMgr:GetUINode(self.panel_formation, "label_name")
    label_name:SetTextStr(datas.name)

    local label_force = wolf.UnitUIMgr:GetUINode(self.panel_formation, "label_force")
    local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("player_info_fight_power"),Utils.GetValueStr(datas.fightPower))
    label_force:SetTextStr(texts)

    local hero_icon = wolf.UnitUIMgr:GetUINode(self.panel_formation, "hero_icon")
    UIicon.SetItem(hero_icon, UIicon.PlayerInfoHeroData({pic = datas.pic,quality = 1}))
    DownloadMgr.AddDownloadPic("UIPlayerInfoView", datas.pic, hero_icon, 1)
    self.tab:InitTab(0)
end

function UIPlayerInfoView:Over( )
    if self.treasureIntroNode then
        self.treasureIntroNode:Over()
        self.treasureIntroNode = nil
    end
    DownloadMgr.DeleteAllDownload("UIPlayerInfoView")
    self.super.Over(self)
end

function UIPlayerInfoView:OnHideOver(  )
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function UIPlayerInfoView:SwitchForamtionView( idx )	
	if self.tab_idx == idx then
		return
	end

    --文字字体修改
    local label = wolf.UnitUIMgr:GetUINode(self.tab, tostring(idx + 1).."/label")
    label:SetTextTemplate("new_yeqian2")

    if self.tab_idx > -1 then
        label = wolf.UnitUIMgr:GetUINode(self.tab, tostring(self.tab_idx + 1).."/label")
        label:SetTextTemplate("new_yeqian1")
    end

	local datas = self.datas.armyObjes[idx + 1] 
	self.tab_idx = -1
    self.hero_idx = -1

    wolf.UnitUIMgr:GetUINode(self.panel_chariot, "chariot"):Hide()
    wolf.UnitUIMgr:GetUINode(self.panel_chariot, "img_none"):Hide()

    local label_sub_force = wolf.UnitUIMgr:GetUINode(self.panel_formation, "label_sub_force")
    label_sub_force:SetTextStr(0)
    local img_formation_top = wolf.UnitUIMgr:GetUINode(self.panel_formation, "img_formation_top")
    img_formation_top:Hide()

    self.box:SetItemNum(0)
	if not datas then
		return
	end
    
	self.panel_equip:Show()
	self.tab_idx = idx

    local chariotName = datas.chariotName or "player_info_chariot_no_equip"
    if datas.chariotName then
        wolf.UnitUIMgr:GetUINode(self.panel_chariot, "chariot"):Show()
        wolf.UnitUIMgr:GetUINode(self.panel_chariot, "img_none"):Hide()
        wolf.UnitUIMgr:GetUINode(self.panel_chariot, "chariot/lbl_name"):SetTextStr(datas.chariotName)
        wolf.UnitUIMgr:GetUINode(self.panel_chariot, "chariot/lbl_name"):SetTextTemplate("new_"..Utils.GetQuality(datas.chariotQuality or 4))
        wolf.UnitUIMgr:GetUINode(self.panel_chariot, "chariot/icon_chariot"):SetImageInfo(datas.chariotPic)
    else
        wolf.UnitUIMgr:GetUINode(self.panel_chariot, "img_none"):Show()
        wolf.UnitUIMgr:GetUINode(self.panel_chariot, "chariot"):Hide()
    end
	
    label_sub_force:SetTextStr(Utils.GetValueStr(datas.armyFightPower))

	local count = #datas.heroObjs
	self.box:SetItemNum(count)

	self:SwitchHeroView(0)
end

local hero_datas = Config.GetDataWithId("hero", "champ_id")

function UIPlayerInfoView:ShowHeroItem( evt )

    local item = evt:GetData_object()
    local idx = item:GetIndex()
    local ui = item:GetUIControl()

    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        if self.treasureIntroNode then
            self.treasureIntroNode:SetVisible(false)
        end
    	self:SwitchHeroView(idx)
    end)

    local datas = self.datas.armyObjes[self.tab_idx + 1].heroObjs
    local data = datas[idx + 1]

    local img_select = wolf.UnitUIMgr:GetUINode(ui, "panel_content/img_select")
    img_select:Hide()

    local img_awakening = wolf.UnitUIMgr:GetUINode(ui, "img_awakening")
    if data.isJuexing ~= 0 then
        img_awakening:Show()
    else
        img_awakening:Hide()
    end

    local quality = tonumber(hero_datas[tostring(data.champId)].aptitude)
    local label_name = wolf.UnitUIMgr:GetUINode(ui, "panel_content/label_name")
    label_name:SetTextStr(data.name)
    label_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(quality))

    local role = tonumber(hero_datas[tostring(data.champId)].role)

    local img_hero_type =  wolf.UnitUIMgr:GetUINode(ui, "panel_content/img_hero_type")
    local type_name = Utils.GetHeroArms(role, "icon_bingzhong_")
    img_hero_type:SetImageInfo(type_name)
    -- data.quality = tonumber(hero_datas[tostring(info.heroInfo.champId)].aptitude)

    local nation = hero_datas[tostring(data.champId)].nation

    local img_nation = wolf.UnitUIMgr:GetUINode(ui, "panel_content/img_nation")
    img_nation:SetImageInfo("common_zhenying_" .. Utils.GetNationType(tonumber(nation)))

    for _, hero_data in pairs(self.static_data) do
        if tonumber(hero_data.id) == data.heroId then
            data.quality = tonumber(hero_data.aptitude)
            break
        end
    end

    local hero = wolf.UnitUIMgr:GetUINode(ui, "panel_content/hero")
    UIicon.SetItem(hero, UIicon.PlayerInfoHeroData(data))

    local img_quality_bg = wolf.UnitUIMgr:GetUINode(ui, "panel_content/img_quality_bg")
    img_quality_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(quality))
end

function UIPlayerInfoView:SetHeroQuadPos( )
    local pos_config = {}
    pos_config[1] = {}
    pos_config[1][1] = cc.p(390,313)--
    pos_config[1][2] = cc.p(406,328)--
    pos_config[1][3] = cc.p(422,313)--

    pos_config[2] = {}
    pos_config[2][1] = cc.p(390,328)--
    pos_config[2][2] = cc.p(406,313)--
    pos_config[2][3] = cc.p(422,328)--
    

    pos_config[3] = {}
    pos_config[3][1] = cc.p(390,328)--
    pos_config[3][2] = cc.p(406,313)--
    pos_config[3][3] = cc.p(422,328)--

    local rotates = {}
    rotates[1] = 0
    rotates[2] = 180
    rotates[3] = 180
    local img_formation_top = wolf.UnitUIMgr:GetUINode(self.panel_formation, "img_formation_top")
    img_formation_top:SetLocalPos(cc.pSub(pos_config[self.tab_idx + 1][self.hero_idx + 1], cc.p(70, 0)))
    img_formation_top:Show()
    local img_formation_mid = wolf.UnitUIMgr:GetUINode(self.panel_formation, "img_formation_mid")
    local anch_point  = img_formation_mid:GetAnchorPoint()
    if anch_point.x ~= 0.5 then
        local size = img_formation_mid:GetSize()
        local pos = img_formation_mid:GetLocalPos()
        img_formation_mid:SetAnchorPoint(cc.p(0.5,0.5))
        img_formation_mid:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
    end
     
    img_formation_mid:SetLocalRotate(rotates[self.tab_idx + 1])
end


function UIPlayerInfoView:SwitchHeroView( idx )
	if self.hero_idx == idx then
		return
	end

	local ui = nil
	if self.hero_idx > -1 then
		ui = self.box:GetItemControl(self.hero_idx)
		local img_select = wolf.UnitUIMgr:GetUINode(ui, "panel_content/img_select")
    	img_select:Hide()
	end

	self.hero_idx = idx

	ui = self.box:GetItemControl(self.hero_idx)
	local img_select = wolf.UnitUIMgr:GetUINode(ui, "panel_content/img_select")
	img_select:Show()

	local datas = self.datas.armyObjes[self.tab_idx + 1].heroObjs
	local data = datas[idx + 1]

	self:ShowHeroInfo(data)
    self:SetHeroQuadPos()
end

function UIPlayerInfoView:ShowHeroInfo( data )
	local label_force = wolf.UnitUIMgr:GetUINode(self.panel_equip, "label_force")
    local texts = wolf.TranslateMgr:GetInstance():GetText("player_info_rank_power_title") .. Utils.GetValueStr(math.floor(data.heroFightPower))
	label_force:SetTextStr(texts)


    local lv = data.heroLv or 1
    local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("hero_avatar_lv"),Utils.GetValueStr(lv))
	local quality = tonumber(hero_datas[tostring(data.champId)].aptitude)
    local qualLv = "+"..(data.qualLv - 1)
    if data.qualLv < 2 then
        qualLv = ""
    end 
	local rich_name = wolf.UnitUIMgr:GetUINode(self.panel_equip, "rich_name")
    local rich_str = Utils.GenerateHtmlStr(
        {data.name..qualLv,"new_" .. Utils.GetColorByAptitude(quality),24},
        {" "..texts,"new_common2_24",24}
        )
	rich_name:SetTextStr(rich_str)

    local lvColor = {
        ["new_white"]  = {1},
        ["new_green"]  = {2, 3, 4, 5, 6},
        ["new_blue"]   = {7, 8, 9, 10, 11},
        ["new_purple"] = {12, 13, 14, 15, 16},
        ["new_orange"] = {17, 18, 19, 20, 21},
        ["new_red"]    = {22, 23},
    }
    local texts = string.format(Utils.GetString("hero_upgrade_official_name"), data.peerageLv, data.peerageName)
    local temp = nil

    for k,v in pairs(lvColor) do
        for i=1,#v do
            if data.peerageLv == v[i] then
                temp = k
                break
            end
        end
        if temp then
            break
        end
    end

    local label_officia = wolf.UnitUIMgr:GetUINode(self.panel_equip, "label_officia")
    label_officia:SetTextTemplate(temp)
    label_officia:SetTextStr(texts)

    local role = tonumber(hero_datas[tostring(data.champId)].role)

    local img_hero_type =  wolf.UnitUIMgr:GetUINode(self.panel_equip, "img_hero_type")
    local type_name = Utils.GetHeroArms(role, "icon_bingzhong_")
    img_hero_type:SetImageInfo(type_name)

    --属性
    local lbl_att = wolf.UnitUIMgr:GetUINode(self.panel_equip, "panel_val/lbl_att")
    lbl_att:SetTextStr(Utils.GetValueStr(data.att))
    local lbl_def = wolf.UnitUIMgr:GetUINode(self.panel_equip, "panel_val/lbl_def")
    lbl_def:SetTextStr(Utils.GetValueStr(data.def))
    local lbl_hp = wolf.UnitUIMgr:GetUINode(self.panel_equip, "panel_val/lbl_hp")
    lbl_hp:SetTextStr(Utils.GetValueStr(data.hp))

    --装备
    local equipDatas = data.equipObjs or {}
    local plus = nil
    for i=1,6 do
    	local ui = wolf.UnitUIMgr:GetUINode(self.panel_equip, tostring(i))
    	plus = wolf.UnitUIMgr:GetUINode(self.panel_equip, "plus"..i)
        local label_item_lv = wolf.UnitUIMgr:GetUINode(self.panel_equip, "label_item"..i.."_lv")--equip_refine_random_attr
    	if i <= #equipDatas then
            local function SelectFunc()
                if equipDatas[i].pos == 5 or equipDatas[i].pos == 6 then
                    local function Recv(evt_data)
                        local recv_data = Network.RecvEvt(evt_data)
                        if UserDefine.MsgRecvOK == recv_data.state then
                            if 5 == equipDatas[i].pos then
                                TipsMgr.ShowTreasureTip(recv_data.data, ui, "left", 0, true)
                            else
                                TipsMgr.ShowTreasureTip(recv_data.data, ui, "right", 0, true)
                            end
                        else
                        end
                    end
                    Network.Send_A("treasure@getPlayerTreasureInfo", {vid = equipDatas[i].bagVid, uniqueId = self.datas.uniqueId}, Recv)
                end
            end
            equipDatas[i].star = 0
            local datas = UIicon.PlayerInfoEquip(equipDatas[i])
            datas.tip = false
            datas.btn = true
            datas.id = equipDatas[i].itemId
    		UIicon.SetItem(ui,datas,SelectFunc)
    		plus:Hide()

            if equipDatas[i].jlLv and equipDatas[i].jlLv > 0 then
                label_item_lv:SetTextStr(string.format(string.format(wolf.TranslateMgr:GetInstance():GetText("equipment_refine_lv"),equipDatas[i].jlLv)))
                label_item_lv:Show()
            else
                label_item_lv:Hide()
            end
            
    	else
    		UIicon.SetItem(ui,UIicon.PlayerInfoEquip({}))
    		plus:Show()
            label_item_lv:Hide()
    	end
    end

    --英雄图片
    local img_hero = wolf.UnitUIMgr:GetUINode(self.panel_equip, "img_hero")
    Utils.SetHeroFrameAction(img_hero, data.pic)
end

return UIPlayerInfoView