//
//  SystemInfoUtil.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN

@interface SystemInfoUtil : NSObject
+ (NSString *)getDeviceUDID;
+ (NSString *)getAppVersion;
+ (NSString *)getBuildNumber;
+ (NSString *)getDeviceModel;
+ (NSString *)getDeviceName;
+ (NSString *)getDeviceVersion;
+ (void)getIdfaAuthorize;
+ (NSString *)getDeviceUUID;
+ (NSString *)getBundleId;
+ (uint64_t)getTotalDiskSpace;
+ (uint64_t)getFreeDiskSpace;
+ (NSString *)localTimeZone;
// 获取当前应用的内存占用情况，和Xcode数值相近
+ (NSString *)getMemoryUsage;
// 获取当前应用在CPU中的占有率
+ (NSString *)getCpuUsage;
// 获取电池电量
+ (NSString *)getBatteryLevel;
// 获取当前网络类型
+ (NSString *)getNetworkType;
+ (NSString *)getSIMOperator;
+ (NSString *)fileSizeToString:(unsigned long long)fileSize;
+ (BOOL)getProxyStatus;
+ (NSString*)headerDeviceModel;
+ (float)mkRatio;
//适配
+ (float)mk_px;
+ (float)landscapeRatio;
+ (float)landscapeImageRatio;
+ (float)ipadRatio;
+ (BOOL)isIPad;
@end

NS_ASSUME_NONNULL_END
