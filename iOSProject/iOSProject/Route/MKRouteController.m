//
//  RouteController.m
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "MKRouteController.h"
#import "BaseNavigationController.h"
#import "UIStructHelper.h"

@implementation MKRouteController

#pragma mark - Public
#pragma mark __________Push__________
+ (__kindof UIViewController *)pushToViewController:(NSString *)targetVcClsName
                                          parameter:(id)parameter
                                           animated:(BOOL)animated {
    return [self openTargetVc:targetVcClsName
                    parameter:parameter
                         from:[Utils getCurrentVC]
                      present:NO
                     animated:animated];
}

#pragma mark __________Present__________
+ (__kindof UIViewController *)presentViewController:(NSString *)targetVcClsName
                                           parameter:(id)parameter
                                            animated:(BOOL)animated {
    return [self openTargetVc:targetVcClsName
                    parameter:parameter
                         from:[Utils getCurrentVC]
                      present:YES
                     animated:animated];
}

#pragma mark __________Back__________
+ (void)popViewController:(BOOL)animated {
    [[Utils getCurrentVC].navigationController popViewControllerAnimated:animated];
}

+ (void)dismissViewController:(BOOL)animated
                   completion:(void (^)(void))completion {
    [[Utils getCurrentVC] dismissViewControllerAnimated:animated
                                                               completion:completion];
}

#pragma mark __________Common__________
+ (__kindof UIViewController *)openTargetVc:(NSString *)targetVcClsName
                                  parameter:(id)parameter
                                       from:(__kindof UIViewController *)from
                                    present:(BOOL)present
                                   animated:(BOOL)animated {
    __block __kindof UIViewController *reVC = nil;
    if (targetVcClsName) {
        Class vcCls = NSClassFromString(targetVcClsName);
        if (vcCls) {
            [Tabs enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if ([obj isEqualToString:targetVcClsName]) {
                    reVC = [[UIStructHelper sharedInstance] selectTabAtIndex:idx
                                                                     parameter:parameter];
                    *stop = YES;
                }
            }];
            if (!reVC) {
                reVC = [[vcCls alloc] init];
                __kindof UIViewController *currentVC = from?:[Utils getCurrentVC];
                if (parameter && [reVC respondsToSelector:@selector(setParameter:)]) {
                    [reVC setParameter:parameter];
                }
                if (present) {
                    BaseNavigationController *navController = [[BaseNavigationController alloc] initWithRootViewController:reVC];
                    navController.modalPresentationStyle = UIModalPresentationFullScreen;
                    [currentVC presentViewController:navController animated:animated completion:^{
                        NSLog(@"Present VC Completion!");
                    }];
                } else {
                    __kindof UINavigationController *navController = nil;
                    if ([currentVC isKindOfClass:[UINavigationController class]]) {
                        navController = currentVC;
                    } else {
                        navController = currentVC.navigationController;
                    }
                    if (navController) {
                        [navController pushViewController:reVC animated:animated];
                    } else {
                        reVC = nil;
                    }
                }
            }
        }
    }
    return reVC;
}

@end
