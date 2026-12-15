--单条引导
local GuideItem = class("GuideItem")

function GuideItem:ctor(item,ref,cb)
    self.tid   = item.tid or -1
    --资源
    self.path  = item.resc.path
    --页面
    self.page  = item.resc.page
    --节点
    self.bone  = item.bone
    --绑点
    self.binds = item.binds
    --提示气泡方向
    if item.dirc_tips == nil then
        self.dirc_tips = 1
    else
        self.dirc_tips = item.dirc_tips
    end
    --手指方向
    if item.dirc_hand == nil then
        self.dirc_hand = 3
    else
        self.dirc_hand = item.dirc_hand
    end
    --结束点
    self.key   = item.key
    --内容
    self.ctn   = item.ctn
    --关闭
    self.ref   = ref
    --btn
    self.btn   = nil
    --btn func
    self.btn_func = nil
    --动作
    self.act   = item.act or 0
    --延迟
    self.dly   = item.dly or 0
    --引导偏移
    self.ofs   = item.ofs or cc.p(0,0)
    --对话偏移
    self.offset_tips = item.offset_tips or cc.p(80, 20)
    --状态
    self.stt   = false
    --迷雾
    self.story = item.story
    --遮罩
    if item.cover ~= nil then
        self.cover = item.cover
    else
        self.cover = true
    end
    --处理(操作对象:城市据点)
    self.world   = item.world
    --前置
    self.pre   = item.pre or false
    --来源
    self.to    = item.to or nil
    --关闭回调
    self.cb    = cb
    --回调动作
    self.cbTag = item.call_back or nil
    --点击回调
    self.click = nil
    --配音
    self.sound = item.sound or nil

    --是否拖动模式
    self.isdrag= item.isdrag
    --拖动到的位置
    self.dragto= item.dragto
    --拖动动画的延迟时间
    self.dragdt= item.dragdt

    --是否刷新
    self.update= item.update or false
    self.update_pos = nil
    --是否隐藏光圈和小手
    if item.hide ~= nil then
        self.hide = item.hide
    else
        self.hide = false
    end

    --是否引导进入了战斗
    self.battle      = item.battle
    --是否开始显示引导
    self.delay_timer = nil
    --事件
    self.evt = item.evt or nil
end

function GuideItem:Show()
    if self.story then
        StoryMgr.Close()
        StoryMgr.Show(self.story,function()
            self:Guide()
        end)
    else
        self:Guide()
    end
end

function GuideItem:Close(is_complete)
    if is_complete == nil then
        is_complete = false
    end
    --
    if self.delay_timer ~= nil then
        self.delay_timer:TimerOver()
        self.delay_timer = nil
    end
    if self.retry_timer ~= nil then
        self.retry_timer:TimerOver()
        self.retry_timer = nil
    end
    self._retry_count = 0
    --
    if self.stt then
        self.stt = false
        if self.ref then
            if is_complete then
                self.ref:DriveIdx(self.cover)
            end
        end

        if self.sound ~= nil then
            AudioMgr.StopSound(self.sound)
        end

        GuideMgr.gdview:Close(self.cover)
        GuideRes.SetMovable(self.page,true)
    end
    --
    if self.btn_func ~= nil then
        self.btn:RemoveEventLuaMult(Evt.Evt_Core_UI_PushButton_Click, self.btn_func)
        self.btn_func = nil
    end

    if self.battle ~= nil and self.battle then
        GuideMgr.inbattleguide = true
    end

    GuideMgr.lastguide = nil
end

function GuideItem:FixRectToLogicalSize()
    -- 64-bit renderer AABB uses the visual (image) size, which can be larger than the
    -- logical button size; that pushed the ring/finger up-right. Use logical size instead.
    if self.path[1] == GuideRes.USERDEF or not self.btn or not self.btn.GetSize then return end
    local sz = self.btn:GetSize()
    if not sz or not sz.x or sz.x <= 1 or sz.y <= 1 then return end
    local smin = wolf.SystemData:GetScaleMin()
    local minSide = 50 / smin
    local w = math.max(sz.x, minSide)
    local h = math.max(sz.y, minSide)
    if self.rt.w > w + 2 then self.rt.w = w end
    if self.rt.h > h + 2 then self.rt.h = h end
end

function GuideItem:UpdatePos()
    if self.update and self.btn then
        local rect = nil
        local pos = nil
        if self.path[1] == GuideRes.USERDEF then
            rect,self.click = (self.path[2])()
            pos = cc.p(rect.x + rect.w * 0.5, rect.y + rect.h * 0.5)
        else
            rect = self.btn:GetAABBRect()
            pos = cc.p(rect.x + rect.w * 0.5, rect.y + rect.h * 0.5)
        end
        
        local need_update = false
        if self.update_pos == nil then
            need_update = true
        else
            if pos.x ~= self.update_pos.x or pos.y ~= self.update_pos.y then
                need_update = true
            end
        end

        if need_update then
            self.rt = rect
            self.update_pos = pos

            self.rt.x = (self.rt.x)/wolf.SystemData:GetScaleMin() + self.ofs.x
            self.rt.y = (self.rt.y)/wolf.SystemData:GetScaleMin() + self.ofs.y
            self.rt.w = (self.rt.w > 50 and self.rt.w or 50)/wolf.SystemData:GetScaleMin()
            self.rt.h = (self.rt.h > 50 and self.rt.h or 50)/wolf.SystemData:GetScaleMin()
            self:FixRectToLogicalSize()

            GuideMgr.gdview:UpdatePos(self)
        end
    end
end

function GuideItem:Guide(iswar)
    local function ShowView()
        if self.path[1] == GuideRes.CODE then
            AppUser.DoSafeFunc(function ( ... )
                self.btn = (self.path[2])()
            end)
            if AppUser.GetLuaError() ~= nil then
                self.btn = nil
            end
            if self.btn then
                self.rt = self.btn:GetAABBRect()
            end
        end

        if self.path[1] == GuideRes.LAYOUT then
            self.btn = UIHelper.GetUINodeByLayout(self.path[2], self.path[3])
            if self.btn then
                self.rt = self.btn:GetAABBRect()
            end
        end

        if self.path[1] == GuideRes.TEMPLATE then
            local node = UIHelper.GetUINodeByLayout(self.path[3],self.path[4])
            self.btn = UIHelper.GetUINodeByBox(self.path[2],node,self.path[5],self.path[6])
            if self.btn then
                self.rt = self.btn:GetAABBRect()
            end
        end

        self.click = nil
        if self.path[1] == GuideRes.USERDEF then
            self.rt,self.click = (self.path[2])()
            self.btn = wolf.UnitUIMgr:CreateUITemplate("world_btn_template", true)
            if self.btn then
                UIHelper.SetUISize(self.btn, self.rt.w/wolf.SystemData:GetScaleMin(), self.rt.h/wolf.SystemData:GetScaleMin())
            end
        end

        if self.path[1] == GuideRes.CITY then
            local cid,aid = WCityMgr.GetSearchCity()
            if cid ~= 0 then
                local wcity = WCityMgr.GetCityById(cid)
                self.btn = wcity:GetGuideBtn()
            end
        end

        if not self.btn then
            self._retry_count = (self._retry_count or 0) + 1
            if self._retry_count <= 8 then
                self.retry_timer = Utils.Delay(function()
                    self.retry_timer = nil
                    ShowView()
                end, 0.2)
                return
            end
            -- 埋点
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.GuideError)
            GuideMgr.gwaiting.Hide(true)
            GuideMgr.errorview:Show("guide_error_logout")
            return
        else
            self._retry_count = 0
            -- 如果引导恢复了，关闭可能存在的错误提示。
            GuideMgr.errorview:Close(true)
        end

        self.rt.x = (self.rt.x)/wolf.SystemData:GetScaleMin() + self.ofs.x
        self.rt.y = (self.rt.y)/wolf.SystemData:GetScaleMin() + self.ofs.y
        self.rt.w = (self.rt.w > 50 and self.rt.w or 50)/wolf.SystemData:GetScaleMin()
        self.rt.h = (self.rt.h > 50 and self.rt.h or 50)/wolf.SystemData:GetScaleMin()
        self.update_pos = nil
        self:FixRectToLogicalSize()
        -- GLog("引导信息:",self.btn:GetNodeName(),self.rt,self.btn:GetRect(),self.btn:GetLocalPos())

        --搜城
        if self.tid == 12010 then
            local pos = WViewMgr.GetNodePos(WCityMgr.GetSearchCityPos()) 
            self.dragto = cc.p(pos.x-self.rt.x-30,pos.y-self.rt.y-30)
        end

        --配音
        if self.sound ~= nil then
            AudioMgr.PlaySound(self.sound)
        end

        GuideMgr.gdview = require ("src.app.guide.GuideView").new()
        if self.path[1] == GuideRes.USERDEF then
            self.btn:SetLocalPos(cc.p(self.rt.x,self.rt.y))
            GuideMgr.gdview:AddBtn(self.btn)
        end

        GuideMgr.gdview:Show(self)
        GuideRes.SetMovable(self.page,false)
        self.stt = true

        if self.isdrag then
            -- do nothing.
            if self.evt ~= nil then
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.FTUE, self.evt)
            end
        else
            self.btn_func = self.btn:AddEventLuaMult(Evt.Evt_Core_UI_PushButton_Click,function()
                self:Close(true)
                if self.click then 
                    self.btn:LeaveParent()
                    self.btn:UnActive()
                    self.click() 
                end
                -- 回调动作
                if self.cb then self.cb() end
                if self.cbTag then GuideRes.DoCallback(self.cbTag) end
            end)
        end
    end

    local delay_time = 0.0
    delay_time = GuideRes.DoAction(self.act)
    delay_time = self.dly + delay_time
    self.delay_timer = Utils.Delay(
        function()
            self.delay_timer = nil
            ShowView()
        end, delay_time)
end

--战役引导
function GuideItem:WarShow(warcb)
    self.warcb = warcb
    self:Guide()
end

--战役引导
function GuideItem:WarClose()
    GuideMgr.gdview:Close()
    GuideRes.SetMovable(self.page,true)
    if self.warcb then self.warcb() end
end

return GuideItem
