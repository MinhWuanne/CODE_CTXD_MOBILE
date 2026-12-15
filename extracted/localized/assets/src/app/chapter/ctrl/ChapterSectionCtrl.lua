local ChapterSectionCtrl = class("ChapterSectionData")

function ChapterSectionCtrl:ctor()
    self.chapterList = {}  -- 章节列表

    self.curSection = 0     -- 当前请求的section
    self.maxSection = 0     -- 当前最大的section
    self.preLoaded = false  -- 前一章节加载成功
    self.nextLoaded = false -- 后一章节加载成功
end

function ChapterSectionCtrl:Start()
    local function Response(args)
        self.type = args.type
        self.curSection = args.section
        self:ResponseChapter(self.type, self.curSection)
    end
    DoEvent.AddListenEvent(Evt.Evt_Chapter_Section_Info, Response)
end

function ChapterSectionCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Chapter_Section_Info)
end

function ChapterSectionCtrl:FindChapter(chapter_type, section)
    if 0 == section then return 0 end
    for i, c in pairs(self.chapterList) do
        if c.type == chapter_type and c.section == section then
            return i
        end
    end
    return 0
end

function ChapterSectionCtrl:ResponseChapter(chapter_type, section)
    local function OnRecvGetChapterInfo(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            local section_data = self:FormatSectionData(data)
            if section == 0 then
                self.curSection = section_data.section
            end
            self.maxSection = section_data.maxSection
            if not self.maxSection or self.maxSection == 0 then
                self.maxSection = self.curSection
            end

            if 1 == self.curSection then
                if section_data.canEnterNext then
                    self:RequestPreLoadSectionData(chapter_type, self.curSection+1, function()
                        -- DoEvent.ResponseEvent(Evt.Evt_Chapter_Section_Info, self.curSection)
                    end)
                else
                    -- DoEvent.ResponseEvent(Evt.Evt_Chapter_Section_Info, self.curSection)
                end
            else
                
                if section_data.canEnterNext then
                    self:RequestPreLoadSectionData(chapter_type, self.curSection+1, function()
                    end)
                end
                self:RequestPreLoadSectionData(chapter_type, self.curSection-1, function()
                    -- DoEvent.ResponseEvent(Evt.Evt_Chapter_Section_Info, self.curSection)
                end)
            end
            DoEvent.ResponseEvent(Evt.Evt_Chapter_Section_Info, self.curSection)
        else
            DoEvent.ResponseEvent(Evt.Evt_Chapter_Section_Info)
        end
    end

    local index = self:FindChapter(chapter_type, section)
    if 0 == index then
        Network.Send_A("getDungeonsSectionInfo", {type = chapter_type, section = section}, OnRecvGetChapterInfo)
    else
        local section_data = self:GetSectionData(chapter_type, section)
        if section_data.canEnterNext then
            self:RequestPreLoadSectionData(chapter_type, section+1)
        end
        if section > 1 then
            self:RequestPreLoadSectionData(chapter_type, section-1)
        end
        DoEvent.ResponseEvent(Evt.Evt_Chapter_Section_Info, self.curSection)
    end
end

function ChapterSectionCtrl:RequestPreLoadSectionData(chapter_type, section, callback)
    local function OnRecvGetChapterInfo(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:FormatSectionData(data)

            if callback then
                callback()
            end
        end
    end

    local index = self:FindChapter(chapter_type, section)
    if index == 0 then
        Network.Send_B("getDungeonsSectionInfo", {type = chapter_type, section = section}, OnRecvGetChapterInfo)
    else
        if callback then
            callback()
        end
    end
end

function ChapterSectionCtrl:FormatSectionData(data)
    local index = self:FindChapter(data.type, data.section)
    if index ~= 0 then
        table.remove(self.chapterList, index)
    end

    local section_data = require("src.app.chapter.data.ChapterSectionData").new(data)
    table.insert(self.chapterList, section_data)

    return section_data
end

function ChapterSectionCtrl:GetSectionData(chapter_type, section)
    local index = self:FindChapter(chapter_type, section)
    print("- chapter_type - section - index: " .. chapter_type .. ' ' .. section .. ' ' .. index)
    if index ~= 0 then
        print("section-list-cnt: " .. #self.chapterList)
        local section_data = self.chapterList[index] or {}
        return section_data
    else
        return nil
    end
end

function ChapterSectionCtrl:GetStageList(chapter_type, section)
    local section_data = self:GetSectionData(chapter_type, section)
    if section_data then
        return section_data.levelList
    else
        return {}
    end
end

function ChapterSectionCtrl:GetMaxSection()
    return self.maxSection
end

function ChapterSectionCtrl:GetStarReward(chapter_type, section, level)
    local section_data = self:GetSectionData(chapter_type, section)
    return section_data.starReward
end

function ChapterSectionCtrl:GetStageInfo(chapter_type, section, level)
    local levelList = self:GetStageList(chapter_type, section)
    return levelList[level]
end

function ChapterSectionCtrl:SetStageChestGet(chapter_type, section, level)
    local levelData = self:GetStageInfo(chapter_type, section, level)
    levelData.hasGetChest = true
end

function ChapterSectionCtrl:GetSectionStarCount(chapter_type, section)
    local level_list = self:GetStageList(chapter_type, section)
    local total_num = 0
    local max_num = 3 * #level_list
    for _, v in pairs(level_list) do
        total_num = total_num + v.star
    end
    return total_num, max_num
end

function ChapterSectionCtrl:GetPassStageNum(chapter_type, section)
    local levelList = self:GetStageList(chapter_type, section)
    local count = 0
    for _, stage_info in pairs(levelList) do
        if stage_info.hasPass then
            count = count + 1
        end
    end
    return count
end

function ChapterSectionCtrl:IsNewFirstStageOpen(chapter_type, section)
    local data = self:GetSectionData(chapter_type, section)
    local firstShow = data.firstShow
    local hasFirstShow = false
    for _, v in ipairs(data.levelList) do
        if v.firstShow then
            hasFirstShow = true
            break
        end
    end
    return hasFirstShow, self:GetPassStageNum(chapter_type, section)
end

function ChapterSectionCtrl:GetTotalStar(chapter_type, section)
    local section_data = self:GetSectionData(chapter_type, section)
    if section_data then
        return section_data.totalStar
    else
        return 0
    end
end

return ChapterSectionCtrl