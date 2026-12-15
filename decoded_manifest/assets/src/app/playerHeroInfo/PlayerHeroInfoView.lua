local PlayerHeroInfoView = class("PlayerHeroInfoView", require("src.app.common.view.UIDialogNew"))

function PlayerHeroInfoView:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/playerHeroInfo.layout")
    --
    self.playerInfo = nil
    self.armyObjes = nil
    self.heroObjs = nil
    self.army_tab = nil
    self.info_tab = nil
    self.heroIdx = nil
    self.playerType = PlayerHeroInfoType.NORMAL
    self.tabFile = {"TabPlayerHeroEquip", "TabPlayerHeroSuit",}
    self.tabView = {}
 --    self.ConfigHeroPos = {
 --    	[1] = { -- 前一后二
 --            cc.p(22, 27),
 --            cc.p(6, 10),
 --            cc.p(38, 10),
 --        },
 --        [0] = { -- 前二后一
 --            cc.p(7, 25),
 --            cc.p(37, 25),
 --            cc.p(22, 10),
 --        },
	-- }
    self.ConfigHeroPos = {
        cc.p(7, 25),
        cc.p(22, 27),
        cc.p(37, 25),
        cc.p(6, 10),
        cc.p(22, 10),
        cc.p(38, 10),
    }
    self.panel_gem_info = wolf.UnitUIMgr:GetUINode(self.layout, "layout/panel_gem_info")

    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout/root")
    self.panel_tab1 = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab1")
    self.panel_tab2 = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab2")
    self.panel_army = wolf.UnitUIMgr:GetUINode(self.ui, "panel_army")
    self.con_info 	= wolf.UnitUIMgr:GetUINode(self.ui, "con_info")
    --
    self.box 		= wolf.UnitUIMgr:GetUINode(self.panel_army, "box")
    self.icon_hero 	= wolf.UnitUIMgr:GetUINode(self.panel_army, "icon_hero")
    self.lbl_lv 	= wolf.UnitUIMgr:GetUINode(self.panel_army, "lbl_lv")
    self.lbl_name 	= wolf.UnitUIMgr:GetUINode(self.panel_army, "lbl_name")
    self.icon_pos 	= wolf.UnitUIMgr:GetUINode(self.panel_army, "panel_pos/pos")
    self.lbl_total_fp = wolf.UnitUIMgr:GetUINode(self.panel_army, "lbl_total_fp")
    self.lbl_army_fp  = wolf.UnitUIMgr:GetUINode(self.panel_army, "lbl_army_fp")
    self.panel_chariot = wolf.UnitUIMgr:GetUINode(self.panel_army, "panel_chariot")
    --
    self.tabArmy, self.tabItems = UITab.MakeTabHorDlg(self.panel_tab1, 483, {"hero_formation_army_1", "hero_formation_army_2", "hero_formation_army_3"})


    -- 命格加开关
    local infoTabText = {"player_info_tab_attr", "player_info_tab_deco"}
    if not VersionMgr.IsEnable(VersionMgr.FuncEnum.MINGGE) and HeroMgr.Tab_INDEX.Suits ~= nil then
        infoTabText = {"player_info_tab_attr",}
    end
    self.tabInfo = UITab.MakeTabHorDlg(self.panel_tab2, 532, infoTabText)

    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:SetBoxItem(event)
    end)
    --
    UnLockMgr.AddTabEventLua(self.tabArmy, {UnLock.TEAM, UnLock.TEAM2, UnLock.TEAM3}, function(event)
        self:SwitchArmy(event)
    end, UnLockMgr.RT)
    UnLockMgr.AddTabEventLua(self.tabInfo, {UnLock.ZBQH, UnLock.TZYC}, function(event)
        self:SwitchInfo(event)
    end, UnLockMgr.RT)
    --
	self.heroDatas = Config.GetDataWithId("hero", "champ_id")
    --
    self.armyCtrl = require("src.app.playerHeroInfo.PlayerHeroInfoData").new()
    EventMgr.AddListener(Evt.Evt_Player_Army_Info, self.UpdateUI, self)
    --
	self.super.ctor(self, DialogType.tishi)
end

function PlayerHeroInfoView:Start(type, ...)
    self.playerType = type
    if PlayerHeroInfoType.SECRET_ARENA == self.playerType then
        self.panel_chariot:Hide()
        self.tabItems[2]:Hide()
        self.tabItems[3]:Hide()
    end
    self.armyCtrl:Start(type, ...)
    self.armyCtrl:GetPlayerInfo(1)
	self.super.Start(self, self.ui, "player_info_title")
    self.ui:Hide()
end

function PlayerHeroInfoView:Over()
    for _, view in pairs(self.tabView) do
        view:Over()
    end
    self.tabView = {}
    EventMgr.RemoveListener(Evt.Evt_Player_Army_Info, self.UpdateUI)
    self.armyCtrl:Over()
    DownloadMgr.DeleteAllDownload("PlayerHeroInfoView")
    self.super.Over(self)
end

function PlayerHeroInfoView:OnHideOver()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/playerHeroInfo.layout")
    self.super.OnHideOver(self)
end

function PlayerHeroInfoView:UpdateUI(tabIdx)
    if 1 == tabIdx then
        self.playerInfo = self.armyCtrl:GetArmyInfo()
        --
        UIicon.SetItem(self.icon_hero, UIicon.RolePics(self.playerInfo))
        DownloadMgr.AddDownloadPic("PlayerHeroInfoView", self.playerInfo.pic, self.icon_hero, 1)
        self.lbl_lv:SetTextStr(string.format(Utils.GetString("hero_avatar_lv"), Utils.GetValueStr(self.playerInfo.lv)))
        self.lbl_name:SetTextStr(self.playerInfo.name)
        self.lbl_total_fp:SetTextStr(string.format(Utils.GetString("player_info_fight_power"), Utils.GetValueStr(self.playerInfo.fightPower)))
        --
        self.tabArmy:InitTab(0)
        self.ui:Show()
    end
end

function PlayerHeroInfoView:UpdateChariot()
    local img_none = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "img_none")
    local chariot = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "chariot")
    local btn = wolf.UnitUIMgr:GetUINode(chariot, "btn")
    chariot:SetVisible(self.armyObjes.chariotName~=nil)
    img_none:SetVisible(self.armyObjes.chariotName==nil)
    if self.armyObjes.chariotName then
        wolf.UnitUIMgr:GetUINode(chariot, "lbl_name"):SetTextStr(self.armyObjes.chariotName)
        wolf.UnitUIMgr:GetUINode(chariot, "lbl_name"):SetTextTemplate("new_"..Utils.GetQuality(self.armyObjes.chariotQuality or 4))
        wolf.UnitUIMgr:GetUINode(chariot, "icon_chariot"):SetImageInfo(self.armyObjes.chariotPic)
        --
        local function ShowChariotDetail()
            local function Recv(evt_data)
                local recv_data = Network.RecvEvt(evt_data)
                if UserDefine.MsgRecvOK == recv_data.state then
                    TipsMgr.ShowTreasureTip(recv_data.data, self.panel_chariot, "left", 0, true, 2)
                end               
            end
            Network.Send_A("chariot@getCrossChariotInfo", {uniqueId = self.playerInfo.uniqueId, serverId = self.playerInfo.serverId, vid = self.armyObjes.chariotVid}, Recv)
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ShowChariotDetail)
    else
        wolf.UnitUIMgr:GetUINode(img_none, "lbl_name"):SetTextStr("player_info_chariot_no_equip")
    end
end

function PlayerHeroInfoView:SwitchArmy(event)
    local index = event:GetData_int()

    self.army_tab = index + 1
    
    self.armyObjes = self.playerInfo.armyObjes[self.army_tab]
    self.panel_chariot:SetVisible(nil~=self.armyObjes and PlayerHeroInfoType.SECRET_ARENA ~= self.playerType)
    self.icon_pos:SetVisible(nil~=self.armyObjes)
    if self.armyObjes then
        self.heroObjs = self.armyObjes.heroObjs
        self:UpdateChariot()
        self.lbl_army_fp:SetTextStr(string.format(Utils.GetString("player_info_fight_power"), Utils.GetValueStr(self.armyObjes.armyFightPower)))
        wolf.UnitUIMgr:GetUINode(self.panel_army, "panel_pos/mid_0"):SetVisible(self.armyObjes.formType==0)
        wolf.UnitUIMgr:GetUINode(self.panel_army, "panel_pos/mid_1"):SetVisible(self.armyObjes.formType==1)
        self.box:SetItemNum(#self.heroObjs)
    else
        self.lbl_army_fp:SetTextStr(string.format(Utils.GetString("player_info_fight_power"), 0))
        self.box:SetItemNum(0)
        wolf.UnitUIMgr:GetUINode(self.panel_army, "panel_pos/mid_0"):SetVisible(true)
        wolf.UnitUIMgr:GetUINode(self.panel_army, "panel_pos/mid_1"):SetVisible(false)
    end
end

function PlayerHeroInfoView:SwitchInfo(event)
    local index = event:GetData_int()

    self.info_tab = index + 1

    for i, file in ipairs(self.tabFile) do
        if i == index+1 then
            if not self.tabView[i] then
                self.tabView[i] = require("src.app.playerHeroInfo."..file).new(self.con_info:GetControlByIndex(i-1))
            end
            if 1 == i then
                self.tabView[i]:Start(self.armyCtrl, self.army_tab, self.heroIdx, self.panel_gem_info)
            elseif 2 == i then
                self.tabView[i]:Start(self.armyCtrl, self.heroObjs[self.heroIdx].heroVid, self.heroObjs[self.heroIdx].champId)
            end
        else
            if self.tabView[i] then
                self.tabView[i]:Over()
            end
        end
    end
end

function PlayerHeroInfoView:SetBoxItem(event)
    local item = event:GetData_object()
    local index = item:GetIndex()+1
    local ui = item:GetUIControl()

    local data = self.heroObjs[index]

    local btn 		 	= wolf.UnitUIMgr:GetUINode(ui, "btn")
    local img_select 	= wolf.UnitUIMgr:GetUINode(ui, "panel_content/img_select")
    local img_juexing 	= wolf.UnitUIMgr:GetUINode(ui, "img_awakening")
    local lbl_name 	  	= wolf.UnitUIMgr:GetUINode(ui, "panel_content/label_name")
    local img_hero_type =  wolf.UnitUIMgr:GetUINode(ui, "panel_content/img_hero_type")
    local img_nation 	= wolf.UnitUIMgr:GetUINode(ui, "panel_content/img_nation")
    local hero 			= wolf.UnitUIMgr:GetUINode(ui, "panel_content/hero")
    local img_quality_bg = wolf.UnitUIMgr:GetUINode(ui, "panel_content/img_quality_bg")

    img_select:SetVisible(self.heroIdx==index or nil==self.heroIdx)
    img_juexing:SetVisible(0~=data.isJuexing)
    lbl_name:SetTextStr(data.name)
    lbl_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(tonumber(self.heroDatas[tostring(data.champId)].aptitude)))
    img_hero_type:SetImageInfo(Utils.GetHeroArms(tonumber(self.heroDatas[tostring(data.champId)].role), "icon_bingzhong_"))
    img_nation:SetImageInfo(Utils.GetNationIconHW(tonumber(self.heroDatas[tostring(data.champId)].nation)))
    img_quality_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetColorByAptitude(tonumber(self.heroDatas[tostring(data.champId)].aptitude)))
    
    data.quality = tonumber(self.heroDatas[tostring(data.champId)].aptitude)
    UIicon.SetItem(hero, UIicon.PlayerInfoHeroData(data))

    local armIndex = (data.armyPos or (index - 1)) + 1
    if armIndex < 1 or armIndex > #self.ConfigHeroPos then
        armIndex = ((index - 1) % #self.ConfigHeroPos) + 1
    end

    local function ClickHero()
        self.heroIdx = index
        self.icon_pos:SetLocalPos(self.ConfigHeroPos[armIndex])
    	self:SwitchHero(index)
        self.box:RefreshItem()
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ClickHero)
    if not self.heroIdx then
        self.heroIdx = index
        self.icon_pos:SetLocalPos(self.ConfigHeroPos[armIndex])
        self:SwitchHero(index)
    elseif self.heroIdx == index then
        self.icon_pos:SetLocalPos(self.ConfigHeroPos[armIndex])
        self:SwitchHero(index)
    end
end

function PlayerHeroInfoView:SwitchHero(idx)
    local tab_idx = self.tabInfo:GetTab() == -1 and 0 or self.tabInfo:GetTab()
    self.tabInfo:InitTab(tab_idx)
end



return PlayerHeroInfoView