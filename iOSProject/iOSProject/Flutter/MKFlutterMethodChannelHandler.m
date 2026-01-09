//
//  MKFlutterMethodChannelHandler.m
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "MKFlutterMethodChannelHandler.h"

@interface MKFlutterMethodChannelHandler()

@end

@implementation MKFlutterMethodChannelHandler

SYNTHESIZE_ARC_SINGLETON_FOR_CLASS(MKFlutterMethodChannelHandler)

+ (void)handlerMethod:(FlutterMethodCall * _Nonnull)call
               result:(FlutterResult _Nonnull)result {
    NSString *method = call.method;
    if ([method isEqualToString:MKFlutterMethodName_HttpHeaders]) {
        if (result) {
            result(@"");
        }
    }else {
        result(FlutterMethodNotImplemented);
    }
}

@end
