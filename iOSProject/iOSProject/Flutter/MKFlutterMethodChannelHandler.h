//
//  MKFlutterMethodChannelHandler.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import <Foundation/Foundation.h>

@interface MKFlutterMethodChannelHandler : NSObject

SYNTHESIZE_ARC_SINGLETON_FOR_CLASS_HEADER(MKFlutterMethodChannelHandler)

+ (void)handlerMethod:(FlutterMethodCall * _Nonnull)call
               result:(FlutterResult _Nonnull)result;

@end
