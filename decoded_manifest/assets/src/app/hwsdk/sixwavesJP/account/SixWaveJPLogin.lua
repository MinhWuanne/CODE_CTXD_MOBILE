local SixWaveLogin = class("SixWaveLogin")
local path = "Data/Art/Layout/sdk_sixwavelogin.layout"

function SixWaveLogin:ctor() 
    self.rootview = wolf.UnitUIMgr:GetInstance():GetUI(path)
    self.webview  = wolf.UnitUIMgr:GetUINode(self.rootview, "rootview/webview")
    self.webview:Hide()
    self.isover = false
end

function SixWaveLogin:Start(url)
    SixWaveJPMgr.view = self
    Waiting.Show()
    self:OnWebViewListener()
    self:StartWebViewLoadURL(url)
end

function SixWaveLogin:Over()
    print("PENG:SixWaveLogin Over") 
    if self.rootview ~= nil then
        self.webview:StopLoading()
        self.webview:Hide()
        wolf.UnitUIMgr:GetInstance():RemoveUI(path)
        self.rootview = nil
    end
    Waiting.Hide()
    self.isover = true
end

function SixWaveLogin:StopWebViewLoading()
    if self.webview ~= nil then
        self.webview:StopLoading()
    end
end

function SixWaveLogin:StartWebViewLoadURL(url)
    if url == nil then
        print("url error:"..url)
        return
    end
    print("PENG:"..url)
    self.webview:SetScalesPageToFit(true)
    self.webview:LoadURL(url)
end

function SixWaveLogin:OnWebViewListener()
    local function StartLoading(url)
        print("PENG:StartLoading "..url)
        if string.find(url,"threekingsjp://") ~= nil then
            print("PENG:Find webview") 
            if url.find(url,"threekingsjp://close") ~= nil then
                print("PENG:Find webview close")
                self.webview:StopLoading()
                self.webview:LeaveParent()
                PageMgr.CloseView()
                return true
            end
            if string.find(url,"threekingsjp://token") ~= nil then
                print("PENG:Find webview token")
                SixWaveJPMgr.SyncCacheParm(url)
                self.webview:StopLoading()
                self.webview:LeaveParent()
                PageMgr.CloseView()
                SixWaveJPMgr.CallBackResult()
                MessageInfo.ShowMsgNormal(Utils.GetString("SdkLoginSuccess"))
                TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.SdkCallLogin)
                if PageMgr.GetCurSceneName() ~= "LoginScene" then
                    SixWaveJPMgr.CallLoginOutSmp()
                end
                return true
            end

            if string.find(url,"threekingsjp://logout") ~= nil then
                print("PENG:Find webview logout")
                SixWaveJPMgr.SetCacheInfo("","","")
                self.webview:StopLoading()
                self.webview:LeaveParent()
                PageMgr.CloseView()
                SixWaveJPMgr.CallLoginOut()
                MessageInfo.ShowMsgNormal(Utils.GetString("SdkLogout"))
                return true
            end 
        end
        
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            return true
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            --self:StartWebViewLoadURL(url)
            return true
        end  
        return false     
    end
    local function FailLoading(url)
        if self.isover == false then
            Waiting.Hide()
            self.webview:Show() 
        end
        print("PENG:FailLoading:  "..url)
    end

    local function FinishLoading(url)
        if self.isover == false then
            Waiting.Hide()
            self.webview:Show() 
        end
        print("PENG:FinishLoading:  "..url)
    end    
    self.webview:SetOnShouldStartLoading(StartLoading)
    self.webview:SetOnDidFailLoading(FailLoading)
    self.webview:SetOnDidFinishLoading(FinishLoading)
end

function SixWaveLogin:BackUrl(  )
    self.webview:GoBack()
end

return SixWaveLogin