//
//  MKWebViewController.h
//  iOSMain
//
//  Created by shenjie on 2020/11/25.
//

#import "MKWebViewUserContentHandler.h"
#import <WebKit/WebKit.h>

@interface MKWebViewController : BaseViewController

@property (nonatomic, strong, nonnull) WKWebView                            *webView;

///
- (void)goBack;

///
- (void)startLoadRequest:(NSURLRequest * _Nonnull)request;

///
- (void)evaluateJavaScript:(NSString * _Nonnull)jsStr
         completionHandler:(void (^ _Nullable)(_Nullable id result, NSError * _Nullable error))completionHandler;

///
- (void)showNavigationBar:(BOOL)isShow;

@end

