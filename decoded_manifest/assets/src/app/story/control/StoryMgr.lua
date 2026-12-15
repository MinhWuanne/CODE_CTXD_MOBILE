StoryMgr = StoryMgr or {}
--剧情类型：对话、事件、章节、过渡
StoryMgr.TALK  = 1
StoryMgr.EVENT = 2
StoryMgr.CHPT  = 4
StoryMgr.TRAN  = 5

--英雄状态
StoryMgr.HEROSTATE = {}
StoryMgr.HEROSTATE.DIE = 1 --死亡

--首次进入世界
StoryMgr.F2World  = 10001
--不可攻击迷雾的剧情提示
StoryMgr.UnAtkFog = 10037
--不可攻击迷雾的等级不足提示
StoryMgr.LowLevel = 10153

--剧情的开关
StoryMgr.funcctr  = true
--剧情passlist
StoryMgr.passlist = {}

function StoryMgr.Init()
    --剧情配置<StoryItem>
    StoryMgr.storycfg = {}
    require "src.app.common.config.JuQingData"
    local storylist = JuQingData.info
    for key, item in pairs(storylist) do
        StoryMgr.storycfg[tonumber(item.id)] = (require "src.app.story.data.StoryItem").new(item)
    end
    --剧情UI
    StoryMgr.view = (require "src.app.story.view.StoryView").new()
    --当前Item
    StoryMgr.item = nil
end

function StoryMgr.Free()
    for k,storyitem in pairs(StoryMgr.storycfg) do
        storyitem:Free()
    end
    StoryMgr.passlist = {}
    StoryMgr.storycfg = {}
end

--显示对话
--id:剧情id, cb:播放完毕回调, complex:是否允许播放多次 args:支持英雄ID(动态英雄模板ID)
function StoryMgr.Show(id,cb,complex,args)
    if not StoryMgr.funcctr then cb() return end
    if StoryMgr.passlist[tonumber(id)] then
        if StoryMgr.view then
            StoryMgr.OnStoryOver() 
            StoryMgr.view:Close()
            StoryMgr.item = nil
        end
        if cb then cb() end 
        return 
    end
    local item,iscp = StoryMgr.GetCurStory(tonumber(id))
    if not iscp then
        StoryMgr.OnStoryOver() 
        StoryMgr.view:Close()
        StoryMgr.item = nil
        if cb then cb() end 
        return
    end
    StoryMgr.item = item
    StoryMgr.OnStoryBegin()
    StoryMgr.view:Show(item,function ()
        if StoryMgr.UnAtkFog ~= item.id and not complex then
            StoryMgr.passlist[item.id] = true
        end
        StoryMgr.Show(item.id+1,cb,complex,args)
    end,args)
end

function StoryMgr.Close()
    if StoryMgr.view then
        StoryMgr.view:Close()
    end
    StoryMgr.item = nil
end

--显示战役对话
function StoryMgr.WarShow(id,cb)
    local item,iscp = StoryMgr.GetCurStory(tonumber(id))
    if not iscp then 
        StoryMgr.view:Close()
        StoryMgr.item = nil
        if cb then cb() end 
        return
    end
    StoryMgr.item = item
    StoryMgr.view:Show(item,function ()
        StoryMgr.WarShow(item.id+1,cb)
    end)
end

--获取当前剧情Item
function StoryMgr.GetCurStory(id)
    local citem = StoryMgr.storycfg[id]
    if citem == nil then
        return nil,false
    end
    if StoryMgr.item == nil then
        return citem,true
    else
        if StoryMgr.item:isCouple(citem.idx) then
            return citem,true
        else
            return citem,false
        end    
    end
end

--当前是否有剧情显示
function StoryMgr.IsStoryInShow()
    local citem = StoryMgr.item
    if citem then
        return citem.stt
    end
    return false
end

--当前剧情显示开始
function StoryMgr.OnStoryBegin()
    if PageMgr.IsInWorldMgr() then
        WorldMgr.SetUIVisible(false)
    end
end

--当前剧情显示结束
function StoryMgr.OnStoryOver()
    if PageMgr.IsInWorldMgr() then
        WorldMgr.SetUIVisible(true)
    end
end


function SLog(key,value1,value2,value3,value4)
    -- WLog(key,value1,value2,value3)
end
