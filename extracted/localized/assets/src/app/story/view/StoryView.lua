local StoryView = class("StoryView")
--剧情UI方式:
--对白剧情：人物-文字框 
--事件剧情：图片-文字框

local StoryPath = "Data/Art/UI_new/gut/"
local StoryFile = "Data/Art/UI_new/gut/gut.module"
local ChptFile  = "Data/Art/UI_new/show/show_chapter_bg.module"

function StoryView:Allow()
    --缘分加成UI
    self.fatelist  = {}
    --剧情数据
    self.storyitem = {}
    --播放完毕
    self.storyover = true
    --剧情大图
    self.storyplist= nil
    --剧情是否被显示出来
    self.storydisplay=false
end

function StoryView:ctor()
    self:Allow()
    
    self.rootview = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/story.layout", true)
    wolf.UnitUIMgr:GetInstance():ShowUI(self.rootview)
    wolf.UnitUIMgr:GetInstance():ToTop(self.rootview)
    
    --章节
    self.storychpr  = wolf.UnitUIMgr:GetUINode(self.rootview, "storychapter")

    --英雄秀
    self.storyhero  = wolf.UnitUIMgr:GetUINode(self.rootview, "storyhero")

    --打字版
    self.storyfmbg  = wolf.UnitUIMgr:GetUINode(self.rootview, "storyframebg")
    self.storyfm    = wolf.UnitUIMgr:GetUINode(self.rootview, "storyframe")

    --飙血
    self.storyefct  = wolf.UnitUIMgr:GetUINode(self.rootview, "storyefct")

    --事件
    self.storyevtbg = wolf.UnitUIMgr:GetUINode(self.rootview, "storyevtbg")
    self.storyevt   = wolf.UnitUIMgr:GetUINode(self.rootview, "storyevt")

    --旁白剧情
    self.storychge    = wolf.UnitUIMgr:GetUINode(self.rootview, "storychange")
    self.storychgebg  = wolf.UnitUIMgr:GetUINode(self.rootview, "storychangebg")
    
    self.ivbg       = wolf.UnitUIMgr:GetUINode(self.rootview, "bg/ivbg")
    self.plname     = wolf.UnitUIMgr:GetUINode(self.storyfmbg, "lbname")

    self.coverbtn   = wolf.UnitUIMgr:GetUINode(self.rootview, "coverbtn/btn")
    self.rootview:SetVisible(false)
end

--释放
function StoryView:Free()
    self:Allow()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/story.layout")
end

--显示剧情
function StoryView:Show(storyitem,callback,args)
    if storyitem.name == "%s" then
        --目前只支持动态英雄
        print("动态英雄:"..args)
        local heroData = HeroConfig.GetHeroDataByID(args)
        storyitem.name = Utils.GetString("juqingName_"..heroData.hero_name)
        storyitem.cid  = args
    end

    self.storyover = false
    self.storyitem = storyitem
    self:SetTypeVisible(storyitem.type)
    self:PlaySound()

    --1.背景插图
    if storyitem.rtbg then
        UIbg.SetBG(self.ivbg,StoryFile,storyitem.rtbg)
        self.ivbg:Show()
    else
        self.ivbg:Hide()
    end

    --2.剧情类型
    if storyitem.type == StoryMgr.TALK then
        self:UpdateFrame(storyitem)
        self:UpdateHero(storyitem)
        self:ShowAction(storyitem)
    end
    if storyitem.type == StoryMgr.EVENT then
        self:UpdateFrame(storyitem)
        self:UpdateEvent(storyitem)
        self:ShowAction(storyitem)
    end

    if storyitem.type == StoryMgr.CHPT then
        self:UpdateChpt(storyitem)
    end

    if storyitem.type == StoryMgr.TRAN then
        self:UpdateTran(storyitem)
    end

    self.coverbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if storyitem.type == StoryMgr.CHPT or storyitem.type == StoryMgr.TRAN then
            self:CloseSound()
            callback()
            return
        end

        if self.storyover then
            if self.effect then
                self.effect:UnActive()
                self.effect = nil
            end
            self:CloseSound()
            TrackerMgr.SendClickStoryEvent()
            callback()
        else
            self.typer:Stop()
            self:TyperPlayOver()
        end
    end)

    self.rootview:SetVisible(true)
    self.coverbtn:SetVisible(true)
    wolf.UnitUIMgr:GetInstance():ToTop(self.rootview)

    --特殊情况(在开场秀中跳过需要最高层级)
    STeachMgr.ShowJumpToTop()
    --
    if not self.storydisplay and GuideMgr.inGuide then
        GuideMgr.gwaiting.Hide(false)
        self.storydisplay = true
    end
end

--显示剧情
function StoryView:Close()
    --
    if self.storydisplay then
        GuideMgr.gwaiting.Show(false, true)
        self.storydisplay = false
    end
    --
    self.rootview:SetVisible(false)
    self.coverbtn:SetVisible(false)
    self.coverbtn:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    self:RemovePlist()

    UICreature.Release("StoryView")
    self:CloseSound()
end

--设置类型UI的可见
function StoryView:SetTypeVisible(tag)
    self.storyfmbg:SetVisible(false)
    self.storyfm:SetVisible(false)
    self.storyhero:SetVisible(false)
    self.storychpr:SetVisible(false)
    self:SetStoryChgVisible(false)
    self:SetStoryEvtVisible(false)

    if tag == StoryMgr.TALK then
        self.storyfmbg:SetVisible(true)
        self.storyfm:SetVisible(true)
        self.storyhero:SetVisible(true)
    end
    if tag == StoryMgr.EVENT then
        self:SetStoryEvtVisible(true)
        self.storyfmbg:SetVisible(true)
        self.storyfm:SetVisible(true)
    end
    if tag == StoryMgr.CHPT then
        self.storychpr:SetImageFileInfo(ChptFile)
        self.storychpr:SetImageInfo("show_chpater_bg")
        self.storychpr:SetVisible(true)
    end
    if tag == StoryMgr.TRAN then
        self:SetStoryChgVisible(true)
    end
end

--更新对话框
function StoryView:UpdateFrame(storyitem)
    wolf.UnitUIMgr:GetUINode(self.storyfmbg,"lbname/name"):SetTextStr(storyitem.name)
    self.ivarrow = wolf.UnitUIMgr:GetUINode(self.storyfmbg, "ivarrow")
    self.ivarrow:SetWorldPos(cc.p(wolf.SystemData:GetScreenW()-75,20))
    self.ivarrow:Hide()
    self.ivarrow:RemoveAllAction()
    

    if storyitem.pos == 1 then
        self.plname:SetLocalPos(cc.p(100,91))
    else
        self.plname:SetLocalPos(cc.p(984,91))
    end

    local rt = self.storyfm:GetChildByName("richtext")
    local r_size = rt:GetSize()
    r_size.x = r_size.x - 10
    r_size.y = r_size.y
    storyitem.ctn = Utils.GetStrToolInstance().richTextAdapter(storyitem.ctn,r_size)
    rt:SetTextStr(storyitem.ctn)

    self.typer = rt:GetRichText()
    self.typer:SetInterval(0.05)
    self.typer:Start()
    
    self.typer:AddEventLua(Evt.Evt_Core_Typer_Finish, function ()
        self:TyperPlayOver()
    end)
end

--打字机播放完毕
function StoryView:TyperPlayOver()
    local fm = self.ivarrow:GetLocalPos()
    local to = cc.pAdd(fm,cc.p(-10,0))
    local a = wolf.DoMoveTo:Create(0.8, to)
    local b = wolf.DoMoveTo:Create(0.8, fm)
    self.ivarrow:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
    self.ivarrow:Show()   
    self.storyover = true
end

--更新英雄
function StoryView:UpdateHero(storyitem)
    local herolist = {}
    wolf.UnitUIMgr:GetUINode(self.storyfmbg,"lbname"):Show()
    herolist[1] = wolf.UnitUIMgr:GetUINode(self.storyhero, "panel1")
    herolist[2] = wolf.UnitUIMgr:GetUINode(self.storyhero, "panel2")
    herolist[3] = wolf.UnitUIMgr:GetUINode(self.storyhero, "panel3")
    herolist[3]:SetLocalPos(cc.p(WViewMgr.Width/WViewMgr.Scale, 0))

    for idx, view in pairs(herolist) do
        if storyitem.pos == idx then
            view:SetLocalColor(cc.c4b(255, 255, 255, 255))
            UICreature.Set("StoryView", view, false, storyitem.cid, nil, idx ~= 3, nil, true)

            --英雄状态
            if storyitem:IsHeroDie() then
                view:SetLocalDeltaColor(cc.c4b(150, 50, 50, 255))
                UICreature.Stop("StoryView", view)
            end
            --飙血
            if storyitem.effect then
                self:PlayEffect(storyitem.effect)
                self:DieAction(view,idx ~= 3)
            end
            view:Show()

            local scale = WViewMgr.Height / 750 
            view:SetLocalScale(cc.p(scale / WViewMgr.Scale,scale / WViewMgr.Scale))
        else
            view:SetLocalColor(cc.c4b(122, 122, 122, 255))
            view:Hide()
        end   
    end
end

--播放特效:飙血
function StoryView:PlayEffect(name)
    self.effect = display.newAction()
    self.effect:NotReleaseByParent()
    self.effect:SetFileInfo(string.format("Data/Art/Action/%s.action",name))
    self.effect:SetAction(name)
    self.effect:Play()
    self.storyefct:AddChild(self.effect)
end

--播放死亡动作
function StoryView:DieAction(node,isleft)
    local a = isleft and cc.p(-20,-20) or cc.p(20,-20)
    local b = isleft and cc.p(20,20)   or cc.p(-20,20)
    local c = wolf.DoMoveBy:Create(0.1, a)
    local d = wolf.DoMoveBy:Create(0.1, b)
    node:RunAction(wolf.DoSequence:Create(c,d))
end

--更新事件
function StoryView:UpdateEvent(storyitem)
    local ivevt   = wolf.UnitUIMgr:GetUINode(self.storyevtbg, "ivevt")
    local lbtitle = wolf.UnitUIMgr:GetUINode(self.storyevt, "lbtitle")

    if not storyitem.name then
        lbtitle:Hide()
    else
        lbtitle:Show() 
        lbtitle:SetTextStr(storyitem.name)
    end

    ivevt:SetImageFileInfo(StoryPath.."gut.module")
    ivevt:SetImageInfo(storyitem.cid)
    self.storyplist = StoryPath..storyitem.cid..".plist"
    wolf.UnitUIMgr:GetUINode(self.storyfmbg,"lbname"):Hide()
end

--删除剧情大图plist
function StoryView:RemovePlist()
    if self.storyplist then
        wolf.FrameMgr:GetInstance():RemoveFile(self.storyplist)
    end
    self.storyplist = nil
end


--更新章节
function StoryView:UpdateChpt(storyitem)
    local ivname = wolf.UnitUIMgr:GetUINode(self.storychpr, "title1")
    ivname:SetTextStr(storyitem.ctn)
end

--更新事件
function StoryView:UpdateTran(storyitem)
    local ivname = wolf.UnitUIMgr:GetUINode(self.storychge, "title1")
    ivname:SetTextStr(storyitem.ctn)
end

function StoryView:PlaySound()
    if self.storyitem.sound ~= nil and string.len(self.storyitem.sound) > 0 then
        print("XP:playstorysound:"..self.storyitem.sound)
        AudioMgr.PlaySound("story/"..self.storyitem.sound)
    end
end

function StoryView:CloseSound()
    if self.storyitem and self.storyitem.sound ~= nil and string.len(self.storyitem.sound) > 0 then 
        print("XP:closestorysound:"..self.storyitem.sound)
        AudioMgr.StopSound("story/"..self.storyitem.sound)
    end
end

-- action的含义:
-- a:对象列表（UI）
--     1.事件
--     2.英雄1
--     3.英雄2
--     4.英雄3
--     5.迷雾
    
-- b:动作列表
--     1.自下而上(事件)
--     2.自上而下(事件)
--     3.从左往右(事件)
--     4.从右往左(事件)
--     5.放大    (事件)
--     6.缩小    (事件)
--     7.分散    (迷雾)
--     8.聚合    (迷雾)
--     9.定位    (迷雾)
--     10.灰态   (英雄)
function StoryView:ShowAction(storyitem)
    local act    = nil
    self.evtact  = true

    local function DoAction(action)
        local ret = string.split(action , "-")
        --迷雾
        if tonumber(ret[1]) == 5 then
            if action == "5-7" then
                WFogMgr.PlayFogAction(WFogMgr.FOGOUT)
            end
            if action == "5-8" then
                WFogMgr.PlayFogAction(WFogMgr.FOGIN)
            end
        end
    end

    if storyitem.act then
        local actions = string.split(storyitem.act,",")
        for k,action in pairs(actions) do
            DoAction(action)
        end
    end
end

--设置剧情插字visible
function StoryView:SetStoryChgVisible(state)
    self.storychge:SetVisible(state)
    self.storychgebg:SetVisible(state)
end

--设置事件
function StoryView:SetStoryEvtVisible(state)
    self.storyevt:SetVisible(state)
    self.storyevtbg:SetVisible(state)
end

return StoryView

