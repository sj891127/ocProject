//
//  NetWorkStatus.m
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "NetWorkStatus.h"

#import "Reachability.h"

@implementation NetWorkStatus

+ (NetworkReachabilityStatus)currentNetWorkStatus {
    NetworkReachabilityStatus status;
    Reachability *reachability = [Reachability reachabilityWithHostName:@"www.baidu.com"];
    switch([reachability currentReachabilityStatus]){
        case NotReachable:
            status = NetworkReachabilityStatusNotReachable;
            break;
        case ReachableViaWiFi:
            status = NetworkReachabilityStatusReachableViaWiFi;
            break;
        case ReachableViaWWAN:
            status = NetworkReachabilityStatusReachableViaWWAN;
            break;
    }
    return status;
}

+ (NSString *)currentNetWorkType {
    NSString *type = @"";
    switch ([NetWorkStatus currentNetWorkStatus]) {
        case NetworkReachabilityStatusNotReachable:
            type = @"NotReachable";
            break;
        case NetworkReachabilityStatusReachableViaWiFi:
            type = @"WiFi";
            break;
        case NetworkReachabilityStatusReachableViaWWAN:
            type = @"4G";
            break;
        default:
            break;
    }
    return type;
}

+ (BOOL)isNotReachable {
    return [NetWorkStatus currentNetWorkStatus]==NetworkReachabilityStatusNotReachable;
}

/// 网络状态
+ (BOOL)networkError {
    return [NetWorkStatus isNotReachable];
}

@end
