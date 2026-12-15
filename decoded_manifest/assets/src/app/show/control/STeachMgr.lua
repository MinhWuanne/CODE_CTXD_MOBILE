STeachMgr =  STeachMgr or {}
STeachMgr.cfg = {
    --点击襄阳
    [1] = {dirc = false,ctn = "story_chapter_talk1",fog = 10260,snd = "1"},
    --点击卡牌
    [2] = {dirc = false,ctn = "story_chapter_talk2",ofs = cc.p(-0,240),snd = "2"},
    --点击确认
    [3] = {dirc = false,ctn = "story_chapter_talk3",snd = "3"},
    --点击襄阳
    [4] = {dirc = false,ctn = "story_chapter_talk4",snd = "1"},
    --点击观战
    [5] = {dirc = false,ctn = "story_chapter_talk5",ofs = cc.p(-0,-90),snd = "4"},
    --点击突进城池
    [6] = {dirc = false,ctn = "story_chapter_talk6",snd = "6"},
    --点击突进按钮
    [7] = {dirc = false,ctn = "story_chapter_talk7",snd = "7"},
}

STeachMgr.JUMP1 = 1  --1、播放神兵天降特效后，屏幕右上方出现跳过按钮,玩家点击跳过按钮，直接进入攻城战       
STeachMgr.JUMP2 = 2  --2、  
STeachMgr.JUMP3 = 3  --3、小战斗开始的10秒以后，出现跳过按钮,玩家点击跳过按钮，直接回到世界 
STeachMgr.JUMP4 = 4  --3、小战斗开始的10秒以后，出现跳过按钮,玩家点击跳过按钮，直接回到世界         

GuideView = class("GuideView")
function GuideView:ctor()
    self.mainui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/teach.layout",true)

    self.rootview = wolf.UnitUIMgr:GetUINode(self.mainui,"mainview/panel")
    wolf.UnitUIMgr:GetUINode(self.mainui,"jumpview"):Hide()

    self.matelist = {} 
    self.btnlist  = {}
    for i=1,4 do
        self.matelist[i] = wolf.UnitUIMgr:GetUINode(self.rootview,"cm"..i)
        self.btnlist[i]  = wolf.UnitUIMgr:GetUINode(self.rootview,"btn"..i)
    end

    self.SW = math.floor(wolf.SystemData:GetScreenW()/wolf.SystemData:GetScaleMin())
    self.SH = math.floor(wolf.SystemData:GetScreenH()/wolf.SystemData:GetScaleMin())

    wolf.UnitUIMgr:GetInstance():ShowUI(self.mainui)
    wolf.UnitUIMgr:GetInstance():ToTop(self.mainui)

    self.rtalk = wolf.UnitUIMgr:GetUINode(self.rootview,"rtalk")
    self.rlbtalk = self.rtalk:GetChildByName("lbctn")
    self.ltalk = wolf.UnitUIMgr:GetUINode(self.rootview,"ltalk")
    self.llbtalk = self.ltalk:GetChildByName("lbctn")
    self.finger = wolf.UnitUIMgr:GetUINode(self.rootview,"ivFinger")
    self.tgbtn = wolf.UnitUIMgr:GetUINode(self.rootview,"tgbtn")

    self.rootview:Hide()
    self.finger:Hide()
    self.finger:LeaveParent()
    self.rootview:AddChildAt(self.finger,4)

    local armfile = "Data/Art/DragonBones/xinshouyindao/xinshouyindao.xml"
    self.amt1 = display.newDragonBones()
    self.amt1:SetFileInfo(armfile)
    self.amt1:SetDragonBones("quanquan/quanquan")
    self.rootview:AddChildAt(self.amt1,1)

    self.amt2 = display.newDragonBones()
    self.amt2:SetFileInfo(armfile)
    self.amt2:SetDragonBones("quanquanda/quanquanda")
    self.rootview:AddChildAt(self.amt2,2)
    self.amt2:Hide()

    self.amt3 = display.newDragonBones()
    self.amt3:SetFileInfo(armfile)
    self.amt3:SetDragonBones("shou/shou")   
    self.rootview:AddChildAt(self.amt3,3)
end

function GuideView:Show(guide)
    local ofs    = guide.ofs or cc.p(0,0)
    local width  = guide.rt.w + ofs.x
    local height = guide.rt.h + ofs.y

    local rect = {x=guide.rt.x+math.floor((guide.rt.w-width)/2),y=guide.rt.y,w=width,h=height}
    local data = {
        [1] = {anchor = cc.p(0,0), size = {self.SW, self.SH-(rect.y+rect.h)+5},pos = cc.p(0,rect.y+rect.h-5)},
        [2] = {anchor = cc.p(-1,0),size = {rect.x, rect.h}                  ,pos = cc.p(0,rect.y)},
        [3] = {anchor = cc.p(0,0), size = {self.SW-rect.x-rect.w, rect.h}   ,pos = cc.p(rect.x+rect.w,rect.y)},
        [4] = {anchor = cc.p(0,-1),size = {self.SW, rect.y+5}               ,pos = cc.p(0,0)}
    }

    for i=1,4 do
        self.matelist[i]:SetAnchorPoint(data[i].anchor) 
        UIHelper.SetUISize(self.matelist[i],data[i].size[1],data[i].size[2])
        self.matelist[i]:SetLocalPos(data[i].pos) 
        self.matelist[1]:SetVisible(guide.force)

        self.btnlist[i]:SetAnchorPoint(data[i].anchor) 
        UIHelper.SetUISize(self.btnlist[i],data[i].size[1],data[i].size[2])
        self.btnlist[i]:SetLocalPos(data[i].pos) 

        local function Click()
            self.amt2:Show()
            self.amt2:Play("quanquanda/quanquanda")
        end
        self.btnlist[i]:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,Click)
    end

    local pos = cc.p(rect.x+rect.w/2,rect.y+rect.h/2)
    if guide.ctn then
        if guide.dirc then
            self.ltalk:SetLocalPos(cc.pAdd(pos,cc.p(-350,20)))
            self.llbtalk:SetTextStr(Utils.GetString(guide.ctn))
        else
            self.rtalk:SetLocalPos(cc.pAdd(pos,cc.p(100,20)))
            self.rlbtalk:SetTextStr(Utils.GetString(guide.ctn))
        end
        self:SetTalkDirc(guide.dirc)
    else
        self:SetTalkDirc(nil)
    end
    
    self.amt1:SetLocalPos(pos)
    self.amt1:Play("shou/shou")

    self.amt3:SetLocalPos(pos)
    self.amt3:Play("quanquan/quanquan")

    self.amt2:SetLocalPos(pos)
    self.rootview:Show()
    wolf.UnitUIMgr:GetInstance():ToTop(self.mainui)
end

function GuideView:Close()
    self.rootview:Hide()
end

function GuideView:Free()
    if self.mainui then
        wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/teach.layout")
        self.mainui = nil
    end
end

function GuideView:SetTalkDirc(dirc)
    if dirc ~= nil then
        self.ltalk:SetVisible(dirc)
        self.rtalk:SetVisible(not dirc)
    else
        self.ltalk:SetVisible(false)
        self.rtalk:SetVisible(false)
    end
end


function STeachMgr.Init()
    STeachMgr.list   = {false,false,false,false,false,false,false}
end

function STeachMgr.Start()
    STeachMgr.gdview = GuideView.new()
end

function STeachMgr.Over()
    if STeachMgr.gdview then
        STeachMgr.gdview:Free()
    end
    STeachMgr.gdview = nil
end

function STeachMgr.Free()
    if STeachMgr.list then
        STeachMgr.list = nil
    end
end

function STeachMgr.IsOver()
    if STeachMgr.list then
        for k,v in pairs(STeachMgr.list) do
            if v == false then return false end
        end
    end
    return true
end

function STeachMgr.Show(btn,guideid,cb)
    if guideid == 1 or (guideid > 1 and STeachMgr.list[guideid-1] == true and STeachMgr.list[guideid] == false)  then
        local rt = btn:GetAABBRect()
        rt.x = rt.x/wolf.SystemData:GetScaleMin()
        rt.y = rt.y/wolf.SystemData:GetScaleMin()
        rt.w = rt.w/wolf.SystemData:GetScaleMin()
        rt.h = rt.h/wolf.SystemData:GetScaleMin()

        local data = STeachMgr.cfg[guideid] 
        data.rt = rt
        
        local lsn = nil
        lsn = btn:AddEventLuaMult(Evt.Evt_Core_UI_PushButton_Click,function()
            if string.len(data.snd) > 0 then
                AudioMgr.StopSound("story_start/"..data.snd)
            end
            STeachMgr.gdview:Close()
            btn:RemoveEventLuaMult(Evt.Evt_Core_UI_PushButton_Click, lsn)
            if cb then cb() end
        end)
        if data.fog then
            StoryMgr.Show(data.fog,function()
                STeachMgr.gdview:Show(data)
                if string.len(data.snd) > 0 then
                    AudioMgr.PlaySound("story_start/"..data.snd)
                end
            end)
        else
            STeachMgr.gdview:Show(data)
            if string.len(data.snd) > 0 then
                AudioMgr.PlaySound("story_start/"..data.snd)
            end
        end
        STeachMgr.list[guideid] = true
    end
end

function STeachMgr.UpdateTeach(guideid,state)
    if STeachMgr.list and STeachMgr.list[guideid] then
        STeachMgr.list[guideid] = state
    end
end

function STeachMgr.CloseJump()
    if STeachMgr.gdview and STeachMgr.gdview.mainui then
        wolf.UnitUIMgr:GetUINode(STeachMgr.gdview.mainui,"jumpview"):Hide()
    end
end

function STeachMgr.ShowJumpToTop()
    if STeachMgr.gdview and STeachMgr.gdview.mainui then
        wolf.UnitUIMgr:GetInstance():ToTop(STeachMgr.gdview.mainui)
    end
end

function STeachMgr.ShowJump(id,delay,callback)
    local function Run()
        if not STeachMgr.gdview then
            STeachMgr.gdview = GuideView.new()
        end
        local jumpview = wolf.UnitUIMgr:GetUINode(STeachMgr.gdview.mainui,"jumpview")
        jumpview:Show()
        if id == STeachMgr.JUMP3 then
            jumpview:SetLocalDeltaPos(cc.p(0,-140*wolf.SystemData:GetScaleMin()))
        end
        wolf.UnitUIMgr:GetInstance():ToTop(STeachMgr.gdview.mainui)
        local btnjump = wolf.UnitUIMgr:GetUINode(STeachMgr.gdview.mainui,"jumpview/story_jump/btnjump")
        btnjump:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        btnjump:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
            jumpview:Hide()
            if STeachMgr.JUMP1 == id then
                STeachMgr.list[2] = true 
                STeachMgr.list[3] = true
                STeachMgr.list[4] = true
                STeachMgr.list[5] = true
                STeachMgr.gdview:Close()
            end
            if callback then callback() end
        end)
    end
    if delay > 0 then
        Utils.Delay(Run,delay)
    else
        Run()
    end
end
