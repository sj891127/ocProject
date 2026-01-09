//
//  MKWebViewController.m
//  iOSMain
//
//  Created by shenjie on 2020/11/25.
//

#import "MKWebViewController.h"


#define MKWebTimeout    15

@interface MKWebViewController () <WKUIDelegate, WKNavigationDelegate>

@property (nonatomic, strong) NSURLRequest      *lanuchRequest;
@property (nonatomic, strong) UIProgressView    *progressView;

@property (nonatomic, assign) dispatch_once_t   once;

@property (nonatomic, strong) UINavigationBar   *actionBar;
@property (nonatomic, assign) BOOL               showNavigationBar;

@end

@implementation MKWebViewController

- (void)dealloc {
    //移除观察者
    [_webView removeObserver:self
                  forKeyPath:NSStringFromSelector(@selector(estimatedProgress))];
    [_webView removeObserver:self
                  forKeyPath:NSStringFromSelector(@selector(title))];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - Lifecyle
- (void)viewDidLoad {
    [super viewDidLoad];
    if ([self.parameter isKindOfClass:[NSURLRequest class]]) {
        self.lanuchRequest = self.parameter;
    } else {
        NSURL *url = nil;
        if ([self.parameter isKindOfClass:[NSURL class]]) {
            url = self.parameter;
        } else if ([self.parameter isKindOfClass:[NSString class]]) {
            url = [NSURL URLWithString:self.parameter];
        }
        if (url) {
            self.lanuchRequest = [NSURLRequest requestWithURL:url
                                                  cachePolicy:NSURLRequestUseProtocolCachePolicy
                                              timeoutInterval:MKWebTimeout];
        }
    }
    [self setup];
    [self addObserver];
    [self.view addSubview:self.actionBar];
    
    if (self.lanuchRequest) {
        [self startLoadRequest:self.lanuchRequest];
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    self.tabBarController.tabBar.hidden = YES;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}

#pragma mark - Config
- (void)setup {
    WKWebViewConfiguration *config = [self config];
    self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, StatusBarHeight, SCREEN_WIDTH, SCREEN_HEIGHT-StatusBarHeight)
                                      configuration:config];
    [(MKWebViewUserContentHandler *)config.userContentController setWebView:self.webView];
    [self.view addSubview:self.webView];
    // 是否允许手势左滑返回上一级, 类似导航控制的左滑返回
    _webView.allowsBackForwardNavigationGestures = YES;
    // UI代理
    _webView.UIDelegate = self;
    // 导航代理
    _webView.navigationDelegate = self;

    if ([_webView.scrollView respondsToSelector:@selector(contentInsetAdjustmentBehavior)]) {
        if (@available(iOS 11.0, *)) {
            _webView.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        } else {
            // Fallback on earlier versions
        }
    }
        
    self.progressView = [[UIProgressView alloc] initWithFrame:CGRectMake(0, StatusBarHeight, SCREEN_WIDTH, 2)];
    _progressView.tintColor = UIColor.redColor;
    _progressView.trackTintColor = [UIColor clearColor];
    [self.view addSubview:self.progressView];
}

- (WKWebViewConfiguration *)config {
    //创建网页配置对象
    WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
    
    // 创建设置对象
    WKPreferences *preference = [[WKPreferences alloc]init];
    //最小字体大小 当将javaScriptEnabled属性设置为NO时，可以看到明显的效果
    preference.minimumFontSize = 0;
    //设置是否支持javaScript 默认是支持的
    preference.javaScriptEnabled = YES;
    // 在iOS上默认为NO，表示是否允许不经过用户交互由javaScript自动打开窗口
    preference.javaScriptCanOpenWindowsAutomatically = YES;
    config.preferences = preference;
    
    // 是使用h5的视频播放器在线播放, 还是使用原生播放器全屏播放
    config.allowsInlineMediaPlayback = YES;
    //设置视频是否需要用户手动播放  设置为NO则会允许自动播放
    config.mediaTypesRequiringUserActionForPlayback = YES;
    //设置是否允许画中画技术 在特定设备上有效
    config.allowsPictureInPictureMediaPlayback = YES;
    //设置请求的User-Agent信息中应用程序名称 iOS9后可用
    config.applicationNameForUserAgent = @"dashixiong";
    
    config.userContentController = [MKWebViewUserContentHandler generateBridgeUserContent];
    
    //以下代码适配文本大小
    NSString *jSString = @"var meta = document.createElement('meta'); meta.setAttribute('name', 'viewport'); meta.setAttribute('content', 'width=device-width'); document.getElementsByTagName('head')[0].appendChild(meta);";
    //用于进行JavaScript注入
    WKUserScript *wkUScript = [[WKUserScript alloc] initWithSource:jSString injectionTime:WKUserScriptInjectionTimeAtDocumentEnd forMainFrameOnly:YES];
    [config.userContentController addUserScript:wkUScript];
    
    return config;
}

#pragma mark - Public
#pragma mark __________Action__________
///
- (void)goBack {
    [HUD hiddenLoading];
    if ([self.webView canGoBack]) {
        [self.webView goBack];
    } else {
        [self.navigationController popViewControllerAnimated:YES];
    }
}

///
- (void)refresh {
    [self.webView reload];
}

///
- (void)startLoadRequest:(NSURLRequest *)request {
    [self.webView loadRequest:request];
}

///
- (void)evaluateJavaScript:(NSString *)jsStr
         completionHandler:(void (^ _Nullable)(_Nullable id result, NSError * _Nullable error))completionHandler {
    if (jsStr && self.webView) {
        [self.webView evaluateJavaScript:jsStr
                       completionHandler:completionHandler];
    }
}

///
- (void)showNavigationBar:(BOOL)isShow{
    self.showNavigationBar = isShow;
}

#pragma mark - Private
#pragma mark __________View__________
- (UINavigationBar *)actionBar {
    if (_actionBar==nil) {
        _actionBar = [[UINavigationBar alloc] initWithFrame:CGRectMake(0, StatusBarHeight, SCREEN_WIDTH, NavigationBarHeight)];
        UINavigationItem *item = [[UINavigationItem alloc] initWithTitle:@""];
        item.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"icon_return"]
                                                                  style:UIBarButtonItemStylePlain
                                                                 target:self
                                                                 action:@selector(goBack)];
        item.rightBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"icon_reload_dark"]
                                                                   style:UIBarButtonItemStylePlain
                                                                  target:self
                                                                  action:@selector(refresh)];
        [_actionBar pushNavigationItem:item animated:NO];
        _actionBar.hidden = YES;
    }
    return _actionBar;
}

#pragma mark __________Info__________
- (void)updateAppInfo {
    NSMutableDictionary *info = [NSMutableDictionary dictionary];
    [self updateLocalStorage:@{
        @"appInfo": [info jsonStringEncoded]
    }];
}

- (void)updateUserInfo {
    NSMutableDictionary *info = [NSMutableDictionary dictionary];
    [self updateLocalStorage:@{
        @"userInfo": [info jsonStringEncoded]
    }];
}

#pragma mark __________Storage__________
- (void)updateLocalStorage:(NSDictionary *)info {
    @weakify(self)
    [info.allKeys enumerateObjectsUsingBlock:^(NSString *  _Nonnull key, NSUInteger idx, BOOL * _Nonnull stop) {
        @strongify(self)
        NSString *value = [info objectForKey:key];
        __block NSString *getJsStr = [NSString stringWithFormat:@"window.localStorage.getItem(\"%@\")", key];
        [self evaluateJavaScript:getJsStr completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
            if (error) {
                NSLog(@"get localStorage error:%@", error.localizedDescription);
            } else {
                NSString *resultEncodeStr = nil;
                if ([result isKindOfClass:[NSString class]]) {
                    resultEncodeStr = [[NSJSONSerialization JSONObjectWithData:[result dataUsingEncoding:NSUTF8StringEncoding]
                                                                       options:0
                                                                         error:nil] jsonStringEncoded];
                }
                if (![resultEncodeStr isEqualToString:value]) {
                    __block NSString *setJsStr = [NSString stringWithFormat:@"window.localStorage.setItem(\"%@\",'%@')", key, value];
                    [self evaluateJavaScript:setJsStr completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
                        if (error) {
                            NSLog(@"update localStorage error:%@", error.localizedDescription);
                        } else {
                            [self.webView reload];
                        }
                    }];
                }
            }
        }];
    }];
}

#pragma mark __________Observer__________
- (void)addObserver {
    //添加监测网页加载进度的观察者
    [self.webView addObserver:self
                   forKeyPath:NSStringFromSelector(@selector(estimatedProgress))
                      options:0
                      context:nil];
    [self.webView addObserver:self
                   forKeyPath:@"title"
                      options:NSKeyValueObservingOptionNew
                      context:nil];
}

-(void)observeValueForKeyPath:(NSString *)keyPath
                     ofObject:(id)object
                       change:(NSDictionary<NSKeyValueChangeKey,id> *)change
                      context:(void *)context{
    
    if ([keyPath isEqualToString:NSStringFromSelector(@selector(estimatedProgress))]
        && object == _webView) {
        if (!self.progressView.hidden) {
            NSLog(@"网页加载进度 = %f",_webView.estimatedProgress);
            self.progressView.progress = _webView.estimatedProgress;
            if (_webView.estimatedProgress >= 1.0f) {
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    self.progressView.progress = 0;
                });
            }
        } else {
            if (_webView.estimatedProgress >= 1.0f) {
                [HUD hiddenLoading];
            } else {
                [HUD showLoading];
            }
        }
    }else if([keyPath isEqualToString:@"title"]
             && object == _webView){
        if (!_webView.title || [_webView.title isEqualToString:@"undefined"]) {
            [self setTitle:@""];
        } else {
            [self setTitle:_webView.title];
        }
    }else{
        [super observeValueForKeyPath:keyPath
                             ofObject:object
                               change:change
                              context:context];
    }
}

#pragma mark __________Method__________
//页面禁止缩放
-(void)setWebviewNoScale:(WKWebView *)webView {
    NSString *injectionJSString = @"var script = document.createElement('meta');"
    "script.name = 'viewport';"
    "script.content=\"width=device-width, user-scalable=no\";"
    "document.getElementsByTagName('head')[0].appendChild(script);";
    [webView evaluateJavaScript:injectionJSString completionHandler:nil];
}

- (void)syncNativeCookieToWebView {
    //取出cookie
    NSHTTPCookieStorage *cookieStorage = [NSHTTPCookieStorage sharedHTTPCookieStorage];
    //js函数
    NSString *JSFuncString =
    @"function setCookie(name,value,expires)\
    {\
    var oDate=new Date();\
    oDate.setDate(oDate.getDate()+expires);\
    document.cookie=name+'='+value+';expires='+oDate+';path=/'\
    }\
    function getCookie(name)\
    {\
    var arr = document.cookie.match(new RegExp('(^| )'+name+'=([^;]*)(;|$)'));\
    if(arr != null) return unescape(arr[2]); return null;\
    }\
    function delCookie(name)\
    {\
    var exp = new Date();\
    exp.setTime(exp.getTime() - 1);\
    var cval=getCookie(name);\
    if(cval!=null) document.cookie= name + '='+cval+';expires='+exp.toGMTString();\
    }";
    
    //拼凑js字符串
    NSMutableString *JSCookieString = JSFuncString.mutableCopy;
    for (NSHTTPCookie *cookie in cookieStorage.cookies) {
        NSString *excuteJSString = [NSString stringWithFormat:@"setCookie('%@', '%@', 1);", cookie.name, cookie.value];
        [JSCookieString appendString:excuteJSString];
    }
    //执行js
    [_webView evaluateJavaScript:JSCookieString completionHandler:nil];
}

#pragma mark - WKUIDelegate
/**
 *  web界面中有弹出警告框时调用
 *
 *  @param webView           实现该代理的webview
 *  @param message           警告框中的内容
 *  @param completionHandler 警告框消失调用
 */
- (void)webView:(WKWebView *)webView runJavaScriptAlertPanelWithMessage:(NSString *)message initiatedByFrame:(WKFrameInfo *)frame completionHandler:(void (^)(void))completionHandler {
    
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"提示" message:message?:@"" preferredStyle:UIAlertControllerStyleAlert];
    [alertController addAction:([UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        completionHandler();
    }])];
    [self presentViewController:alertController animated:YES completion:nil];
    
}

// 确认框
//JavaScript调用confirm方法后回调的方法 confirm是js中的确定框，需要在block中把用户选择的情况传递进去
- (void)webView:(WKWebView *)webView runJavaScriptConfirmPanelWithMessage:(NSString *)message initiatedByFrame:(WKFrameInfo *)frame completionHandler:(void (^)(BOOL))completionHandler{
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"" message:message?:@"" preferredStyle:UIAlertControllerStyleAlert];
    [alertController addAction:([UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        completionHandler(NO);
    }])];
    [alertController addAction:([UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        completionHandler(YES);
    }])];
    [self presentViewController:alertController animated:YES completion:nil];
}

// 输入框
//JavaScript调用prompt方法后回调的方法 prompt是js中的输入框 需要在block中把用户输入的信息传入
- (void)webView:(WKWebView *)webView runJavaScriptTextInputPanelWithPrompt:(NSString *)prompt defaultText:(NSString *)defaultText initiatedByFrame:(WKFrameInfo *)frame completionHandler:(void (^)(NSString * _Nullable))completionHandler{
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:prompt message:@"" preferredStyle:UIAlertControllerStyleAlert];
    [alertController addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
        textField.text = defaultText;
    }];
    [alertController addAction:([UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        completionHandler(alertController.textFields[0].text?:@"");
    }])];
    [self presentViewController:alertController animated:YES completion:nil];
}

// 页面是弹出窗口 _blank 处理
- (WKWebView *)webView:(WKWebView *)webView createWebViewWithConfiguration:(WKWebViewConfiguration *)configuration forNavigationAction:(WKNavigationAction *)navigationAction windowFeatures:(WKWindowFeatures *)windowFeatures {
    if (!navigationAction.targetFrame.isMainFrame) {
        [webView loadRequest:navigationAction.request];
    }
    return nil;
}

#pragma mark - WKNavigationDelegate
/*
 WKNavigationDelegate主要处理一些跳转、加载处理操作，WKUIDelegate主要处理JS脚本，确认框，警告框等
 */
// 页面开始加载时调用
- (void)webView:(WKWebView *)webView didStartProvisionalNavigation:(WKNavigation *)navigation {
    self.actionBar.hidden = !self.showNavigationBar;
}

// 页面加载失败时调用
- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(null_unspecified WKNavigation *)navigation withError:(NSError *)error {
    [self.progressView setProgress:0.0f animated:NO];
    [self setWebviewNoScale:webView];
    self.actionBar.hidden = NO;
}

// 当内容开始返回时调用
- (void)webView:(WKWebView *)webView didCommitNavigation:(WKNavigation *)navigation {
    
}

// 页面加载完成之后调用
- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    //页面禁止缩放
    [self setWebviewNoScale:webView];
    
    NSLog(@"didFinishNavigation... url is %@",webView.URL);
    [self syncNativeCookieToWebView];
    
    [self updateAppInfo];
    [self updateUserInfo];
}

//提交发生错误时调用
- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    [self.progressView setProgress:0.0f animated:NO];
}

// 接收到服务器跳转请求即服务重定向时之后调用
- (void)webView:(WKWebView *)webView didReceiveServerRedirectForProvisionalNavigation:(WKNavigation *)navigation {
    
}

// 根据WebView对于即将跳转的HTTP请求头信息和相关信息来决定是否跳转
- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    [webView endEditing:YES];
    decisionHandler([MKWebViewUserContentHandler decideAndHandleWebViewRequest:navigationAction.request
                                                                       webView:webView]);
}

// 根据客户端受到的服务器响应头以及response相关信息来决定是否可以跳转
- (void)webView:(WKWebView *)webView decidePolicyForNavigationResponse:(WKNavigationResponse *)navigationResponse decisionHandler:(void (^)(WKNavigationResponsePolicy))decisionHandler{
    NSString * urlStr = navigationResponse.response.URL.absoluteString;
    NSLog(@"Response后跳转地址：%@",urlStr);
    //允许跳转
    decisionHandler(WKNavigationResponsePolicyAllow);
    //不允许跳转
    //decisionHandler(WKNavigationResponsePolicyCancel);
}

//需要响应身份验证时调用 同样在block中需要传入用户身份凭证
- (void)webView:(WKWebView *)webView didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential * _Nullable credential))completionHandler{
    if (completionHandler) {
        completionHandler(NSURLSessionAuthChallengeUseCredential, nil);
    }
}

//进程被终止时调用
- (void)webViewWebContentProcessDidTerminate:(WKWebView *)webView{
    
}

@end
