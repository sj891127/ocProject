//
//  MKPlatformRouterImp.m
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "MKPlatformRouterImp.h"
#import <flutter_boost/FlutterBoost.h>
#import "MKFlutterViewController.h"

#define MKNativeControllerMapping @{ \
@"flutterOpenWebview": @"MKWebViewController", \
@"key2": @"vc2", \
@"key3": @"vc3", \
}

@interface MKPlatformRouterImp()

@end

@implementation MKPlatformRouterImp

#pragma mark - FLBPlatform
- (void)open:(NSString *)name
   urlParams:(NSDictionary *)params
        exts:(NSDictionary *)exts
  completion:(void (^)(BOOL))completion {
    BOOL isNative = [MKNativeControllerMapping objectForKey:name]!=nil;
    BOOL animated = [exts[@"animated"] boolValue];
    BOOL present = [exts[@"present"] boolValue];
    if (present) {
        [self present:name
            urlParams:params
                 exts:exts
           completion:completion];
    } else {
        __kindof UIViewController *currentVc = [Utils getCurrentVC];
        __kindof UINavigationController *navC = nil;
        if ([currentVc isKindOfClass:[UINavigationController class]]) {
            navC = currentVc;
        } else {
            navC = currentVc.navigationController;
        }
        if (isNative) {
            //打开Native页面
            NSString *VC = [MKNativeControllerMapping objectForKey:name];
            [MKRouteController openTargetVc:VC
                                  parameter:[params objectForKey:@"routeUrl"]
                                       from:nil
                                    present:NO
                                   animated:YES];
        } else {
            //打开Flutter页面
            MKFlutterViewController *vc = MKFlutterViewController.new;
            [vc setName:name params:params];
            [navC pushViewController:vc animated:animated];
        }
        NSInteger pop = [exts[@"pop"] integerValue];
        
        if (pop>0) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                NSInteger existCount = navC.viewControllers.count;
                if (pop<existCount) {
                    NSMutableArray *toStored = [NSMutableArray array];
                    [navC.viewControllers enumerateObjectsUsingBlock:^(__kindof UIViewController * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                        if (idx<(existCount-1-pop) || idx==(existCount-1)) {
                            [toStored addObject:obj];
                        }
                    }];
                    navC.viewControllers = toStored;
                }
            });
        }
        if(completion) {
            completion(YES);
        }
    }
}

- (void)present:(NSString *)name
      urlParams:(NSDictionary *)params
           exts:(NSDictionary *)exts
     completion:(void (^)(BOOL))completion {
    BOOL isNative = [MKNativeControllerMapping objectForKey:name]!=nil;
    BOOL animated = [exts[@"animated"] boolValue];
    if (isNative) {
        //打开Native页面
        [MKRouteController presentViewController:name
                                       parameter:params
                                        animated:animated];
        if(completion)
            completion(YES);
    } else {
        //打开Flutter页面
        MKFlutterViewController *vc = MKFlutterViewController.new;
        [vc setName:name params:params];
        [[Utils getCurrentVC] presentViewController:vc
                                                             animated:animated
                                                           completion:^{
            if(completion) {
                completion(YES);
            }
        }];
    }
}

- (void)close:(NSString *)uid
       result:(NSDictionary *)result
         exts:(NSDictionary *)exts
   completion:(void (^)(BOOL))completion {
    BOOL animated = YES;
    if (exts[@"animated"]) {
        animated = [exts[@"animated"] boolValue];
    }
    BOOL dismiss = [exts[@"dismiss"] boolValue];
    MKFlutterViewController *vc = (MKFlutterViewController *)[Utils getCurrentVC];
    __kindof UINavigationController *navC = nil;
    if ([vc isKindOfClass:[UINavigationController class]]) {
        navC = (UINavigationController *)vc;
    } else {
        navC = vc.navigationController;
    }
    if([vc isKindOfClass:FlutterViewController.class]
       && [vc.uniqueIDString isEqual: uid]){
        if (dismiss
            || (vc.presentingViewController
                && vc.navigationController.viewControllers.count==1)) {
            [vc dismissViewControllerAnimated:animated completion:^{
                       if (completion) {
                           completion(YES);
                       }
                   }];
        } else {
            [vc.navigationController popViewControllerAnimated:animated];
            if (completion) {
                completion(YES);
            }
        }
    } else {
        if (navC.viewControllers.count>1) {
            [navC popViewControllerAnimated:animated];
            if (completion) {
                completion(YES);
            }
        } else {
            [navC dismissViewControllerAnimated:YES
                                     completion:^{
                if (completion) {
                    completion(YES);
                }
            }];
        }
    }
}

@end
