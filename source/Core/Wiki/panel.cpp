// Mugetsu+ Wiki host. All COM objects live on this process's STA.
#define UNICODE
#define _UNICODE
#define NOMINMAX
#include <windows.h>
#include <shellapi.h>
#include <winhttp.h>
#pragma comment(lib,"winhttp.lib")
#include <shlobj.h>
#include <wrl.h>
#include <gdiplus.h>
#pragma comment(lib,"gdiplus.lib")
#include <WebView2EnvironmentOptions.h>
#include <algorithm>
#include <filesystem>
#include <string>
#include <memory>

using namespace Microsoft::WRL;
using std::wstring;
namespace fs = std::filesystem;
constexpr auto home = L"https://aqwwiki.wikidot.com/";
constexpr auto account = L"https://account.aq.com/AQW/Inventory";
constexpr COLORREF ink = RGB(18,21,30), gold = RGB(246,203,130);
enum Button { Back=1, Forward, Home, Preferences, Login, Expand, Close };
HBRUSH clsBrush;
constexpr UINT layoutChanged=WM_APP+0x574;
constexpr UINT_PTR accountTimer=2;
bool wiki(const wstring& url) {
    return url.starts_with(home) || url.starts_with(L"http://aqwwiki.wikidot.com/");
}
// Render only web URLs. Show the actual origin, never a site-supplied title.
wstring webOrigin(const wstring& url) {
    if(url.size()>30000 || (!url.starts_with(L"https://") && !url.starts_with(L"http://"))
        || url.find_first_of(L"\\\r\n\t")!=wstring::npos) return {};
    auto end=url.find_first_of(L"/?#",url.find(L"://")+3);
    auto site=url.substr(0,end);
    URL_COMPONENTS parts{sizeof(parts)};
    parts.dwHostNameLength=DWORD(-1);
    if(site.find(L'@')!=wstring::npos || !WinHttpCrackUrl(url.c_str(),0,0,&parts)
        || !parts.dwHostNameLength) return {};
    return site;
}
bool character(const wstring& url) {
    constexpr auto prefix=L"https://account.aq.com/CharPage";
    const auto n=wcslen(prefix);
    return _wcsnicmp(url.c_str(),prefix,n)==0 && (url.size()==n || wcschr(L"/?#",url[n]));
}
HWND game, host;
bool wideMode;
fs::path widthFlag;
ComPtr<ICoreWebView2Environment> environment;
struct Pane;
std::shared_ptr<Pane> primary, sidebar;
void arrange();
void openWiki(const wstring& url);
void closePane(Pane* pane);

struct Pane : std::enable_shared_from_this<Pane> {
    HWND panel{}, buttons[8]{};
    bool closing{}, ready{}, enhanced{}, onAccount{}, onPreferences{}, needsLogin{}, waitingForAccount{};
    bool fullPage{}, charPage{};
    wstring preferencesUrl, target, returnPage, origin, status=L"Carregando…";
    int bar{}, dpi{};
    RECT titleBounds{};
    ComPtr<ICoreWebView2Controller> controller;
    ComPtr<ICoreWebView2> view;
    int px(int n) const { return MulDiv(n,dpi,96); }

    bool create(const wstring& url) {
        auto instance=GetModuleHandleW(nullptr);
        dpi=GetDpiForWindow(host);
        panel=CreateWindowExW(0,L"MugetsuWebPane",L"Mugetsu+",
            WS_CHILD|WS_CLIPCHILDREN|WS_CLIPSIBLINGS|WS_VISIBLE,0,0,0,0,host,nullptr,instance,this);
        if(!panel) return false;
        PCWSTR names[]={L"",L"Voltar",L"Avançar",L"Início",L"Personalizar Wiki",L"Entrar",L"Expandir",L"Fechar"};
        for(int i=Back;i<=Close;i++)
            buttons[i]=CreateWindowW(L"BUTTON",names[i],WS_CHILD|(i==Login?0:WS_VISIBLE)|BS_OWNERDRAW|WS_TABSTOP,
                0,0,0,0,panel,reinterpret_cast<HMENU>(INT_PTR(i)),instance,nullptr);
        EnableWindow(buttons[Preferences],FALSE);
        SetWindowTextW(buttons[Expand],wideMode?L"Reduzir":L"Expandir");
        target=url;
        pageMode(url);
        return true;
    }
    void fit() {
        if (!controller) return;
        RECT r; GetClientRect(panel,&r);
        if(r.right<=0 || r.bottom<=bar) return;
        r.top=bar;
        controller->put_Bounds(r);
        const double width=r.right*96.0/dpi;
        const double preferred=onPreferences?390.0:fullPage?980.0:780.0;
        const double minimum=charPage && sidebar && this==primary.get()
            ? 0.30 : std::clamp(width/320.0,0.50,0.75);
        controller->put_ZoomFactor(std::clamp(width/preferred,minimum,1.0));
        controller->NotifyParentWindowPositionChanged();
    }
    void layout() {
        dpi=GetDpiForWindow(panel);
        RECT r; GetClientRect(panel,&r);
        if(r.right<=0 || r.bottom<=0) return;
        const bool login=onAccount || (needsLogin && (!fullPage || charPage));
        const bool prefs=!fullPage || onPreferences;
        const int pad=px(6), gap=px(4), nav=px(32), icon=px(36);
        const int loginWidth=px(onAccount?102:94);
        const int tools=(1+int(prefs)+int(!fullPage))*(icon+gap);
        // Keep Close at the top right. Wrap controls instead of shrinking hit targets.
        const bool wrap=r.right<2*pad+3*nav+tools+(login?loginWidth+gap:0);
        const bool wrapLogin=login && r.right<2*pad+tools+loginWidth;
        const int row=px(42);
        const bool thirdRow=wrapLogin && r.right<2*pad+3*nav+loginWidth+gap;
        bar=px(50)+(wrap?row:0)+(thirdRow?row:0);
        int x=pad;
        for(int i=Back;i<=Home;i++) {
            MoveWindow(buttons[i],x,px(7)+(wrap?row:0),nav,icon,TRUE);
            x+=nav;
        }
        int right=r.right-pad;
        for(int i=Close;i>=Preferences;i--) {
            const bool visible=i==Close || (i==Expand && !fullPage) ||
                (i==Preferences && prefs) || (i==Login && login);
            ShowWindow(buttons[i],visible?SW_SHOWNA:SW_HIDE);
            if(!visible) continue;
            const bool below=i==Login && wrapLogin;
            const int width=i==Login?loginWidth:icon;
            const int y=px(7)+(below?row*(thirdRow?2:1):0);
            MoveWindow(buttons[i],(below?r.right-pad:right)-width,y,width,icon,TRUE);
            if(!below) right-=width+gap;
        }
        titleBounds={wrap?pad:x,0,right,px(50)};
        fit();
        InvalidateRect(panel,nullptr,TRUE);
    }
    void pageMode(const wstring& url) {
        onPreferences=!preferencesUrl.empty() && url==preferencesUrl;
        if(!onPreferences) {
            origin=webOrigin(url);
            charPage=character(url);
            fullPage=!wiki(url);
            onAccount=!charPage && !returnPage.empty() && url.starts_with(L"https://account.aq.com/");
            if(wiki(url) || charPage) returnPage=url;
        }
        SetWindowTextW(buttons[Login],onAccount?L"Voltar":L"Entrar");
        SetWindowTextW(buttons[Preferences],onPreferences?L"Voltar":L"Personalizar Wiki");
        arrange();
        layout();
    }
    void message(wstring value) {
        status=std::move(value);
        InvalidateRect(panel,nullptr,TRUE);
    }
    void revealPage() {
        if(!waitingForAccount || closing) return;
        waitingForAccount=false;
        KillTimer(panel,accountTimer);
        message(L"");
        controller->put_IsVisible(TRUE);
    }
    void failure(HRESULT hr) {
        if(controller) controller->put_IsVisible(FALSE);
        wchar_t text[120];
        swprintf_s(text,L"Atualize o WebView2 Runtime (0x%08X).",unsigned(hr));
        message(text);
    }
    void navigate(const wstring& address) {
        if(this==primary.get() && charPage && wiki(address)) {
            openWiki(address);
            return;
        }
        target=address;
        if (ready && view) view->Navigate(target.c_str());
    }
    void showPage(bool loaded, ICoreWebView2BrowserExtension* ext=nullptr) {
        LPWSTR id=nullptr;
        if(loaded && ext && SUCCEEDED(ext->get_Id(&id)) && id) {
            preferencesUrl=wstring(L"chrome-extension://")+id+L"/src/popup/popup.html";
            CoTaskMemFree(id);
        }
        EnableWindow(buttons[Preferences],!preferencesUrl.empty());
        enhanced=loaded;
        ready=true;
        waitingForAccount=enhanced && (wiki(target) || character(target));
        if(waitingForAccount) {
            message(L"Carregando…");
        } else {
            message(L"");
            controller->put_IsVisible(TRUE);
        }
        SetWindowTextW(panel,L"Mugetsu+");
        view->Navigate(target.c_str());
    }
    void launch(ICoreWebView2Controller* ctrl) {
        controller=ctrl;
        controller->put_IsVisible(FALSE);
        HRESULT hr=controller->get_CoreWebView2(&view);
        if (FAILED(hr)) return failure(hr);
        fit();
        ComPtr<ICoreWebView2Settings> settings;
        if (SUCCEEDED(view->get_Settings(&settings))) {
            settings->put_AreHostObjectsAllowed(FALSE);
            settings->put_IsWebMessageEnabled(TRUE);
            settings->put_IsStatusBarEnabled(FALSE);
        }
        EventRegistrationToken token{};
        // A one-way status notification. The launcher never reads cookies or inventory data.
        view->add_WebMessageReceived(Callback<ICoreWebView2WebMessageReceivedEventHandler>(
            [this,keep=shared_from_this()](ICoreWebView2*, ICoreWebView2WebMessageReceivedEventArgs* args)->HRESULT {
                LPWSTR raw=nullptr;
                if(closing || FAILED(args->get_Source(&raw)) || !raw) return S_OK;
                wstring origin(raw); CoTaskMemFree(raw);
                if(!wiki(origin) && !origin.starts_with(L"https://account.aq.com/") && origin!=preferencesUrl)
                    return S_OK;
                if(FAILED(args->TryGetWebMessageAsString(&raw)) || !raw) return S_OK;
                wstring state(raw); CoTaskMemFree(raw);
                if(state==L"mugetsu:ready" || state==L"mugetsu:login") {
                    needsLogin=state==L"mugetsu:login";
                    revealPage();
                    layout();
                }
                return S_OK;
            }).Get(),&token);
        // Slow Wiki responses must not consume the account check's time budget.
        view->add_ContentLoading(Callback<ICoreWebView2ContentLoadingEventHandler>(
            [this,keep=shared_from_this()](ICoreWebView2*,ICoreWebView2ContentLoadingEventArgs* args)->HRESULT {
                if(!waitingForAccount || closing) return S_OK;
                BOOL error=FALSE;
                args->get_IsErrorPage(&error);
                if(error) revealPage();
                else {
                    message(L"Sincronizando conta…");
                    SetTimer(panel,accountTimer,1600,nullptr);
                }
                return S_OK;
            }).Get(),&token);
        view->add_NavigationCompleted(Callback<ICoreWebView2NavigationCompletedEventHandler>(
            [this,keep=shared_from_this()](ICoreWebView2*,ICoreWebView2NavigationCompletedEventArgs* args)->HRESULT {
                BOOL success=FALSE;
                if(SUCCEEDED(args->get_IsSuccess(&success)) && !success) revealPage();
                return S_OK;
            }).Get(),&token);
        ComPtr<ICoreWebView2_2> events;
        if(FAILED(view.As(&events))) return failure(E_NOINTERFACE);
        events->add_DOMContentLoaded(Callback<ICoreWebView2DOMContentLoadedEventHandler>(
            [this,keep=shared_from_this()](ICoreWebView2* sender,ICoreWebView2DOMContentLoadedEventArgs*)->HRESULT {
                LPWSTR raw=nullptr;
                if(FAILED(sender->get_Source(&raw)) || !raw) return S_OK;
                wstring url(raw); CoTaskMemFree(raw);
                if(!wiki(url) && !url.starts_with(L"https://account.aq.com/") && url!=preferencesUrl)
                    return S_OK;
                sender->ExecuteScript(LR"JS((()=>{
                    const root=document.documentElement;
                    const report=()=>{
                        const value=root.dataset.mugetsuSync;
                        if(value) chrome.webview.postMessage('mugetsu:'+value);
                    };
                    new MutationObserver(report).observe(root,{attributes:true,attributeFilter:['data-mugetsu-sync']});
                    report();
                })())JS",nullptr);
                return S_OK;
            }).Get(),&token);
        view->add_NewWindowRequested(Callback<ICoreWebView2NewWindowRequestedEventHandler>(
            [this,keep=shared_from_this()](ICoreWebView2*,ICoreWebView2NewWindowRequestedEventArgs* args)->HRESULT {
                args->put_Handled(TRUE);
                LPWSTR raw=nullptr;
                if (SUCCEEDED(args->get_Uri(&raw)) && raw) {
                    wstring url(raw); CoTaskMemFree(raw);
                    BOOL user=FALSE; args->get_IsUserInitiated(&user);
                    if(!closing && user && !webOrigin(url).empty()) navigate(url);
                }
                return S_OK;
            }).Get(),&token);
        view->add_NavigationStarting(Callback<ICoreWebView2NavigationStartingEventHandler>(
            [this,keep=shared_from_this()](ICoreWebView2*,ICoreWebView2NavigationStartingEventArgs* args)->HRESULT {
                LPWSTR raw=nullptr;
                if (FAILED(args->get_Uri(&raw)) || !raw) return S_OK;
                wstring url(raw); CoTaskMemFree(raw);
                if(!closing && this==primary.get() && charPage && wiki(url)) {
                    args->put_Cancel(TRUE);
                    openWiki(url);
                    return S_OK;
                }
                if(webOrigin(url).empty() && (preferencesUrl.empty() || url!=preferencesUrl)) {
                    args->put_Cancel(TRUE);
                    return S_OK;
                }
                return S_OK;
            }).Get(),&token);
        view->add_SourceChanged(Callback<ICoreWebView2SourceChangedEventHandler>(
            [this,keep=shared_from_this()](ICoreWebView2* sender,ICoreWebView2SourceChangedEventArgs*)->HRESULT {
                LPWSTR raw=nullptr;
                if(SUCCEEDED(sender->get_Source(&raw)) && raw) {
                    wstring url(raw); CoTaskMemFree(raw);
                    if(!closing && (!webOrigin(url).empty() || url==preferencesUrl)) {
                        if(this==primary.get() && sidebar && !character(url))
                            closePane(sidebar.get());
                        pageMode(url);
                        if(!wiki(url) && !charPage) revealPage();
                    }
                }
                return S_OK;
            }).Get(),&token);
        ComPtr<ICoreWebView2_13> api;
        ComPtr<ICoreWebView2Profile> profile;
        ComPtr<ICoreWebView2Profile7> extensions;
        if (FAILED(view.As(&api)) || FAILED(api->get_Profile(&profile)) || FAILED(profile.As(&extensions)))
            return failure(E_NOINTERFACE);
        wchar_t exe[32768]; GetModuleFileNameW(nullptr,exe,32768);
        auto path=fs::path(exe).parent_path()/L"Enhanced";
        // The profile persists between runs. Avoid reinstalling the extension on every link.
        hr=extensions->GetBrowserExtensions(
            Callback<ICoreWebView2ProfileGetBrowserExtensionsCompletedHandler>(
                [this,keep=shared_from_this(),extensions,path](HRESULT result,ICoreWebView2BrowserExtensionList* list)->HRESULT {
                    if(closing) return S_OK;
                    UINT count=0;
                    if(SUCCEEDED(result) && list) list->get_Count(&count);
                    for(UINT i=0;i<count;++i) {
                        ComPtr<ICoreWebView2BrowserExtension> ext;
                        BOOL enabled=FALSE;
                        LPWSTR name=nullptr;
                        if(FAILED(list->GetValueAtIndex(i,&ext)) || FAILED(ext->get_Name(&name))) continue;
                        bool match=name && wcscmp(name,L"AQW Wiki Enhanced")==0;
                        CoTaskMemFree(name);
                        if(match && SUCCEEDED(ext->get_IsEnabled(&enabled)) && enabled) {
                            showPage(true,ext.Get());
                            return S_OK;
                        }
                    }
                    auto added=extensions->AddBrowserExtension(path.c_str(),
                        Callback<ICoreWebView2ProfileAddBrowserExtensionCompletedHandler>(
                            [this,keep=shared_from_this()](HRESULT code,ICoreWebView2BrowserExtension* ext)->HRESULT {
                                BOOL enabled=FALSE;
                                if(!closing) showPage(SUCCEEDED(code) && ext && SUCCEEDED(ext->get_IsEnabled(&enabled)) && enabled,ext);
                                return S_OK;
                            }).Get());
                    if(FAILED(added)) showPage(false);
                    return S_OK;
                }).Get());
        if(FAILED(hr)) failure(hr);
    }
    void startBrowser() {
        PWSTR folder=nullptr;
        HRESULT hr=SHGetKnownFolderPath(FOLDERID_LocalAppData,0,nullptr,&folder);
        if(FAILED(hr)) {arrange(); return failure(hr);}
        auto data=fs::path(folder)/L"ruffle"/L"Wiki";
        CoTaskMemFree(folder);
        widthFlag=data/L"expanded";
        std::error_code ec;
        wideMode=fs::exists(widthFlag,ec);
        SetWindowTextW(buttons[Expand],wideMode?L"Reduzir":L"Expandir");
        arrange();
        auto options=Make<CoreWebView2EnvironmentOptions>();
        options->put_AreBrowserExtensionsEnabled(TRUE);
        hr=CreateCoreWebView2EnvironmentWithOptions(nullptr,data.c_str(),options.Get(),
            Callback<ICoreWebView2CreateCoreWebView2EnvironmentCompletedHandler>(
                [this,keep=shared_from_this()](HRESULT res,ICoreWebView2Environment* env)->HRESULT {
                    if(closing) return S_OK;
                    if(FAILED(res) || !env) {failure(res);return S_OK;}
                    environment=env;
                    connect();
                    return S_OK;
                }).Get());
        if(FAILED(hr)) failure(hr);
    }

    void connect() {
        auto result=environment->CreateCoreWebView2Controller(panel,
            Callback<ICoreWebView2CreateCoreWebView2ControllerCompletedHandler>(
                [this,keep=shared_from_this()](HRESULT code,ICoreWebView2Controller* ctrl)->HRESULT {
                    if(closing) {if(ctrl) ctrl->Close();return S_OK;}
                    if(FAILED(code)||!ctrl) failure(code); else launch(ctrl);
                    return S_OK;
                }).Get());
        if(FAILED(result)) failure(result);
    }
    void label(HDC dc,RECT area,PCWSTR text,int size,COLORREF color,bool icon=false) {
        HFONT font=CreateFontW(-px(size),0,0,0,icon?400:600,FALSE,FALSE,FALSE,DEFAULT_CHARSET,
            OUT_DEFAULT_PRECIS,CLIP_DEFAULT_PRECIS,CLEARTYPE_QUALITY,DEFAULT_PITCH,
            icon?L"Segoe MDL2 Assets":L"Segoe UI");
        auto old=SelectObject(dc,font);
        SetBkMode(dc,TRANSPARENT); SetTextColor(dc,color);
        DrawTextW(dc,text,-1,&area,DT_CENTER|DT_VCENTER|DT_SINGLELINE|DT_END_ELLIPSIS|DT_NOPREFIX);
        SelectObject(dc,old); DeleteObject(font);
    }
    void draw(const DRAWITEMSTRUCT& item) {
        const int id=item.CtlID;
        HDC dc=item.hDC;
        RECT r=item.rcItem;
        const bool active=(item.itemState&(ODS_SELECTED|ODS_FOCUS|ODS_HOTLIGHT))!=0;
        if(id==Login) {
            using namespace Gdiplus;
            Graphics g(dc);
            g.Clear(Gdiplus::Color(18,21,30));
            g.SetSmoothingMode(SmoothingModeAntiAlias);
            g.SetTextRenderingHint(TextRenderingHintClearTypeGridFit);
            float scale=dpi/96.f;
            g.ScaleTransform(scale,scale);
            float width=r.right/scale;
            GraphicsPath pill;
            pill.AddArc(1.f,2.f,32.f,32.f,90.f,180.f);
            pill.AddArc(width-33.f,2.f,32.f,32.f,270.f,180.f);
            pill.CloseFigure();
            SolidBrush accent(active?Gdiplus::Color(255,219,153):Gdiplus::Color(248,201,125));
            SolidBrush fg(Gdiplus::Color(32,26,24));
            g.FillPath(&accent,&pill);
            if(!onAccount) {
                Gdiplus::Pen outline(Gdiplus::Color(32,26,24),1.65f);
                outline.SetLineCap(LineCapRound,LineCapRound,DashCapRound);
                g.DrawEllipse(&outline,17.f,10.5f,6.5f,6.5f);
                g.DrawArc(&outline,13.5f,19.f,13.5f,10.5f,185.f,170.f);
            }
            FontFamily family(L"Segoe UI Semibold");
            Gdiplus::Font font(&family,14.f,FontStyleRegular,UnitPixel);
            StringFormat align;
            align.SetAlignment(StringAlignmentCenter);
            align.SetLineAlignment(StringAlignmentCenter);
            float start=onAccount?0.f:20.f;
            g.DrawString(onAccount?L"Voltar":L"Entrar",-1,&font,RectF(start,0,width-start,36),&align,&fg);
            return;
        }
        auto brush=CreateSolidBrush(active?(id==Close?RGB(183,60,75):RGB(57,65,83)):ink);
        FillRect(dc,&r,clsBrush);
        auto prev=SelectObject(dc,brush);
        auto pen=SelectObject(dc,GetStockObject(NULL_PEN));
        RoundRect(dc,r.left,r.top,r.right,r.bottom,px(14),px(14));
        SelectObject(dc,pen);SelectObject(dc,prev);DeleteObject(brush);
        if(id==Preferences) {
            label(dc,r,onPreferences?L"\uE8BB":L"\uE713",17,onPreferences?gold:RGB(238,240,246),true);
        } else if(id==Expand) {
            // A pair of chevrons points toward the edge that will move.
            auto line=CreatePen(PS_SOLID,px(2),RGB(238,240,246));
            auto old=SelectObject(dc,line);
            int y=r.bottom/2, d=px(5)*(wideMode?1:-1);
            for(int x : {px(14),px(22)}) {
                POINT path[]={{x-d/2,y-px(5)},{x+d/2,y},{x-d/2,y+px(5)}};
                Polyline(dc,path,3);
            }
            SelectObject(dc,old);DeleteObject(line);
        } else {
            PCWSTR glyph[]={L"",L"\uE72B",L"\uE72A",L"\uE80F",L"",L"",L"",L"\uE711"};
            label(dc,r,glyph[id],15,RGB(238,240,246),true);
        }
    }
    static LRESULT CALLBACK handler(HWND h,UINT msg,WPARAM w,LPARAM l) {
        if(msg==WM_NCCREATE)
            SetWindowLongPtrW(h,GWLP_USERDATA,reinterpret_cast<LONG_PTR>(reinterpret_cast<CREATESTRUCTW*>(l)->lpCreateParams));
        auto self=reinterpret_cast<Pane*>(GetWindowLongPtrW(h,GWLP_USERDATA));
        if(!self) return DefWindowProcW(h,msg,w,l);
        auto keep=self->shared_from_this();
        return self->handle(h,msg,w,l);
    }
    LRESULT handle(HWND h,UINT msg,WPARAM w,LPARAM l) {
        switch(msg) {
        case WM_COMMAND:
            switch(LOWORD(w)) {
            case Back: if(view) view->GoBack(); break;
            case Forward: if(view) view->GoForward(); break;
            case Home: navigate(home); break;
            case Preferences:
                if(onPreferences) navigate(returnPage.empty()?wstring(home):returnPage);
                else if(!preferencesUrl.empty()) navigate(preferencesUrl);
                break;
            case Login: navigate(onAccount?(returnPage.empty()?wstring(home):returnPage):wstring(account)); break;
            case Expand:
                wideMode=!wideMode;
                if(wideMode) {
                    auto file=CreateFileW(widthFlag.c_str(),GENERIC_WRITE,FILE_SHARE_READ,nullptr,
                        OPEN_ALWAYS,FILE_ATTRIBUTE_NORMAL,nullptr);
                    if(file!=INVALID_HANDLE_VALUE) CloseHandle(file);
                } else DeleteFileW(widthFlag.c_str());
                SetWindowTextW(buttons[Expand],wideMode?L"Reduzir":L"Expandir");
                arrange(); break;
            case Close: PostMessageW(h,WM_CLOSE,0,0); break;
            }
            return 0;
        case WM_TIMER:
            if(w==accountTimer) revealPage();
            return 0;
        case WM_DPICHANGED_AFTERPARENT:
        case WM_SIZE: if(buttons[Close]) layout();return 0;
        case WM_DRAWITEM: draw(*reinterpret_cast<DRAWITEMSTRUCT*>(l));return TRUE;
        case WM_PAINT: {
            PAINTSTRUCT ps;auto dc=BeginPaint(h,&ps);
            RECT r; GetClientRect(h,&r);
            const RECT title=titleBounds;
            if(title.right-title.left>px(45))
                label(dc,title,onPreferences?L"Personalizar":fullPage?origin.c_str():!enhanced&&ready?L"Wiki básica":
                    title.right-title.left>=px(152)?L"AQW Wiki Enhanced":L"Wiki",13,gold);
            if(!status.empty()) label(dc,r,status.c_str(),14,gold);
            EndPaint(h,&ps);
            return 0;
        }
        case WM_CLOSE:
            closePane(this);
            return 0;
        case WM_DESTROY:
            closing=true;
            KillTimer(h,accountTimer);
            if(controller) controller->Close();
            view.Reset();controller.Reset();
            return 0;
        }
        return DefWindowProcW(h,msg,w,l);
    }
};

// Keep the launcher viewport intact while the character and item are both open.
void arrange() {
    if(!primary || !primary->panel || primary->closing) return;
    const bool full=primary->fullPage || sidebar;
    const UINT_PTR mode=full?3:wideMode?2:1;
    if(GetPropW(host,L"MugetsuWikiLayout")!=reinterpret_cast<HANDLE>(mode)) {
        SetPropW(host,L"MugetsuWikiLayout",reinterpret_cast<HANDLE>(mode));
        PostMessageW(game,layoutChanged,0,0);
    }
    RECT r{};
    GetClientRect(host,&r);
    if(!r.right || !r.bottom) return;
    int split=0;
    if(sidebar) {
        int minimum=MulDiv(340,GetDpiForWindow(host),96);
        split=std::min<int>(r.right/2,std::max<int>(minimum,r.right*(wideMode?49:35)/100));
        MoveWindow(sidebar->panel,r.right-split,0,split,r.bottom,TRUE);
    }
    MoveWindow(primary->panel,0,0,r.right-split,r.bottom,TRUE);
}
void openWiki(const wstring& url) {
    if(!environment || primary->closing) return;
    if(sidebar) {
        sidebar->navigate(url);
        return;
    }
    sidebar=std::make_shared<Pane>();
    if(!sidebar->create(url)) {sidebar.reset();return;}
    sidebar->connect();
}
void closePane(Pane* pane) {
    if(pane!=primary.get() && pane!=sidebar.get()) return;
    if(!sidebar) {
        PostMessageW(host,WM_CLOSE,0,0);
        return;
    }
    auto removed=sidebar;
    if(pane==primary.get()) {
        removed=primary;
        primary=sidebar;
    }
    sidebar.reset();
    DestroyWindow(removed->panel);
    arrange();
    primary->layout();
}
void tick() {
    // The launcher owns the write handle. EOF also closes the panel on game exit.
    static std::string input;
    HANDLE pipe=GetStdHandle(STD_INPUT_HANDLE);
    DWORD n=0;
    if(!IsWindow(game) || !PeekNamedPipe(pipe,nullptr,0,nullptr,&n,nullptr)) {
        PostMessageW(host,WM_CLOSE,0,0);return;
    }
    if(n) {
        char chunk[8192];
        if(ReadFile(pipe,chunk,std::min<DWORD>(n,sizeof(chunk)),&n,nullptr)) {
            input.append(chunk,n);
            for(auto i=input.find('\n');i!=std::string::npos;i=input.find('\n')) {
                wstring next(input.begin(),input.begin()+i);
                input.erase(0,i+1);
                if(!webOrigin(next).empty()) primary->navigate(next);
            }
        }
    }
}

LRESULT CALLBACK hostHandler(HWND h,UINT msg,WPARAM w,LPARAM l) {
    switch(msg) {
    case WM_TIMER: tick();return 0;
    case WM_SIZE:
    case WM_DPICHANGED_AFTERPARENT: arrange();return 0;
    case WM_CLOSE:
        if(GetForegroundWindow()==game) SetFocus(game);
        ShowWindow(h,SW_HIDE);
        DestroyWindow(h);
        return 0;
    case WM_DESTROY:
        KillTimer(h,1);
        RemovePropW(h,L"MugetsuWikiLayout");
        PostMessageW(game,layoutChanged,0,0);
        PostQuitMessage(0);
        return 0;
    }
    return DefWindowProcW(h,msg,w,l);
}
int WINAPI wWinMain(HINSTANCE instance,HINSTANCE,PWSTR,int) {
    int argc=0;
    auto args=CommandLineToArgvW(GetCommandLineW(),&argc);
    if(!args || argc!=3) return 1;
    game=reinterpret_cast<HWND>(_wcstoui64(args[1],nullptr,10));
    wstring target=args[2];LocalFree(args);
    if(!IsWindow(game)||webOrigin(target).empty()||GetFileType(GetStdHandle(STD_INPUT_HANDLE))!=FILE_TYPE_PIPE) return 2;
    SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
    if(FAILED(CoInitializeEx(nullptr,COINIT_APARTMENTTHREADED))) return 3;
    Gdiplus::GdiplusStartupInput gdiplus;
    ULONG_PTR token=0;
    if(Gdiplus::GdiplusStartup(&token,&gdiplus,nullptr)!=Gdiplus::Ok) return 4;

    WNDCLASSW cls{};
    cls.lpfnWndProc=hostHandler;cls.hInstance=instance;
    cls.lpszClassName=L"MugetsuPlusWiki";
    cls.hCursor=LoadCursorW(nullptr,IDC_ARROW);
    cls.hbrBackground=clsBrush=CreateSolidBrush(ink);
    RegisterClassW(&cls);
    host=CreateWindowExW(0,cls.lpszClassName,L"Mugetsu+ • Wiki",
        WS_CHILD|WS_CLIPCHILDREN|WS_CLIPSIBLINGS,0,0,0,0,game,nullptr,instance,nullptr);
    if(!host) return 4;
    cls.lpszClassName=L"MugetsuWebPane";
    cls.lpfnWndProc=Pane::handler;
    RegisterClassW(&cls);
    primary=std::make_shared<Pane>();
    if(!primary->create(target)) return 4;
    SetTimer(host,1,80,nullptr);
    primary->startBrowser();
    MSG msg{};
    while(GetMessageW(&msg,nullptr,0,0)>0) {
        TranslateMessage(&msg);DispatchMessageW(&msg);
    }
    sidebar.reset();primary.reset();environment.Reset();
    Gdiplus::GdiplusShutdown(token);
    CoUninitialize();
    return 0;
}

