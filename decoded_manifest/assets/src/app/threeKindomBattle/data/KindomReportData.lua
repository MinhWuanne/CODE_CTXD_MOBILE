local KindomReportData = class("KindomReportData")

function KindomReportData:ctor(data)
    for k,v in pairs(data) do
        self[k] = clone(v)
    end
end

return KindomReportData
