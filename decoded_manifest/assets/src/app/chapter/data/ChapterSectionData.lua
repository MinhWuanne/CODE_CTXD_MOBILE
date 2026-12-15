local ChapterSectionData = class("ChapterSectionData")

function ChapterSectionData:ctor(data)
    for k, v in pairs(data) do
        self[k] = clone(v)
    end
end

return ChapterSectionData
