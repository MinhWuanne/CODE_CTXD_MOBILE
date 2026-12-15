local UINewHeroView = class("UINewHeroView")

function UINewHeroView:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/new_hero_tip.layout")

    self.OFFSET = cc.p(635, 0)
    self.action_list = {}

    self.ui             = wolf.UnitUIMgr:GetUINode(self.layout, "layout")
    self.panel_share    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_share_btn")
    self.hero_info      = wolf.UnitUIMgr:GetUINode(self.ui, "hero_info")
    self.panel_bg       = wolf.UnitUIMgr:GetUINode(self.ui, "panel_bg")
    self.hero_1         = wolf.UnitUIMgr:GetUINode(self.ui, "hero_1")
    self.hero_2         = wolf.UnitUIMgr:GetUINode(self.ui, "hero_2")
    self.btn_click      = wolf.UnitUIMgr:GetUINode(self.ui, "btn_click")

    self.lbl_intro1 = wolf.UnitUIMgr:GetUINode(self.hero_info, "panel_location/lbl_intro")
    self.panel_type = wolf.UnitUIMgr:GetUINode(self.hero_info, "panel_location/panel_type")
    self.img_type   = wolf.UnitUIMgr:GetUINode(self.hero_info, "panel_location/panel_type/img_type")
    self.img_bg1    = wolf.UnitUIMgr:GetUINode(self.panel_bg, "img_bg1")
    self.img_bg2    = wolf.UnitUIMgr:GetUINode(self.panel_bg, "img_bg2")
    self.img_bg3    = wolf.UnitUIMgr:GetUINode(self.panel_bg, "img_bg3")
    self.img_name   = wolf.UnitUIMgr:GetUINode(self.hero_info, "img_name")
    self.lbl_name   = wolf.UnitUIMgr:GetUINode(self.img_name, "lbl_name")
    self.lbl_kill   = wolf.UnitUIMgr:GetUINode(self.hero_info, "lbl_kill")
    self.panel_skill= wolf.UnitUIMgr:GetUINode(self.hero_info, "panel_skill")
    self.icon_skill = wolf.UnitUIMgr:GetUINode(self.hero_info, "panel_skill/icon_skill")
    self.lbl_intro2 = wolf.UnitUIMgr:GetUINode(self.hero_info, "panel_skill/lbl_intro")
    self.rich_chip  = wolf.UnitUIMgr:GetUINode(self.hero_info, "rich_chip")
    self.btn_share  = wolf.UnitUIMgr:GetUINode(self.panel_share, "btn_share")
    --
    self.ui:Hide()
    self.panel_share:Hide()
    --
    self.btn_click:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PageMgr.CloseView)
    self.btn_share:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        local aptitude = Config.tHERO_ID[tostring(self.heroDef.hero_id)]["aptitude"]
        if tonumber(aptitude) >= 6 then
            --红将
            PageMgr.OpenView("src.app.share.view.ShareView", Common.Pack(nil), Common.Pack(3, self.champId, self.heroDef.name, aptitude, false))
        else
            PageMgr.OpenView("src.app.share.view.ShareView", Common.Pack(nil), Common.Pack(2, self.champId, self.heroDef.name, aptitude, false))
        end
    end)
end

function UINewHeroView:Start(champId, closeCallback, uiTitlePic, chip_num, hide_share)
    self.champId = champId
    self.closeCallback = closeCallback
    self.uiTitlePic = uiTitlePic
    self.chip_num = chip_num
    if not SdkMgr.CallGetShareEnable() or GuideMgr.inGuide then
        self.hide_share = true
    else
        self.hide_share = hide_share or false
    end

    self:_GetHeroInfo()
    --
    GuideMgr.CheckShow()
end

function UINewHeroView:Over()
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
    for _, action in ipairs(self.action_list) do
        wolf.DoActionMgr:GetInstance():RemoveAction(action)
    end

    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
    HeroConfig.ResetHeroConfig()
    if self.closeCallback then
        self.closeCallback()
    end
    --
    UICreature.Release("UINewHeroView")
end

function UINewHeroView:_GetHeroInfo(callback)
    local champId = self.champId

    local function Recv(evt_data)
        if self.champId ~= champId then return end

        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.heroDef = (require "src.app.drawCard.data.HeroDef").new()
            self.heroDef:SetData(recv_data.data)
            self:_UpdateUI()
            self:_RunAction()
            AudioMgr.PlaySound(AudioMgr.UISound.New_hero_show)
            if callback then callback() end
        end
    end
    Network.Send_A("hero@getAttr", {["champId"] = self.champId}, Recv) 
end

function UINewHeroView:_UpdateUI()
    local hero_name = HeroConfig.GetName(self.champId)
    local hero_pos  = HeroConfig.GetPos(self.champId)
    local hero_flipx= HeroConfig.GetFlipX(self.champId)
    -- UIPic.CreatePicMult(self.hero_1, PicType.hero, hero_name, cc.pAdd(hero_pos, self.OFFSET), hero_flipx)
    UICreature.Set("UINewHeroView", self.hero_1, false, self.champId, nil, true, self.OFFSET, true)
    UIPic.CreatePicMult(self.hero_2, PicType.hero, hero_name, cc.pAdd(hero_pos, self.OFFSET), hero_flipx)
    --
    self.lbl_intro1:SetTextStr(Config.tHERO_ID[tostring(self.heroDef.hero_id)]["extra_intro"])    
    self.img_type:SetImageInfo(Utils.GetHeroArms(self.heroDef.role, "icon_bingzhong_"))
    --
    local function GetBgByAptitude(prefix, aptitude)
        local aftfix = {"zi", "cheng", "hong", "jin","anjing","shenjiang"}
        return prefix .. aftfix[tonumber(aptitude)-3]
    end
    self.lbl_name:SetTextStr(self.heroDef.name)
    local color = Utils.GetColorByAptitude(Config.tHERO_ID[tostring(self.heroDef.hero_id)]["aptitude"])
    self.lbl_name:SetTextTemplate(string.format("new_%s2", color))
    self.img_name:SetImageInfo(GetBgByAptitude("texing_title_", Config.tHERO_ID[tostring(self.heroDef.hero_id)]["aptitude"]))
    self.img_bg1:SetImageInfo(GetBgByAptitude("texing_bg_", Config.tHERO_ID[tostring(self.heroDef.hero_id)]["aptitude"]))
    --
    local img_name = wolf.UnitUIMgr:GetUINode(self.hero_info, "img_name2")
    local lbl_name = wolf.UnitUIMgr:GetUINode(img_name, "lbl_name")
    img_name:SetImageInfo(GetBgByAptitude("texing_title_", Config.tHERO_ID[tostring(self.heroDef.hero_id)]["aptitude"]))
    lbl_name:SetTextStr(self.heroDef.name)
    lbl_name:SetTextTemplate(string.format("new_%s2", color))
    --
    local function GetKillInfo()
        -- 必殺技
        for _, v in ipairs(self.heroDef.skill_array) do
            if v.type == 1 then
                return v
            end
        end
        return nil
    end
    local skill_info = GetKillInfo()
    self.lbl_kill:SetTextStr(string.format(Utils.GetString("draw_card_kill_skill"), skill_info.name))
    UIicon.SetItem(self.icon_skill, UIicon.SoliderAttrSkillData(skill_info))
    self.lbl_intro2:SetTextStr(skill_info.intro)

    if self.chip_num then
        if ProductLine.UseNation == "Japan" then
            self.rich_chip:SetTextStr(string.format(Utils.GetString("draw_card_transform_chip_ex"), self.chip_num))
        else
            local html_str = Utils.GenerateHtmlStr({"draw_card_transform_chip_1", "new_common_wujiang", 28},
                                                    {self.chip_num, "new_green2", 28},
                                                    {"draw_card_transform_chip_2", "new_common_wujiang", 28})
            self.rich_chip:SetTextStr(html_str)
        end
    end
    --
    -- self:_PrepareAction()
end

function UINewHeroView:_RunAction()
    local function Callback1()
        --
        local img_guang = wolf.UnitUIMgr:GetUINode(self.ui, "img_guang")
        UIHelper.RunImageDB(img_guang, function() img_guang:Hide() end)
    end
    --
    local function Callback2()
        HeroConfig.PlaySound(self.champId)
    end
    --
    local function Callback3()
        if not self.hide_share then
            self.panel_share:Show()
        end
    end
    DoAction.RunAction(self.ui, DoActionConfig.new_hero_texing, {}, {Callback1, Callback2, Callback3})
end



--特效
function UINewHeroView:_PrepareAction()
end

--图片淡进到一半时候开始进行名字特效，名字特效显示完毕后开始显示信息移动特效，最后实现星级特效,然后上下移动
function UINewHeroView:_BegainAction()
    self.label_name:Show()
    -- self.img_hero_mask:Show()
    -- local fade_out = wolf.DoFadeOut:Create(0.6)
    -- self.img_hero_mask:RunAction(fade_out)

    --名字
    local acts = {}
    local durtion = 0.1 --名字缩小的时间
    local _value = 0.8  --名字缩小的比率
    local delay_time = 0.1 --名字背景显现的时间
    local scale = wolf.DoScaleTo:Create(durtion, _value)
    local delay = wolf.DoDelayTime:Create(delay_time)
    local bg_cal = wolf.DoCallFunc:Create(function ( )
            --名字背景
            local fade_in = wolf.DoFadeIn:Create(0.2)
            local name_other_cal = wolf.DoCallFunc:Create(function ( )
                --别称
                local fade_in = wolf.DoFadeIn:Create(0.2)
                local move_cal =  wolf.DoCallFunc:Create(function ( ... )
                    self:_MoveAction()
                end)
                local action = wolf.DoSequence:Create(fade_in,move_cal)
                self.img_name_other:RunAction(action)
            end
                )
            local action = wolf.DoSequence:Create(fade_in,name_other_cal)
            self.img_name_bg:RunAction(action)
        end)
    local seq = wolf.DoSequence:Create(delay,bg_cal)
    local spawn = wolf.DoSpawn:Create(scale, seq)
    acts[1] = spawn
    local reverse = wolf.DoScaleTo:Create(0.2, 1.0)
    acts[2] = reverse
    local action = wolf.DoSequence:Create(unpack(acts))
    self.label_name:RunAction(action)
    self:_RunFireDB()
end
--
function UINewHeroView:_MoveAction( )
    local acts = {}
    local move = wolf.DoMoveTo:Create(0.6,cc.p(-self.panel_infos:GetSize().x / 2,self.panel_infos:GetLocalPos().y))
    local easeMoveAction = wolf.DoEaseOut:Create(move, 2)    
    acts[1] = easeMoveAction
    local delay = wolf.DoDelayTime:Create(0.2)
    acts[2] = delay
    local star_cal = wolf.DoCallFunc:Create(function ( ... )
        -- self:SetStar(self.heroDef.star,true)
    end)
    acts[3] = star_cal
    local delay = wolf.DoDelayTime:Create(1.0)
    acts[4] = delay
    local over_cal = wolf.DoCallFunc:Create(function ( ... )
        self:_OverAction()
    end)
    acts[5] = over_cal
    local action = wolf.DoSequence:Create(unpack(acts))
    self.panel_infos:RunAction(action)
end

function UINewHeroView:_RunFireDB( )
    
    local delay = nil
    local cal = nil
    local unit = 0.062
    for i=4,16 do
        local fire_node = wolf.UnitUIMgr:GetUINode(self.fire, "img_fire_top_"..i)
        fire_node:RemoveAllAction()
        delay = wolf.DoDelayTime:Create(unit * (i))
        cal = wolf.DoCallFunc:Create(function (  )
            wolf.UnitUIMgr:GetUINode(self.fire, "img_fire_top_"..(i + 1)):Show()
        end)
        local action = wolf.DoSequence:Create(delay,cal)
        fire_node:RunAction(action)

        local fire_node = wolf.UnitUIMgr:GetUINode(self.fire, "img_fire_bottom_"..i)
        fire_node:RemoveAllAction()
        delay = wolf.DoDelayTime:Create(unit * (i))
        cal = wolf.DoCallFunc:Create(function (  )
            wolf.UnitUIMgr:GetUINode(self.fire, "img_fire_bottom_"..(i + 1)):Show()
        end)
        local action = wolf.DoSequence:Create(delay,cal)
        fire_node:RunAction(action)
    end
    self.fire:Show()
end

function UINewHeroView:_OverAction()
    self.fire:Hide()
    self:_NormalAction()
    -- self.img_hero_mask:Hide()
end

function UINewHeroView:_NormalAction(  )
    local img_light = wolf.UnitUIMgr:GetUINode(self.ui, "img_light")
    img_light:Show()
    local img_spark = wolf.UnitUIMgr:GetUINode(self.ui, "img_spark")
    img_spark:Show()
    local panel_hero = wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero")
    local offset = 3
    local durtion = 1
    local move = wolf.DoMoveTo:Create(durtion,cc.p(panel_hero:GetLocalPos().x,panel_hero:GetLocalPos().y - offset))
    local reverse = wolf.DoMoveTo:Create(durtion,cc.p(panel_hero:GetLocalPos().x,panel_hero:GetLocalPos().y))
    local seq = wolf.DoSequence:Create(move,reverse)
    local action = wolf.DoRepeatForever:Create(seq)
    panel_hero:RunAction(action)
end

--
function UINewHeroView:RunActionAP(node, action)
    local act = node:RunActionAP(action)
    table.insert(self.action_list, act)
    local function ActionOver()
        table.removebyvalue(self.action_list, act)
    end
    act:AddEventLua(Evt.Evt_Core_DoAction_Over, ActionOver)
end

return UINewHeroView