local ChapterLevelData = class("ChapterLevelData")

function ChapterLevelData:ctor(data)
    for k, v in pairs(data) do
        self[k] = clone(v)
    end
end

return ChapterLevelData
