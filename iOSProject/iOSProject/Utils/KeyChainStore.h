//
//  KeyChainStore.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//


#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
@interface NSString (UUID)

+ (NSString *)getUUID;

+ (NSString *)getDeviceAnonymousId;

@end

@interface KeyChainStore : NSObject

// 将UUID保存到钥匙串
+ (void)save:(NSString *)service data:(id)data;

// 读取保存到钥匙串的UUID
+ (id)load:(NSString *)service;

// 删除保存到钥匙串的UUID
+ (void)deleteKeyData:(NSString *)service;

@end

