//
//  SystemInfoUtil.m
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "SystemInfoUtil.h"
#import "OpenUDID.h"
#import <sys/utsname.h>
#import <mach/mach.h>
#import <mach/task.h>
#import <mach/task_info.h>
#import <mach/vm_map.h>
#import <mach/mach_init.h>
#import <mach/thread_act.h>
#import <mach/thread_info.h>
#import "ValidObjc.h"
#import <SystemConfiguration/CaptiveNetwork.h>
#import <CoreTelephony/CTTelephonyNetworkInfo.h>
#import <CoreTelephony/CTCarrier.h>
#import "KeyChainStore.h"
#import "NetWorkStatus.h"
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_14_0
#import <AppTrackingTransparency/AppTrackingTransparency.h>
#else
#endif

@implementation SystemInfoUtil

+ (NSString *)getDeviceUDID {
    return [OpenUDID value];
}

+ (NSString *)getAppVersion {
    return [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
}

+ (NSString *)getBuildNumber {
    return [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleVersion"];
}

+ (NSString *)getDeviceModel {
    return [UIDevice currentDevice].model;
}

+ (NSString *)getDeviceVersion {
    return [UIDevice currentDevice].systemVersion;
}

+ (NSString *)getDeviceName {
    struct utsname systemInfo;
    uname(&systemInfo);
    return [NSString stringWithCString:systemInfo.machine
                              encoding:NSUTF8StringEncoding];
}

// 获取IDFA授权
+ (void)getIdfaAuthorize {
    
//#if __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_14_0
//    if (@available(iOS 14.0, *)) {
//        if ([[MKUserDefaults getUserDefaultsWithKey:MKIdfaAuthorizeStatusKey] boolValue]) {
//            [FBSDKSettings setAdvertiserTrackingEnabled:YES];
//            [FBSDKSettings setAdvertiserIDCollectionEnabled:YES];
//            return;
//        }
//        [ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(ATTrackingManagerAuthorizationStatus status) {
//            [MKUserDefaults saveObject:@(YES) key:MKIdfaAuthorizeStatusKey];//已经进行过授权
//            if (status == ATTrackingManagerAuthorizationStatusAuthorized) {
//                // 已授权
//                [FBSDKSettings setAdvertiserTrackingEnabled:YES];
//                [FBSDKSettings setAdvertiserIDCollectionEnabled:YES];
//                NSLog(@"授权成功!");
//            } else {
//                // 此时用户点击拒绝则无法读取
//                // 已授权
//                [FBSDKSettings setAdvertiserTrackingEnabled:NO];
//                [FBSDKSettings setAdvertiserIDCollectionEnabled:NO];
//                NSLog(@"授权失败!");
//            }
//        }];
//    }
//#else
//    [FBSDKSettings setAdvertiserTrackingEnabled:YES];
//    [FBSDKSettings setAdvertiserIDCollectionEnabled:YES];
//#endif
}

//+ (NSString *)getDeviceIdfa {
//    if ([ASIdentifierManager.sharedManager isAdvertisingTrackingEnabled]) {
//        NSString *idfa = [ASIdentifierManager.sharedManager advertisingIdentifier].UUIDString;
//        return idfa;
//    }else {
//        NSLog(@"用户开启了限制广告追踪");
//        return @"";
//    }
//}

+ (NSString *)getDeviceUUID {
    //改为神策方式获取，与神策保持一致
    NSString *deviceId;
    Class SAIdentifier = NSClassFromString(@"SAIdentifier");
    SEL uniqueHardwareId = NSSelectorFromString(@"uniqueHardwareId");
    if ([SAIdentifier respondsToSelector:uniqueHardwareId]) {
        deviceId = ((NSString * (*)(id, SEL))[SAIdentifier methodForSelector:uniqueHardwareId])(SAIdentifier, uniqueHardwareId);
    }
    if (ValidString(deviceId)) {
        return deviceId;
    }
    return SafeString([NSString getUUID]);
}

+ (NSString *)getBundleId {
    return [[NSBundle mainBundle] bundleIdentifier];
}

+ (uint64_t)getTotalDiskSpace {
    return getDiskspaceByType(0);
}

+ (uint64_t)getFreeDiskSpace {
    return getDiskspaceByType(1);
}

+ (NSString *)localTimeZone {
    NSTimeZone *zone = [NSTimeZone localTimeZone];
    return zone.name;
}

// 获取当前应用的内存占用情况，和Xcode数值相近
+ (NSString *)getMemoryUsage {
    task_vm_info_data_t vmInfo;
    mach_msg_type_number_t count = TASK_VM_INFO_COUNT;
    if(task_info(mach_task_self(), TASK_VM_INFO, (task_info_t) &vmInfo, &count) == KERN_SUCCESS) {
        return [NSString stringWithFormat:@"%.2f MB",(double)vmInfo.phys_footprint / (1024 * 1024)];
    } else {
        return @"-1.0 MB";
    }
}

+ (NSString *)getCpuUsage {
    kern_return_t           kr;
    thread_array_t          threadList;         // 保存当前Mach task的线程列表
    mach_msg_type_number_t  threadCount;        // 保存当前Mach task的线程个数
    thread_info_data_t      threadInfo;         // 保存单个线程的信息列表
    mach_msg_type_number_t  threadInfoCount;    // 保存当前线程的信息列表大小
    thread_basic_info_t     threadBasicInfo;    // 线程的基本信息
    // 通过“task_threads”API调用获取指定 task 的线程列表
    //  mach_task_self_，表示获取当前的 Mach task
    kr = task_threads(mach_task_self(), &threadList, &threadCount);
    if (kr != KERN_SUCCESS) {
        return @"-1";
    }
    double cpuUsage = 0;
    for (int i = 0; i < threadCount; i++) {
        threadInfoCount = THREAD_INFO_MAX;
        // 通过“thread_info”API调用来查询指定线程的信息
        //  flavor参数传的是THREAD_BASIC_INFO，使用这个类型会返回线程的基本信息，
        //  定义在 thread_basic_info_t 结构体，包含了用户和系统的运行时间、运行状态和调度优先级等
        kr = thread_info(threadList[i], THREAD_BASIC_INFO, (thread_info_t)threadInfo, &threadInfoCount);
        if (kr != KERN_SUCCESS) {
            return @"-1";
        }
        threadBasicInfo = (thread_basic_info_t)threadInfo;
        if (!(threadBasicInfo->flags & TH_FLAGS_IDLE)) {
            cpuUsage += threadBasicInfo->cpu_usage;
        }
    }
    // 回收内存，防止内存泄漏
    vm_deallocate(mach_task_self(), (vm_offset_t)threadList, threadCount * sizeof(thread_t));
    return [NSString stringWithFormat:@"%.2f%%",cpuUsage / (double)TH_USAGE_SCALE * 100.0];
}

// 获取电池电量
+ (NSString *)getBatteryLevel {
    UIDevice *myDevice = [UIDevice currentDevice];
    [myDevice setBatteryMonitoringEnabled:YES];
    float batteryLevel = [myDevice batteryLevel];
    return [NSString stringWithFormat:@"%.0f%%",batteryLevel*100];
}

// 获取当前网络类型
+ (NSString *)getNetworkType {
    Class SACommonUtility = NSClassFromString(@"SACommonUtility");
    SEL currentNetworkStatus = NSSelectorFromString(@"currentNetworkStatus");
    if ([SACommonUtility respondsToSelector:currentNetworkStatus]) {
        NSString *netWorkType = ((NSString * (*)(id, SEL))[SACommonUtility methodForSelector:currentNetworkStatus])(SACommonUtility, currentNetworkStatus);
        return netWorkType;
    }
    return [NetWorkStatus currentNetWorkType];
}

+ (NSString *)getSIMOperator {
    CTTelephonyNetworkInfo *networkInfo = [[CTTelephonyNetworkInfo alloc] init];
    CTCarrier *carrier = networkInfo.subscriberCellularProvider;
    NSString *carrier_country_code = carrier.isoCountryCode;

    if (carrier_country_code == nil) {
        carrier_country_code = @"";
    }
    //国家编号
    NSString *CountryCode = carrier.mobileCountryCode;

    if (CountryCode == nil) {
        CountryCode = @"";
    }
    //网络供应商编码
    NSString *NetworkCode = carrier.mobileNetworkCode;
    if (NetworkCode == nil) {
        NetworkCode = @"";
    }
    NSString *mobile_country_code = [NSString stringWithFormat:@"%@%@",CountryCode,NetworkCode];
    if (mobile_country_code == nil) {
        mobile_country_code = @"";
    }
    NSString *carrier_name = nil;    //网络运营商的名字
    NSString *code = [carrier mobileNetworkCode];
    if ([code isEqualToString:@"00"] || [code isEqualToString:@"02"] || [code isEqualToString:@"07"]) {
        // ret = @"移动"
        carrier_name = @"CMCC";
      }
    if ([code isEqualToString:@"03"] || [code isEqualToString:@"05"]) {
        // ret = @"电信";
        carrier_name =  @"CTCC";
    }
    if ([code isEqualToString:@"01"] || [code isEqualToString:@"06"]) {
        // ret = @"联通";
        carrier_name =  @"CUCC";
    }
    if (code == nil) {
        carrier_name = @"无运营商";
    } else {
        carrier_name = [NSString stringWithFormat:@"%@",[carrier.carrierName stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
    }
    return carrier_name ? carrier_name : @"";
}


// 0 - total,  1 - free
uint64_t getDiskspaceByType(int type){
    uint64_t totalSpace = 0;
    uint64_t totalFreeSpace = 0;
    NSError *error = nil;
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSDictionary *dictionary = [[NSFileManager defaultManager] attributesOfFileSystemForPath:[paths lastObject] error: &error];
    if (dictionary) {
        NSNumber *fileSystemSizeInBytes = [dictionary objectForKey: NSFileSystemSize];
        NSNumber *freeFileSystemSizeInBytes = [dictionary objectForKey:NSFileSystemFreeSize];
        totalSpace = [fileSystemSizeInBytes unsignedLongLongValue];
        totalFreeSpace = [freeFileSystemSizeInBytes unsignedLongLongValue];
        NSLog(@"Memory Capacity of %llu MiB with %llu MiB Free memory available.", ((totalSpace/1024ll)/1024ll), ((totalFreeSpace/1024ll)/1024ll));
    } else {
        NSLog(@"Error Obtaining System Memory Info: Domain = %@, Code = %ld", [error domain], (long)[error code]);
    }
    if (0 == type) {
        return totalSpace;
    } else {
        return totalFreeSpace;
    }
}

+ (NSString *)fileSizeToString:(unsigned long long)fileSize {
    NSInteger KB = 1024;
    NSInteger MB = KB*KB;
    NSInteger GB = MB*KB;
    if (fileSize < 10)  {
        return @"0 B";
    }else if (fileSize < KB) {
        return @"< 1 KB";
    }else if (fileSize < MB) {
        return [NSString stringWithFormat:@"%.2f KB",((CGFloat)fileSize)/KB];
    }else if (fileSize < GB) {
        return [NSString stringWithFormat:@"%.2f MB",((CGFloat)fileSize)/MB];
    }else {
         return [NSString stringWithFormat:@"%.2f GB",((CGFloat)fileSize)/GB];
    }
}

+ (BOOL)getProxyStatus {
    NSDictionary *proxySettings =  (__bridge NSDictionary *)(CFNetworkCopySystemProxySettings());
    NSArray *proxies = (__bridge NSArray *)(CFNetworkCopyProxiesForURL((__bridge CFURLRef _Nonnull)([NSURL URLWithString:@"http://www.baidu.com"]), (__bridge CFDictionaryRef _Nonnull)(proxySettings)));
    NSDictionary *settings = [proxies objectAtIndex:0];
    NSLog(@"host=%@", [settings objectForKey:(NSString *)kCFProxyHostNameKey]);
    NSLog(@"port=%@", [settings objectForKey:(NSString *)kCFProxyPortNumberKey]);
    NSLog(@"type=%@", [settings objectForKey:(NSString *)kCFProxyTypeKey]);
    if ([[settings objectForKey:(NSString *)kCFProxyTypeKey] isEqualToString:@"kCFProxyTypeNone"]){
        //没有设置代理
        return NO;
    }else{
        //设置代理了
        return YES;
    }
}

+ (NSString*)headerDeviceModel {
    if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPhone) {
        NSString* deviceType = [UIDevice currentDevice].model;
        if ([deviceType isEqualToString:@"iPhone"]) {
            return @"2";//return @"iPhone";
        } else if ([deviceType isEqualToString:@"iPod touch"]) {
            return @"2";//return @"iPhone";
        } else {
            return @"2";//return @"iPhone";
        }
    } else if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
        return @"1";//return @"iPad";
    } else {
        return @"-1";//return @"iPhone";
    }
}

+ (float)mkRatio {
//    return MIN(ScreenWidth, ScreenHeight)/375.f;
    if (IsPortrait) {
        if ([SystemInfoUtil isIPad]) {
            return 1.5;
        }
        return MIN(SCREEN_WIDTH, SCREEN_HEIGHT)/375.f;
    } else {
        if ([SystemInfoUtil isIPad]) {
            return 1.5;
        } else {
            return MIN(SCREEN_WIDTH, SCREEN_HEIGHT)/375.f;
        }
    }
}

//适配
+ (float)mk_px{
    CGFloat min = MIN(SCREEN_WIDTH, SCREEN_HEIGHT);
    if ([SystemInfoUtil isIPad]) {
        if (min<=768) {
            return 1.5;
        }
        if (min<=834) {
            return 1.7;
        }
        return 2.0;
    }
    return min/375.f;
}
+ (float)landscapeRatio {
    if (IsPortrait) {
        return 1.f;
    } else {
        float ra = MAX(SCREEN_WIDTH, SCREEN_HEIGHT)/667.f;
        return ra;
    }
}

+ (float)landscapeImageRatio {
    float ra = MAX(SCREEN_WIDTH, SCREEN_HEIGHT)/667.f;
    return ra;
}

+ (float)ipadRatio {
    if ([SystemInfoUtil isIPad]) {
        return 2.0;
    } else {
        return [SystemInfoUtil mkRatio];
    }
}

+ (BOOL)isIPad {
    return UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad;
}

@end
