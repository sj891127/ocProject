//
//  Utils.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface Utils : NSObject

//获取当前VC
+ (__kindof UIViewController *)getCurrentVC;

// 跳转指定VC
+ (void)pushToViewController:(NSString*)aClassName animated:(BOOL)animated;

//返回指定VC
+ (void)popToViewController:(NSString*)aClassName animated:(BOOL)animated;
+(NSMutableDictionary *)getRequestHeader;
@end

NS_ASSUME_NONNULL_END
