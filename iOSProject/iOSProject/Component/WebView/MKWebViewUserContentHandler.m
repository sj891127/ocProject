//
//  MKWebViewHandler.m
//  iOSMain
//
//  Created by shenjie on 2020/11/25.
//

#import "MKWebViewUserContentHandler.h"
#import "MKWeakWebViewScriptMessageDelegate.h"
#import "MKPayHelper.h"

#define MKMsgName                   @"MKAPPWebViewJavascriptBridge"

#pragma mark - MKWebViewBridgeMethod
#define MsgKey_IAP                  @"iap"


#pragma mark - MKWebViewUserContentHandler
@interface MKWebViewUserContentHandler () <WKScriptMessageHandler>

@property (nonatomic, strong) NSString                  *selectImageCallbackMethod;

@end

@implementation MKWebViewUserContentHandler

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [[self.class jsToNativeMessages] enumerateObjectsUsingBlock:^(NSString * _Nonnull msgName, NSUInteger idx, BOOL * _Nonnull stop) {
        [self removeScriptMessageHandlerForName:msgName];
    }];
}

- (instancetype)init{
    if (self = [super init]) {
        [self addObserver];
    }
    return self;;
}

#pragma mark - Observer
- (void)addObserver {
    
}

- (void)loginSuccess:(NSNotification *)notice {
    [self.webView reload];
}

#pragma mark - Public
+ (instancetype)generateBridgeUserContent {
    MKWebViewUserContentHandler * wkUController = [[self alloc] init];
    //自定义的WKScriptMessageHandler 是为了解决内存不释放的问题
    MKWeakWebViewScriptMessageDelegate *weakScriptMessageDelegate = [[MKWeakWebViewScriptMessageDelegate alloc] initWithDelegate:wkUController];
    
    [self.jsToNativeMessages enumerateObjectsUsingBlock:^(NSString * _Nonnull msgName, NSUInteger idx, BOOL * _Nonnull stop) {
        [wkUController addScriptMessageHandler:weakScriptMessageDelegate
                                          name:msgName];
    }];
    
    return wkUController;
}

NSString *endPayRedirectURL = nil;
+ (WKNavigationActionPolicy)decideAndHandleWebViewRequest:(NSURLRequest *)request
                                                  webView:(WKWebView *)webView {
    WKNavigationActionPolicy decide = WKNavigationActionPolicyAllow;
    
    NSString *scheme = [request.URL scheme];
    NSString *urlString = [[request URL] absoluteString];
    NSString *absoluteString = urlString.stringByRemovingPercentEncoding;
    NSLog(@"发送跳转请求：%@",absoluteString);
    return WKNavigationActionPolicyCancel;
}

#pragma mark - Private
#pragma mark __________Message Def__________
+ (NSArray<NSString *> *)jsToNativeMessages {
    NSMutableArray *reArr = [NSMutableArray array];
    [reArr addObject:MKMsgName];
    
    return reArr;
}

- (void)closeWebView {
    [MKRouteController popViewController:YES];
}

- (void)back {
    if ([self.webView canGoBack]) {
        [self.webView goBack];
    } else {
        [self closeWebView];
    }
}

- (void)iap:(NSDictionary *)product {
    [MKPayHelper startIAP:[NSString stringWithFormat:@"%@", [product objectForKey:@"id"]]];
}

#pragma mark - WKScriptMessageHandler
- (void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message{
    NSLog(@"name:%@\\\\n body:%@\\\\n frameInfo:%@\\\\n",message.name, message.body, message.frameInfo);
    NSDictionary *msgDic = [NSJSONSerialization JSONObjectWithData:[message.body dataUsingEncoding:NSUTF8StringEncoding]
                                                           options:0
                                                             error:nil];
    NSString *key = [msgDic objectForKey:@"key"];
    id args = [msgDic objectForKey:@"args"];
    NSString *callbackJsMethodName = nil;
    if ([args isKindOfClass:[NSDictionary class]]) {
        callbackJsMethodName = [args objectForKey:@"callJs"];
    }
    //todo
    if ([key isEqualToString:MsgKey_IAP]) {
        [self iap:args];
    } else {
        
    }
}

#pragma mark - MKWebViewImagePickerDelegate
- (void)imageDidSelected:(NSString *)imageUrl {
    if (imageUrl && self.selectImageCallbackMethod) {
        NSString *params = [@{@"imageUrls": @[imageUrl]} jsonStringEncoded];
        NSString *jsStr = [NSString stringWithFormat:@"%@('%@')", self.selectImageCallbackMethod, params];
        [self.webView evaluateJavaScript:jsStr
                       completionHandler:^(id _Nullable result, NSError * _Nullable error) {
            if (error) {
                NSLog(@"select image error:%@", error.localizedDescription);
            }
        }];
    }
}

@end
