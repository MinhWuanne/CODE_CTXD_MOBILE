--部队View
WArmyFlashView = class("WArmyFlashView")

function WArmyFlashView:ctor(idx,percent)
    local path1 = "Data/Art/UI_new/world/world_city.plist"
    local path2 = "Data/Art/DragonBones/world/jiaodiquan/jiaodiquan.xml"
    self.node = display.newNode()
    self.node:NotReleaseByParent()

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

    

    -- --5.官职背景
    -- self.ivgz = display.newScale9()
    -- self.ivgz:SetFileInfo(path1)
    -- self.ivgz:SetFrame("world_city_name",{x = 30, y = 0, w = 40, h = 34})
    -- self.ivgz:SetContentSize(cc.p(150,25))
    -- self.ivgz:SetAnchorPoint(cc.p(0.5,0))
    -- self.ivgz:SetLocalPos(cc.p(0,100))
    -- self.ivgz:SetRenderLayer(5)
    -- self.node:AddChild(self.ivgz)

    -- --6.名字
    -- self.name = display.newText()
    -- self.name:SetAnchorPoint(cc.p(0.5,0))
    -- self.name:SetLocalPos(cc.p(0,85))
    -- self.name:SetRenderLayer(6)
    -- self.node:AddChild(self.name)

    -- --7.官职名字
    -- self.lbgz = display.newText()
    -- self.lbgz:SetLocalPos(cc.p(-10,112))
    -- self.lbgz:SetRenderLayer(7)
    -- self.node:AddChild(self.lbgz)

    -- --8.官职Icon
    -- self.mkgz = display.newFrame()
    -- self.mkgz:SetFileInfo(path1)
    -- self.mkgz:SetLocalPos(cc.p(60,114))
    -- self.mkgz:SetRenderLayer(8)
    -- self.node:AddChild(self.mkgz)

    -- --9.资源部队Icon
    -- self.ivresc1 = display.newFrame()
    -- self.ivresc1:SetLocalPos(cc.p(75,86))
    -- self.ivresc1:SetLocalScale(cc.p(0.45,0.45))
    -- self.ivresc1:SetRenderLayer(9)
    -- self.ivresc1:SetFileInfo("Data/Art/UI_new/world/world_city.plist")
    -- self.ivresc1:SetFrame("btn_zhucheng_caozuo")
    -- self.node:AddChild(self.ivresc1)

    -- --10.资源部队Bg
    -- self.ivresc2 = display.newFrame()
    -- self.ivresc2:SetLocalPos(cc.p(75,86))
    -- self.ivresc2:SetLocalScale(cc.p(0.25,0.25))
    -- self.ivresc2:SetRenderLayer(10)
    -- self.node:AddChild(self.ivresc2)

    -- --10.组队标志
    -- self.zdmark = display.newFrame()
    -- self.zdmark:SetLocalPos(cc.p(-45,85))
    -- self.zdmark:SetFileInfo("Data/Art/UI_new/world/world_army.plist")
    -- self.zdmark:SetLocalScale(cc.p(0.8,0.8))
    -- self.zdmark:SetRenderLayer(11)
    -- self.node:AddChild(self.zdmark)

    -- --军团将军
    -- self.jtjjbg = display.newScale9()
    -- self.jtjjbg:SetFileInfo(path1)
    -- self.jtjjbg:SetFrame("gongchengzhan_zhanlingchengchi_jindu_bg",{x = 40, y = 0, w = 32, h = 62})
    -- self.jtjjbg:SetContentSize(cc.p(173,70))
    -- self.jtjjbg:SetAnchorPoint(cc.p(0.5,0))
    -- self.jtjjbg:SetLocalPos(cc.p(0,95))
    -- self.jtjjbg:SetRenderLayer(12)
    -- self.jtjjbg:SetVisible(false)
    -- self.node:AddChild(self.jtjjbg)

    -- --军团名字
    -- self.jtmzlb = display.newText()
    -- self.jtmzlb:SetLocalPos(cc.p(0,132))
    -- self.jtmzlb:SetRenderLayer(13)
    -- self.jtmzlb:SetVisible(false)
    -- self.node:AddChild(self.jtmzlb)

    self.office  = false
    self.panel   = nil
    self:SetVisible(false)
    self.idx = idx - 1
    self.target_alpha = percent * 255
end

--添加父节点
function WArmyFlashView:SetParent(parent)
    -- self.ivmark:Stop()
    -- self.ivmark:Hide()
    parent:AddChild(self.node)   
end

--离开父节点
function WArmyFlashView:LeaveParent()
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
end

--更新数据
function WArmyFlashView:UpdateData(data)
    --更新英雄
    local state = data.state == WTag.UNIT_MOVE and WArmyModel.MOVE or WArmyModel.IDLE
    self.hero:SetFileInfo(WResMgr.GetHeroActionFile(data.mainGeneralPic))
    self:SetHeroAction(data.dir,state,false)

    -- self:UpdateName(data)
    -- self:UpdateGZ(data)

    -- -- if data.select then
    -- --     self:SelectHero(data.select)
    -- -- end
   
    -- if data.officialLevel == WTag.OFFICE_GW then
    --     self.mkgz:SetFrame("shijie_icon_guowang")
    -- end
    -- if data.officialLevel == WTag.OFFICE_ZYP or data.officialLevel == WTag.OFFICE_FYP then
    --     self.mkgz:SetFrame("shijie_icon_yipin")
    -- end
    -- if data.teamtp ~= WTag.TEAM_OUT then
    --     self.zdmark:SetVisible(true)
    --     self.zdmark:SetFrame(data.teamtp == WTag.TEAM_LEAD and "zudui_icon_duizhang" or "zudui_icon_duiyuan")
    -- else
    --     self.zdmark:SetVisible(false)
    -- end
    -- self:UpdateLegionName(data.legionLead,data.legionName)
end

--设置部队team标记
function WArmyFlashView:SetTeamVisible(visible)
    if self.zdmark then
        self.zdmark:SetVisible(visible)
    end
end 

--更新部队位置(pos:本地坐标)
function WArmyFlashView:UpdatePos(posInfo)
    if not posInfo or not posInfo.idx then
        return
    end
    
    local idx = posInfo.idx - self.idx
    local road = posInfo.road
    local per = posInfo.per
    local pos = cc.pSub(road[math.max(1,idx + 1)], road[math.max(1,idx)])
    local dir = Utils.GetDir(pos.x, pos.y)
    pos = cc.pAdd(road[math.max(1,idx)], cc.pMul(pos, per))
    -- local last_pos = self.node:GetLocalPos()
    -- local dis = cc.p (0,0)
    -- if (last_pos.x ~= 0 and last_pos.y ~= 0) and pos.x ~= last_pos.x and pos.y ~= last_pos.y then
    --     if pos.x > last_pos.x then
    --         dis.x = 1
    --     elseif pos.x < last_pos.x then
    --         dis.x = -1
    --     end
    --     if pos.y > last_pos.y then
    --         dis.y = 1
    --     elseif pos.y < last_pos.y then
    --         dis.y = -1
    --     end
    -- end

    -- pos.x = pos.x + (10 * dis.x) / 2
    -- pos.y = pos.y + (10 * dis.y) / 2
    self.node:SetLocalPos(pos)
end 

--设置部队名称
function WArmyFlashView:UpdateName(data)
    -- local msg  = ""
    -- local attr = self.name:GetTextData()
    -- if data.isSelf == true then
    --     attr:SetFontTemplate("new_talk2")
    --     msg = data.mainGeneralName..Utils.GetString("hero_formation_army")
    -- else
    --     attr:SetFontTemplate("new_"..Utils.GetForceName(data.force))
    --     msg = Utils.GetString(Utils.GetAreaName(data.force)).."·"..(data.playerName or "")
    -- end
    -- local width = string.len(msg)*20/3+40
    -- self.ivbg:SetContentSize(cc.p(width,25))
    -- self.zdmark:SetLocalPos(cc.p(10-width/2,85))
    -- attr:SetFontSize(20)
    -- attr:SetText(msg)
    -- self.name:SetText(attr)

    -- if data.type == WTag.UNIT_RESC then
    --     self.name:SetLocalPos(cc.p(-10,85))
    --     width = string.len(msg)*20/3+60
    --     self.ivbg:SetContentSize(cc.p(width,25))
    --     self.zdmark:SetLocalPos(cc.p(10-width/2,85))

    --     self.ivresc2:SetFileInfo(UIicon.GetFile(data.restype))
    --     self.ivresc2:SetFrame(data.respic)
    --     self.ivresc1:Show()
    -- else
    --     self.name:SetLocalPos(cc.p(0,85))
    --     self.ivresc1:Hide()
    -- end
end

function WArmyFlashView:SetNameVisible(state)
    if self.name then
        self.name:SetVisible(state)
        self.ivbg:SetVisible(state)
    end
end

--设置官职名称
function WArmyFlashView:UpdateGZ(data)
    -- if data.officialNick == nil or data.officialNick == "" then 
    --     self.office = false
    --     self:SetGZVisible(false)
    --     return 
    -- end

    -- self.office = true
    -- self:SetGZVisible(true)
    -- local attr  = self.lbgz:GetTextData()
    -- attr:SetFontSize(20)
    -- if WGroupMgr.IsInEpt() == true and WKfyzMgr.IsInDef() == false then
    --     attr:SetFontTemplate("new_huangjin")
    -- else
    --     attr:SetFontTemplate("new_"..Utils.GetForceName(data.force))
    -- end
    -- attr:SetText(data.officialNick)
    -- self.lbgz:SetText(attr)
end

--设置军团名称
function WArmyFlashView:UpdateLegionName(legionLead,legionName)
    -- if legionLead ~= true then 
    --     self.jtmzlb:SetVisible(false)
    --     self.jtjjbg:SetVisible(false)
    -- else
    --     self.jtmzlb:SetVisible(true)
    --     self.jtjjbg:SetVisible(true)

    --     local attr = self.jtmzlb:GetTextData()
    --     attr:SetFontSize(25)
    --     attr:SetFontTemplate("new_biaoti_3")
    --     attr:SetText(legionName)
    --     self.jtmzlb:SetText(attr)
    -- end
end

--设置特效(突进特效)
function WArmyFlashView:SetDartEffect(data,callback)
    self:StartFlash()
end

--添加疾行令特效
function WArmyFlashView:SetSpeedEffect(data)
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
end

--删除疾行令特效
function WArmyFlashView:DelSpeedEffect()
   if self.speedeft then
        self.speedeft:Stop()
        self.speedeft:RemoveAllAction()
        self.speedeft:UnActive()
        self.speedeft = nil
   end
end



--设置节点名字
function WArmyFlashView:SetNodeName(name)
   self.hero:SetNodeName(name)
end

--设置英雄状态(移动|等待)
function WArmyFlashView:SetHeroAction(dir, state)
    dir = self.dir or dir
    if dir == 0 then return end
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

    --设置幻影开关
    if WArmyModel.MOVE == state and not self.playing then
        self:StartFlash()
    elseif WArmyModel.IDLE == state and self.playing then
        self:StopFlash()
    end
end

function WArmyFlashView:FreePanel()
    if self.panel then
        self.ivmark:Stop()
        self.panel:RemoveAllAction()
        self.panel:ClearChild()
        self.panel:LeaveParent()
        self.panel:UnActive()
        self.panel = nil
    end
end

function WArmyFlashView:Free()
    self:FreePanel()
    if self.node then
        self.node:LeaveParent()
        self.node:UnActive()
        self.node = nil
    end
end

function WArmyFlashView:SetVisible(state)
    if state == true and not self.playing then
        state = false
    end

    -- self.ivmark:Stop()
    self.node:SetVisible(state)
    if state then
        self:SetGZVisible(self.office)
        -- self.ivmark:Play()
    end
end

function WArmyFlashView:SetHeroLight(isred)
    -- self.ivmark:Stop()
    -- if isred then
    --     self.ivmark:SetResData("jiaodiquan-red/jiaodiquan")
    -- else
    --     self.ivmark:SetResData("jiaodiquan/jiaodiquan")
    -- end
    -- self.ivmark:Play()
end
 
--设置官职是否可见
function WArmyFlashView:SetGZVisible(visible)
    -- self.ivgz:SetVisible(visible)
    -- self.lbgz:SetVisible(visible)
    -- self.mkgz:SetVisible(visible)
end
 
--加载英雄资源
function WArmyFlashView:LoadRes(data)
    if self.hero then
        local state = data.state == WTag.UNIT_MOVE and WArmyModel.MOVE or WArmyModel.IDLE
        self.hero:SetFileInfo(WResMgr.GetHeroActionFile(data.mainGeneralPic))
        self:SetHeroAction(data.dir,state,false)
    end
end

--加载英雄资源
function WArmyFlashView:FreeRes()
    if self.hero then
        self.hero:Stop()
        self.hero:SetResData("")
    end
end

--动画
function WArmyFlashView:SetFlashTime( time )
    if time and time < 0 then
        self:StopFlash()
        return
    end
    self.time = time
end

function WArmyFlashView:StartFlash( )
    if not self.time then
        return
    end
    self.node:RemoveAllAction()
    self.playing = true
    local alpha = 0
    local perTime = 0.25
    local add = self.target_alpha / (math.floor(self.time / perTime) - 1)
    self.node:SetLocalAlpha(alpha)
    self:SetVisible(true)
    local function UpdateAlpha(  )
        if alpha >= self.target_alpha then
            self.playing = false
            self:SetVisible(false)
            self.node:SetLocalAlpha(0)
            self:SetFlashTime(nil)
            return
        end
        alpha = alpha + add
        self.node:SetLocalAlpha(alpha)
        MainUI.DelayCal(UpdateAlpha,perTime,self.node)
    end
    
    MainUI.DelayCal(UpdateAlpha,perTime,self.node)
end


-- function WArmyFlashView:CheckFlashState( )
--     if self.playing then
--         self:StartFlash()
--     else
--         self:StopFlash()
--     end
-- end


function WArmyFlashView:StopFlash( )
    self.node:RemoveAllAction()
    self.node:SetLocalAlpha(0)
    self:SetVisible(false)
    self.playing = false
    self:SetFlashTime(nil)
end