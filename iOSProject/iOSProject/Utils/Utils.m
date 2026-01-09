//
//  Utils.m
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "Utils.h"
#import "BaseNavigationController.h"
#import "ValidObjc.h"

@implementation Utils

+ (__kindof UIViewController *)getCurrentVC {
    __kindof UIViewController *reController = nil;
    __kindof UIViewController *rootViewController = [[UIApplication sharedApplication].keyWindow rootViewController];
    if (rootViewController!=nil)
    {
        if ([rootViewController isKindOfClass:[UITabBarController class]]) {
            reController = [(UITabBarController *)rootViewController selectedViewController];
        } else if ([rootViewController isKindOfClass:[UINavigationController class]]){
            reController = [(UINavigationController *)rootViewController topViewController];
        } else {
            reController = rootViewController;
        }
        
        __kindof UIViewController * tempViewController = reController;
        while ([(UIViewController *)tempViewController presentedViewController]!=nil) {
            tempViewController = [(UIViewController *)tempViewController presentedViewController];
        }
        if (tempViewController!=nil) {
            if ([tempViewController isKindOfClass:[UINavigationController class]]
                && ![tempViewController isKindOfClass:[UIImagePickerController class]]) {
                reController = [(UINavigationController *)tempViewController topViewController];
            } else {
                reController = tempViewController;
            }
        }
    }
    return reController;
}

+ (void)pushToViewController:(NSString*)aClassName animated:(BOOL)animated {
    if (![ValidObjc validString:aClassName]) return;
    Class cls = NSClassFromString(aClassName);
    id obj = [[cls alloc] init];
    if ([obj isKindOfClass:[UIViewController class]]) {
        UIViewController * vc = (UIViewController*)obj;
        UIViewController * top = [Utils getCurrentVC];
        if (top.navigationController) {
            [top.navigationController pushViewController:vc animated:animated];
        } else {
            BaseNavigationController * nav = [[BaseNavigationController alloc] initWithRootViewController:vc];
            [top presentViewController:nav animated:animated completion:nil];
        }
    }
}

+ (void)popToViewController:(NSString*)aClassName animated:(BOOL)animated {
    if (![ValidObjc validString:aClassName]) return;
    Class cls = NSClassFromString(aClassName);
    id obj = [[cls alloc] init];
    if ([obj isKindOfClass:[UIViewController class]]) {
        UIViewController * vc = (UIViewController*)obj;
        UIViewController * top = [Utils getCurrentVC];
        if (top.navigationController) {
            [top.navigationController popToViewController:vc animated:animated];
        }
    }
}

// 获取请求头
+(NSMutableDictionary *)getRequestHeader {
    NSMutableDictionary * dic = [NSMutableDictionary dictionary];
    NSString *accessToken = @"4915100000002bf8435048e31c368d8f8f3e9792cbded";
    NSString *jwt_Token = @"eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI5MGYwZmMwYi0wMGMxLTQ0ZGUtOThkNy1lNDNlYmFlOWY0MzciLCJpc3MiOiJhcHAtYXBpLXY2Iiwic3ViIjoiYXBwIiwiVXNlcklkIjoxMjUyMTQzODYsInR0bHMiOjg2NzAwMCwiVXNlclR5cGUiOiIxIiwiZXhwIjoxNjIyODA0MzMxLCJuYmYiOjE2MjE5MzczMzF9.UcPW-9TT9fILP86zofHaZpTcsb0_gfKieEDFcKLviUw";
    NSString *deviceType = @"2";
    NSString *requestId = @"1621936976";
    NSString *version = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
    NSString *userNameid = @"125214386";
    long long timeInterval = [[NSDate date] timeIntervalSince1970]*1000;
    [dic setObject:jwt_Token forKey:@"Jwt-Token"];
    [dic setValue:@"" forKey:@"userIP"];
    [dic setObject:deviceType forKey:@"device"];
    [dic setObject:@"2" forKey:@"application"];
    [dic setObject:@"0" forKey:@"role"];
    [dic setObject:@"0" forKey:@"clientType"];
    [dic setObject:accessToken forKey:@"accessUser"];
    [dic setObject:version forKey:@"version"];
    [dic setValue:requestId forKey:@"requestId"];
    [dic setValue:userNameid forKey:@"uid"];
    [dic setValue:[NSString stringWithFormat:@"%lld",timeInterval] forKey:@"time"];
    NSString *key = @"";
    NSArray *keysArray = [dic allKeys];
    NSArray *resultArray = [keysArray sortedArrayUsingComparator:^NSComparisonResult(id obj1, id obj2) {
        return [obj1 compare:obj2 options:NSLiteralSearch];
    }];
    for (NSString *categoryId in resultArray) {
        key = [NSString stringWithFormat:@"%@%@",key, [dic objectForKey:categoryId]];
    }
    key = [key stringByReplacingOccurrencesOfString:@" " withString:@""];
    [dic setValue:[key md5String] forKey:@"token"];
    return dic;
}

@end
