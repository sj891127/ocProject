//
//  RouteController.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import "BaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface MKRouteController : NSObject

+ (__kindof UIViewController * _Nullable)pushToViewController:(NSString * _Nonnull)targetVcClsName
                                                    parameter:(id _Nullable)parameter
                                                     animated:(BOOL)animated;


+ (__kindof UIViewController * _Nullable)presentViewController:(NSString * _Nonnull)targetVcClsName
                                                     parameter:(id _Nullable)parameter
                                                      animated:(BOOL)animated;


+ (__kindof UIViewController * _Nullable)openTargetVc:(NSString * _Nonnull)targetVcClsName
                                            parameter:(id _Nullable)parameter
                                                 from:(__kindof UIViewController * _Nullable)from
                                              present:(BOOL)present
                                             animated:(BOOL)animated;

+ (void)popViewController:(BOOL)animated;


+ (void)dismissViewController:(BOOL)animated
                   completion:(void (^)(void))completion;
@end

NS_ASSUME_NONNULL_END
