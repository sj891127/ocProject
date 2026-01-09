//
//  BasicViewController.h
//  iOSBasic
//
//  Created by shenjie on 2020/11/4.
//

#import <UIKit/UIKit.h>
#import "StatusView.h"
#import "NavigationView.h"

NS_ASSUME_NONNULL_BEGIN

@interface BaseViewController : UIViewController
@property (nonatomic, strong) id    parameter;
// 状态栏
@property (nonatomic, strong) StatusView *statusBar;
// 导航栏
@property (nonatomic, strong) NavigationView *navigationBar;
//标题
@property (nonatomic, copy) NSString * title;
// 是否显示导航
- (void)isNavigationShow:(BOOL)show;
// 返回按钮是否显示
- (void)isBackButtonShow:(BOOL)show;
/// 返回按钮方法, 若需要自定义返回事件请覆写此方法
- (void)backButtonClicked:(UIButton *)sender;
@end

NS_ASSUME_NONNULL_END
