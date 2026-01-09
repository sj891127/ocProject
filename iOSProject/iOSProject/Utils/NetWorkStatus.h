//
//  NetWorkStatus.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, NetworkReachabilityStatus) {
    NetworkReachabilityStatusNotReachable     = 0,
    NetworkReachabilityStatusReachableViaWWAN = 1,
    NetworkReachabilityStatusReachableViaWiFi = 2,
};



@interface NetWorkStatus : NSObject

+ (NetworkReachabilityStatus)currentNetWorkStatus;

+ (NSString *)currentNetWorkType;

+ (BOOL)isNotReachable;

/// 网络状态
+ (BOOL)networkError;
@end
