//
//  MKWebViewHandler.h
//  iOSMain
//
//  Created by shenjie on 2020/11/25.
//

#import <Foundation/Foundation.h>
#import <WebKit/WebKit.h>
#import <JavaScriptCore/JavaScriptCore.h>


@interface MKWebViewUserContentHandler : WKUserContentController

@property (nonatomic, weak) WKWebView       *webView;


+ (instancetype)generateBridgeUserContent;
+ (WKNavigationActionPolicy)decideAndHandleWebViewRequest:(NSURLRequest *)request
                                                  webView:(WKWebView *)webView;


@end
