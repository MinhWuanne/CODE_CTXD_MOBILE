--部队View
WArmyView = class("WArmyView")

function WArmyView:ctor()
    local path1 = "Data/Art/UI_new/world/world_city.plist"
    local path2 = "Data/Art/DragonBones/world/jiaodiquan/jiaodiquan.xml"
    self.node = display.newNode()
    self.node:NotReleaseByParent()

    --1.标记
    self.ivmark = display.newDragonBones()
    self.ivmark:SetFileInfo(path2)
    self.ivmark:SetResData("jiaodiquan/jiaodiquan")
    self.ivmark:SetAnchorPoint(cc.p(0.5, 0.5))
    self.ivmark:SetLocalPos(cc.p(0,12))
    self.ivmark:SetRenderLayer(1)
    self.node:AddChild(self.ivmark)

    --2.英雄
    self.hero = display.newAction()
    self.hero:SetAnchorPoint(cc.p(0, 0))
    self.hero:SetLocalPos(cc.p(0,0))
    self.hero:SetRenderLayer(2)
    self.node:AddChild(self.hero)

    --3.特效
    self.effect = display.newNode()
    self.effect:SetAnchorPoint(cc.p(0.5, 0.5))
    self.effect:SetLocalPos(cc.p(0,0))
    self.effect:SetRenderLayer(3)
    self.node:AddChild(self.effect)

    --4.背景
    self.ivbg = display.newScale9()
    self.ivbg:SetFileInfo(path1)
    self.ivbg:SetFrame("world_city_name",{x = 30, y = 0, w = 40, h = 34})
    self.ivbg:SetContentSize(cc.p(150,25))
    self.ivbg:SetAnchorPoint(cc.p(0.5,0))
    self.ivbg:SetLocalPos(cc.p(0,84))
    self.ivbg:SetRenderLayer(4)
    self.node:AddChild(self.ivbg)

    --5.官职背景
    self.ivgz = display.newScale9()
    self.ivgz:SetFileInfo(path1)
    self.ivgz:SetFrame("world_city_name",{x = 30, y = 0, w = 40, h = 34})
    self.ivgz:SetContentSize(cc.p(150,25))
    self.ivgz:SetAnchorPoint(cc.p(0.5,0))
    self.ivgz:SetLocalPos(cc.p(0,100))
    self.ivgz:SetRenderLayer(5)
    self.node:AddChild(self.ivgz)

    --6.名字
    self.name = display.newText()
    self.name:SetAnchorPoint(cc.p(0.5,0))
    self.name:SetLocalPos(cc.p(0,85))
    self.name:SetRenderLayer(6)
    self.node:AddChild(self.name)

    --6竞技场称号icon
    self.title_icon = display.newFrame()
    self.title_icon:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
    self.title_icon:SetAnchorPoint(cc.p(0.5,0.5))
    -- self.title_icon:SetLocalPos(cc.p(60,114))
    self.title_icon:SetRenderLayer(6)
    self.node:AddChild(self.title_icon)
    --竞技场称号
    self.title = display.newText()
    self.title:SetAnchorPoint(cc.p(0.5,0))
    self.title:SetRenderLayer(10)
    self.title_icon:AddChild(self.title)

    --通用称号
    self.hero_title = wolf.UnitUIMgr:CreateUITemplate("item_hero_title")
    self.hero_title:SetLocalPos(cc.p(-32,120))
    self.node:AddChild(self.hero_title)
    self.hero_title:Hide()

    --7.官职名字
    self.lbgz = display.newText()
    self.lbgz:SetLocalPos(cc.p(-10,112))
    self.lbgz:SetRenderLayer(7)
    self.node:AddChild(self.lbgz)

    --8.官职Icon
    self.mkgz = display.newFrame()
    self.mkgz:SetFileInfo(path1)
    self.mkgz:SetLocalPos(cc.p(60,114))
    self.mkgz:SetRenderLayer(8)
    self.node:AddChild(self.mkgz)

    --9.资源部队Icon
    self.ivresc1 = display.newFrame()
    self.ivresc1:SetLocalPos(cc.p(75,86))
    self.ivresc1:SetLocalScale(cc.p(0.45,0.45))
    self.ivresc1:SetRenderLayer(9)
    self.ivresc1:SetFileInfo("Data/Art/UI_new/world/world_city.plist")
    self.ivresc1:SetFrame("btn_zhucheng_caozuo")
    self.node:AddChild(self.ivresc1)

    --10.资源部队Bg
    self.ivresc2 = display.newFrame()
    self.ivresc2:SetLocalPos(cc.p(75,86))
    self.ivresc2:SetLocalScale(cc.p(0.25,0.25))
    self.ivresc2:SetRenderLayer(10)
    self.node:AddChild(self.ivresc2)

    --10.组队标志
    self.zdmark = display.newFrame()
    self.zdmark:SetLocalPos(cc.p(-45,85))
    self.zdmark:SetFileInfo("Data/Art/UI_new/world/world_army.plist")
    self.zdmark:SetLocalScale(cc.p(0.8,0.8))
    self.zdmark:SetRenderLayer(11)
    self.node:AddChild(self.zdmark)

    --军团将军
    self.jtjjbg = display.newScale9()
    self.jtjjbg:SetFileInfo(path1)
    self.jtjjbg:SetFrame("gongchengzhan_zhanlingchengchi_jindu_bg",{x = 40, y = 0, w = 32, h = 62})
    self.jtjjbg:SetContentSize(cc.p(173,70))
    self.jtjjbg:SetAnchorPoint(cc.p(0.5,0))
    self.jtjjbg:SetLocalPos(cc.p(0,95))
    self.jtjjbg:SetRenderLayer(12)
    self.jtjjbg:SetVisible(false)
    self.node:AddChild(self.jtjjbg)

    --军团名字
    self.jtmzlb = display.newText()
    self.jtmzlb:SetLocalPos(cc.p(0,132))
    self.jtmzlb:SetRenderLayer(13)
    self.jtmzlb:SetVisible(false)
    self.node:AddChild(self.jtmzlb)

    --全国buff特效
    local path = "Data/Art/DragonBones/weizhimijing/weizhimijing.xml"
    self.bufmark = display.newDragonBones()
    self.bufmark:SetFileInfo(path)
    self.bufmark:SetResData("export/baguadi2/baguadi2")
    self.bufmark:SetAnchorPoint(cc.p(0.5, 0.5))
    self.bufmark:SetLocalPos(cc.p(0,30))
    self.bufmark:SetLocalScale(cc.p(0.7,0.7))
    self.bufmark:SetRenderLayer(1)
    self.node:AddChild(self.bufmark)
    self.bufmark:Stop()
    self.bufmark:Hide()
    self.office  = false
    self.panel   = nil
end

--添加父节点
function WArmyView:SetParent(parent)
    self.ivmark:Stop()
    self.ivmark:Hide()
    parent:AddChild(self.node)
    if self.flash then
        self.flash:SetParent(parent)
    end   
end

--离开父节点
function WArmyView:LeaveParent()
    self:DelSpeedEffect()

    if self.ivmark then
        self.ivmark:Stop()
        self.ivmark:Hide()
        self.ivmark:RemoveAllAction()
    end
    if self.effect then
        self.effect:RemoveAllAction()
    end
    if self.node then
        self.node:LeaveParent()
    end
    if self.ivresc2 then
        self.ivresc2:SetFrame("")
    end
    if self.flash then
        self.flash:LeaveParent()
    end
end

--更新数据
function WArmyView:UpdateData(data)
    self.data = clone(data)
    --更新移动buff特效
    self:SetFlashBuff(self.data.flash)
    --更新英雄
    local state = data.state == WTag.UNIT_MOVE and WArmyModel.MOVE or WArmyModel.IDLE
    self.hero:SetFileInfo(WResMgr.GetHeroActionFile(data.mainGeneralPic))
    self:SetHeroAction(data.dir,state,false)

    self:UpdateName(data)
    self:UpdateGZ(data)

    if data.select then
        self:SelectHero(data.select)
    end
   
    if data.officialLevel == WTag.OFFICE_GW then
        self.mkgz:SetFrame("shijie_icon_guowang")
    end
    if data.officialLevel == WTag.OFFICE_ZYP or data.officialLevel == WTag.OFFICE_FYP then
        self.mkgz:SetFrame("shijie_icon_yipin")
    end
    if data.teamtp ~= WTag.TEAM_OUT then
        self.zdmark:SetVisible(true)
        self.zdmark:SetFrame(data.teamtp == WTag.TEAM_LEAD and "zudui_icon_duizhang" or "zudui_icon_duiyuan")
    else
        self.zdmark:SetVisible(false)
    end
    self:UpdateLegionName(data.legionLead,data.legionName)
    -- self.node:SetLocalColor(cc.c4b(255,255,255,60))

    -- if self.flash then
    --     self.flash:UpdateData(data)
    -- end
    self:RefreshBuff(data.buffData)
end

--设置部队team标记
function WArmyView:SetTeamVisible(visible)
    if self.zdmark then
        self.zdmark:SetVisible(visible)
    end
    if self.flash then
        self.flash:SetTeamVisible(visible)
    end
end 

--更新部队位置(pos:本地坐标)
function WArmyView:UpdatePos(pos,flashPos,flashTime)
    -- print("WArmyView:UpdatePos")
    -- print(flashTime)
    self.node:SetLocalPos(pos)
    if self.flash and flashPos then
        if flashTime then
            self.flash:SetFlashTime(flashTime)
        end
        self.flash:UpdatePos(flashPos)
    end
end 

--获取部队位置
function WArmyView:GetLocalPos()
    return self.hero:GetWorldPos()
end

--设置部队名称
function WArmyView:UpdateName(data)
    local msg  = ""
    local attr = self.name:GetTextData()
    if data.isSelf == true then
        attr:SetFontTemplate("new_talk2")
        msg = data.mainGeneralName..Utils.GetString("hero_formation_army")
    else
        attr:SetFontTemplate("new_"..Utils.GetForceName(data.force))
        msg = Utils.GetString(Utils.GetAreaName(data.force))
        msg = msg.."."..(data.playerName or "")
    end
    local width = string.len(msg)*20/3+40
    self.ivbg:SetContentSize(cc.p(width,25))
    self.zdmark:SetLocalPos(cc.p(10-width/2,85))
    attr:SetFontSize(20)
    attr:SetText(msg)
    self.name:SetText(attr)

    if data.type == WTag.UNIT_RESC then
        self.name:SetLocalPos(cc.p(-10,85))
        width = string.len(msg)*20/3+60
        self.ivbg:SetContentSize(cc.p(width,25))
        self.zdmark:SetLocalPos(cc.p(10-width/2,85))

        self.ivresc2:SetFileInfo(UIicon.GetFile(data.restype))
        self.ivresc2:SetFrame(data.respic)
        self.ivresc1:Show()
    else
        self.name:SetLocalPos(cc.p(0,85))
        self.ivresc1:Hide()
    end
    if self.flash then
        self.flash:UpdateName(data)
    end
    --add icon
    if data.coliseumRank ~= 0 then
        local pos = self.name:GetLocalPos()
        local t_size = self.name:GetContentSize()
        local attr = self.title:GetTextData()
        attr:SetFontTemplate("new_common")
        attr:SetFontSize(24)
        attr:SetText(tostring(data.coliseumRank))
        self.title:SetText(attr)
        local pic_rank = math.min(5,data.coliseumRank)
        self.title_icon:SetFrame("dixia_icon_"..pic_rank)
        self.title_icon:SetLocalScale(cc.p(0.8,0.8))
        local size = cc.p(self.title_icon:GetRect().w,self.title_icon:GetRect().h)
        size.x = size.x * self.title_icon:GetLocalScale().x
        size.y = size.y * self.title_icon:GetLocalScale().y
        self.title_icon:SetLocalPos(cc.p(pos.x - t_size.x / 2 - size.x / 2,pos.y))
        self.title:SetLocalPos(cc.p(-3,-2))
        self.title_icon:Show()
    --hide icon
    else
        -- self.title_icon:Hide()
        self.title_icon:SetFrame("")
        self.title:SetTextStr("")
    end
end

function WArmyView:SetNameVisible(state)
    if self.name then
        self.name:SetVisible(state)
        self.ivbg:SetVisible(state)
    end
    if self.title_icon then
        self.title_icon:SetVisible(state)
    end
    if self.flash then
        self.flash:SetNameVisible(state)
    end
end

--设置官职名称
function WArmyView:UpdateGZ(data)
    if data.officialNick == nil or data.officialNick == "" then 
        self.office = false
        self:SetGZVisible(false)
        return 
    end

    self.office = true
    self:SetGZVisible(true)
    local attr  = self.lbgz:GetTextData()
    attr:SetFontSize(20)
    if WGroupMgr.IsInEpt() == true and WKfyzMgr.IsInDef() == false then
        attr:SetFontTemplate("new_huangjin")
    else
        attr:SetFontTemplate("new_"..Utils.GetForceName(data.force))
    end
    attr:SetText(data.officialNick)
    self.lbgz:SetText(attr)
    if self.flash then
        self.flash:UpdateGZ(data)
    end
end

--设置军团名称
function WArmyView:UpdateLegionName(legionLead,legionName)
    print("UpdateLegionName:"..tostring(legionLead).." "..legionName)
    if legionLead ~= true then 
        self.jtmzlb:SetVisible(false)
        self.jtjjbg:SetVisible(false)
    else
        self.jtmzlb:SetVisible(true)
        self.jtjjbg:SetVisible(true)

        local attr = self.jtmzlb:GetTextData()
        attr:SetFontSize(25)
        attr:SetFontTemplate("new_biaoti_3")
        attr:SetText(legionName)
        self.jtmzlb:SetText(attr)
    end
    if self.flash then
        self.flash:UpdateLegionName(legionLead,legionName)
    end
end

--设置特效(突进特效)
function WArmyView:SetDartEffect(data,callback)
    self:FreePanel()
    
    local effect = display.newDragonBones()
    self.effect:AddChild(effect)
    effect:SetFileInfo("Data/Art/DragonBones/world/tujin/tujin.xml")
    effect:SetResData("afafawe/tujin")

    local fmpos  = WRoadMgr.GetCityPos(data.fcity)
    local topos  = WRoadMgr.GetCityPos(data.tcity)
    local rotate = -Utils.CalAngleByRadius(Utils.GetRotateByPoints(fmpos,topos))+20
    local area   = math.ceil(math.abs(rotate/90)) 
    local poslt  = {[1] = cc.p(40,50),[2] = cc.p(-35,50),[3] = cc.p(-35,50),[4] = cc.p(30,30)}
    effect:SetLocalRotate(rotate)
    effect:SetLocalPos(poslt[area])
    effect:Play()

    self.panel = display.newNode()
    self.panel:NotReleaseByParent()
    self:SetParent(self.panel) 
    WViewMgr.ArmyNd:AddChild(self.panel)  

    local action = wolf.DoEaseBackIn:Create(wolf.DoMoveBy:Create(data.time, cc.pSub(topos,fmpos)))
    self.panel:RunAction(action)
    action:AddEventLua(Evt.Evt_Core_DoAction_Over,function()
        effect:Stop()
        effect:Hide()
        effect:LeaveParent()
        self.effect:ClearChild()

        self:LeaveParent()
        self:SetParent(WViewMgr.CityNd)
        self:FreePanel()
        if callback then callback() end
    end)
    if self.flash then
        self.flash:SetDartEffect(data,callback)
    end
end

--添加疾行令特效
function WArmyView:SetSpeedEffect(data)
    self:DelSpeedEffect()

    self.speedeft = display.newDragonBones()
    self.speedeft:NotReleaseByParent()
    self.effect:AddChild(self.speedeft)
    self.speedeft:SetFileInfo("Data/Art/DragonBones/world/jiasu/jiasu.xml")
    self.speedeft:SetResData("xian/jiasu")

    local fmpos  = WRoadMgr.GetCityPos(data.fcity)
    local topos  = WRoadMgr.GetCityPos(data.tcity)

    local rotate = -Utils.CalAngleByRadius(Utils.GetRotateByPoints(fmpos,topos))+20
    local area   = math.ceil(math.abs(rotate/90)) 

    local poslt  = {[1] = cc.p(-20,20),[2] = cc.p(25,25),[3] = cc.p(30,60),[4] = cc.p(-25,35)}
    self.speedeft:SetLocalRotate(rotate)
    self.speedeft:SetLocalPos(poslt[area])
    self.speedeft:Play()
    if self.flash then
        self.flash:SetSpeedEffect(data)
    end
end

--删除疾行令特效
function WArmyView:DelSpeedEffect()
   if self.speedeft then
        self.speedeft:Stop()
        self.speedeft:RemoveAllAction()
        self.speedeft:UnActive()
        self.speedeft = nil
   end
   if self.flash then
        self.flash:DelSpeedEffect()
   end
end

--选中部队
function WArmyView:SelectHero(isselect)

    if self.bufmark:IsVisible() then
        isselect = false
    end

    self.ivmark:Stop()
    self.ivmark:SetVisible(isselect)
    if isselect == true then
        self.ivmark:Play()
    end
end

--添加免伤buff特效
function WArmyView:SetHeroLessen(lessen)
    if lessen then
        self.bufmark:Show()
        self.bufmark:Play()
    else
        self.bufmark:Hide()
        self.bufmark:Stop()
    end
end

--设置节点名字
function WArmyView:SetNodeName(name)
   self.hero:SetNodeName(name)
   if self.flash then
        self.flash:SetNodeName(name)
   end
end

--获取部队矩形
function WArmyView:GetRect()
    local pos = self.hero:GetLocalPos()
    return {x = pos.x-30, y = pos.y-30, width = 60, height = 60}
end

--设置英雄状态(移动|等待)
function WArmyView:SetHeroAction(dir, state)
    if dir == 0 then return end
    self.data.dir = dir
    self.data.state = state
    --获取英雄的动作名称(方向,状态)
    local function GetHeroAct(dir, state)
        --东北
        if dir == 1 then
            self.hero:SetLocalScale(cc.p(1,1))
            return state.."_1"
        end
        --西北
        if dir == 3 then
            self.hero:SetLocalScale(cc.p(-1,1))
            return state.."_1"
        end
        --西南
        if dir == 5 then
            self.hero:SetLocalScale(cc.p(1,1))
            return state.."_5"
        end
        --西北
        if dir == 7 then
            self.hero:SetLocalScale(cc.p(-1,1))
            return state.."_5"
        end    
    end
    self.hero:SetAction(GetHeroAct(dir, state))
    self.hero:Play()
    if self.flash then
        self.flash:SetHeroAction(dir,state)
    end
end

function WArmyView:FreePanel()
    if self.panel then
        self.ivmark:Stop()
        self.panel:RemoveAllAction()
        self.panel:ClearChild()
        self.panel:LeaveParent()
        self.panel:UnActive()
        self.panel = nil
    end
    if self.flash then
        self.flash:FreePanel()
    end
end

function WArmyView:Free()
    self:FreePanel()
    if self.node then
        self.node:LeaveParent()
        self.node:UnActive()
        self.node = nil
    end
    if self.flash then
        self.flash:Free()
    end
end

function WArmyView:SetVisible(state)
    self.ivmark:Stop()
    self.node:SetVisible(state)
    if state then
        self:SetGZVisible(self.office)
        self.ivmark:Play()
    end
    if self.flash then
        self.flash:SetVisible(state)
    end
end

function WArmyView:SetHeroLight(isred)
    self.ivmark:Stop()
    if isred then
        self.ivmark:SetResData("jiaodiquan-red/jiaodiquan")
    else
        self.ivmark:SetResData("jiaodiquan/jiaodiquan")
    end
    self.ivmark:Play()
end
 
--设置官职是否可见
function WArmyView:SetGZVisible(visible)
    self.ivgz:SetVisible(visible)
    self.lbgz:SetVisible(visible)
    self.mkgz:SetVisible(visible)
    if self.flash then
        self.flash:SetGZVisible(visible)
    end
end
 
--加载英雄资源
function WArmyView:LoadRes(data)
    if not self.data then
        self.data = clone(data)
    end
    if self.hero then
        local state = data.state == WTag.UNIT_MOVE and WArmyModel.MOVE or WArmyModel.IDLE
        self.data.mainGeneralPic = data.mainGeneralPic
        self.hero:SetFileInfo(WResMgr.GetHeroActionFile(data.mainGeneralPic))
        self:SetHeroAction(data.dir,state,false)
    end
    if self.flash then
        self.flash:LoadRes(data)
    end
end

--加载英雄资源
function WArmyView:FreeRes()
    if self.hero then
        self.hero:Stop()
        self.hero:SetResData("")
    end
    if self.flash then
        self.flash:FreeRes(data)
    end
end

--buff相关
function WArmyView:RefreshBuff( data )
    if not data then
        self:SetFlashBuff(false)
        self:SetHeroLessen(false)
        self.hero_title:Hide()
        return
    end
    print("WArmyView:RefreshBuff")
    print(data)
    local flash_enable = data[WBuffSign.Flash1] ~= nil or data[WBuffSign.Flash2] ~= nil
    self:SetFlashBuff(flash_enable)

    local lessen_enable = data[WBuffSign.Lessen]
    self:SetHeroLessen(lessen_enable)

    self.hero_title:Hide()
    for k,v in pairs(data) do
        if k ~= WBuffSign.Flash1 and k ~= WBuffSign.Flash2 and k ~= WBuffSign.Lessen then
            self:SetHeroTitle(v)
            break
        end
    end
end

function WArmyView:SetFlashBuff( enable )
    self.data.flash = enable
    print("WArmyView:SetFlashBuff")
    print(self.data)
    print(tostring(enable))
    if enable then
        if not self.flash then
            self.flash   = WArmyFlashList.new(2)
            self:UpdateData(self.data)
            local visible = self.node:IsVisible()
            self:SetVisible(visible)
            local parent = self.node:GetParent()
            if parent then
                self:SetParent(parent)
            end
        else
            self.flash:UpdateData(self.data)
        end
    else
        if self.flash then
            self.flash:Free()
        end
        self.flash = nil
    end
end

--称号相关
function WArmyView:SetHeroTitle( data )
    print("WArmyView:SetHeroTitle")
    print(data)
    if not data then
        self.hero_title:Hide()
        return
    end

    local label = wolf.UnitUIMgr:GetUINode(self.hero_title, "label")
    label:SetTextTemplate(data.intro)
    label:SetTextStr(data.name)

    local img_bg = wolf.UnitUIMgr:GetUINode(self.hero_title, "img_bg")
    img_bg:SetImageInfo(data.pic)

    --计算位置
    local size = label:GetSize()
    local pos = label:GetLocalPos()
    pos.x = pos.x + size.x / 2
    pos.y = pos.y + size.y / 2 + 5
    img_bg:SetAnchorPoint(cc.p(0.5,0.5))
    img_bg:SetLocalPos(pos)
    self.hero_title:Show()
end
