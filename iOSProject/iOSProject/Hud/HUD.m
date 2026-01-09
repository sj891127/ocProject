//
//  HUD.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//


#import "HUD.h"
#import <MBProgressHUD.h>

static const CGFloat delayTime = 1.5f;

@interface HUD ()
@property (nonatomic, assign) BOOL isHUDing;
@end

@implementation HUD

+ (instancetype)shared {
    static HUD *hud = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        hud = [[HUD alloc] init];
    });
    return hud;
}

- (void)hideHUDAfterDelay:(NSTimeInterval)delay {
    [self performSelector:@selector(hideHUD) withObject:nil afterDelay:delay];
}
- (void)hideHUD {
    self.isHUDing = NO;
}

+ (void)showLoading{
    return [self showLoadingInView:nil];
}

+ (void)showLoadingInView:(UIView *)view {
    if (!view) {
        view = [UIApplication sharedApplication].delegate.window;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        MBProgressHUD* hud = [MBProgressHUD HUDForView:view];
        if (!hud || (hud && hud.tag != 222)) {
            [hud hideAnimated:NO];
            hud = [MBProgressHUD showHUDAddedTo:view animated:YES];
            hud.tag = 222;
            hud.bezelView.color = [UIColor blackColor];
            hud.contentColor = [UIColor whiteColor];
            hud.removeFromSuperViewOnHide = YES;
        }
    });
}

+ (void)showLoadingInView:(UIView *)view
                     text:(NSString *)text {
    if (!view) {
        view = [UIApplication sharedApplication].delegate.window;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        MBProgressHUD* hud = [MBProgressHUD HUDForView:view];
        if (!hud || (hud && hud.tag != 222)) {
            [hud hideAnimated:NO];
            hud = [MBProgressHUD showHUDAddedTo:view animated:YES];
            hud.tag = 222;
            hud.bezelView.color = [UIColor blackColor];
            hud.contentColor = [UIColor whiteColor];
            hud.removeFromSuperViewOnHide = YES;
            hud.label.text = SafeString(text);
        }
    });
}

/**
 隐藏加载视图
 */
+ (void)hiddenLoading {
    if ([NSThread isMainThread]) {
        [self hiddenLoadingForView:nil];
    }else {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self hiddenLoadingForView:nil];
        });
    }
}

/**
 隐藏加载视图
 */
+ (void)hiddenLoadingForView:(UIView *)view {
    if (!view) {
        view = [UIApplication sharedApplication].delegate.window;
    }
    [MBProgressHUD hideHUDForView:view animated:YES];
}

+ (void)showText:(NSString *)text inView:(UIView *)view {
    if (!ValidString(text)) {
        return;
    }
    if (!view) {
        [HUD showText:text];
        return;
    }
    if ([HUD shared].isHUDing) {
        return;
    }
    [HUD shared].isHUDing = YES;
    MBProgressHUD *hud = [MBProgressHUD showHUDAddedTo:view animated:YES];;
    hud.mode = MBProgressHUDModeText;
    hud.label.text = text;
    hud.bezelView.style = MBProgressHUDBackgroundStyleSolidColor;
    hud.bezelView.backgroundColor = [UIColor colorWithHex:0x000000 andAlpha:0.7];
    hud.bezelView.layer.cornerRadius = 20*MKRatio;
    hud.label.textColor = UIColor.whiteColor;
    hud.label.font = [UIFont systemFontOfSize:14*MKRatio];
    [hud hideAnimated:YES afterDelay:delayTime];
    [[HUD shared] hideHUDAfterDelay:delayTime];
}

+ (void)showText:(NSString *)text {
    if (!ValidString(text)) {
        return;
    }
    if ([HUD shared].isHUDing) {
        return;
    }
    [HUD shared].isHUDing = YES;
    MBProgressHUD *hud = [MBProgressHUD showHUDAddedTo:KeyWindow animated:YES];;
    hud.mode = MBProgressHUDModeText;
    hud.label.text = text;
    hud.bezelView.style = MBProgressHUDBackgroundStyleSolidColor;
    hud.bezelView.backgroundColor = [UIColor colorWithHex:0x000000 andAlpha:0.7];
    hud.bezelView.layer.cornerRadius = 20*MKRatio;
    hud.label.textColor = UIColor.whiteColor;
    hud.label.font = [UIFont systemFontOfSize:14*MKRatio];
    [hud hideAnimated:YES afterDelay:delayTime];
    [[HUD shared] hideHUDAfterDelay:delayTime];
}

+ (void)showText:(NSString *)text afterDelay:(NSTimeInterval)delay{
    [self showText:text afterDelay:delay location:LocationTypeMiddle inView:nil];
}

+ (void)showText:(NSString *)text location:(LocationType)location{
    [self showText:text afterDelay:delayTime location:location inView:nil];
}

/**
 显示文字提示，自动消失
 
 @param text 提示文字
 @param delay 多长时间后消失，默认2.0秒
 @param location 显示位置，默认中间显示
 @param view 在哪个视图上显示，默认在window上
 */
+ (void)showText:(NSString *)text
      afterDelay:(NSTimeInterval)delay
        location:(LocationType)location
          inView:(UIView *)view {
    
    if (!ValidString(text)) {
        return;
    }
    if ([HUD shared].isHUDing) {
        return;
    }
    [HUD shared].isHUDing = YES;
    if (!view) {
        view = [UIApplication sharedApplication].delegate.window;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        MBProgressHUD* existHud = [MBProgressHUD HUDForView:view];
        if (existHud) {
            [existHud hideAnimated:NO];
        }
        MBProgressHUD* hud = [MBProgressHUD showHUDAddedTo:view animated:YES];
        hud.mode = MBProgressHUDModeText;
        hud.bezelView.color = [UIColor blackColor];
        hud.contentColor = [UIColor whiteColor];
        hud.removeFromSuperViewOnHide = YES;
        hud.detailsLabel.text = text;
        hud.detailsLabel.font = [UIFont systemFontOfSize:14*MKRatio];
        if (location == LocationTypeBottom) {
            hud.offset = CGPointMake(0, MBProgressMaxOffset);
        }
        if (location == LocationTypeBelow) {
            hud.offset = CGPointMake(0, SCREEN_HEIGHT/4.0);
        }
        [hud hideAnimated:YES afterDelay:delay];
        [[HUD shared] hideHUDAfterDelay:delayTime];
    });
}

// MARK: - toast

/// toast 提示, 点击穿透
/// @param msg 提示信息
+ (void)toast:(NSString*)msg {
    [self toast:msg inView:nil];
}

/// toast 提示, 点击穿透
/// @param msg 提示信息
/// @param view 在哪个视图上
+ (void)toast:(NSString*)msg inView:(UIView*)view {
    if (!ValidString(msg)) {
        return;
    }
    if ([HUD shared].isHUDing) {
        return;
    }
    UIView * board;
    if (view) {
        board = view;
    } else {
        board = [UIApplication sharedApplication].delegate.window;
    }
    [HUD shared].isHUDing = YES;
    MBProgressHUD *hud = [MBProgressHUD showHUDAddedTo:board animated:YES];;
    hud.mode = MBProgressHUDModeText;
    hud.label.text = msg;
    hud.bezelView.style = MBProgressHUDBackgroundStyleSolidColor;
    hud.bezelView.backgroundColor = [UIColor colorWithHex:0x000000 andAlpha:0.7];
    hud.bezelView.layer.cornerRadius = 20*MKRatio;
    hud.label.textColor = UIColor.whiteColor;
    hud.label.font = [UIFont systemFontOfSize:14*MKRatio];
    hud.userInteractionEnabled = NO;
    [hud hideAnimated:YES afterDelay:delayTime];
    [[HUD shared] hideHUDAfterDelay:delayTime];
}

/// toast 提示, 点击穿透
/// @param msg 提示信息
/// @param location 位置
+ (void)toast:(NSString*)msg location:(LocationType)location {
    [self toast:msg location:location inView:nil];
}

/// toast 提示, 点击穿透
/// @param msg 提示信息
/// @param location 位置
/// @param view 在哪个视图上
+ (void)toast:(NSString*)msg location:(LocationType)location inView:(UIView *)view {
    if (!ValidString(msg)) {
        return;
    }
    if ([HUD shared].isHUDing) {
        return;
    }
    UIView * board;
    if (view) {
        board = view;
    } else {
        board = [UIApplication sharedApplication].delegate.window;
    }
    [HUD shared].isHUDing = YES;
    MBProgressHUD *hud = [MBProgressHUD showHUDAddedTo:board animated:YES];;
    hud.mode = MBProgressHUDModeText;
    hud.label.text = msg;
    hud.bezelView.style = MBProgressHUDBackgroundStyleSolidColor;
    hud.bezelView.backgroundColor = [UIColor colorWithHex:0x000000 andAlpha:0.7];
    hud.bezelView.layer.cornerRadius = 20*MKRatio;
    hud.label.textColor = UIColor.whiteColor;
    hud.label.font = [UIFont systemFontOfSize:14*MKRatio];
    if (location == LocationTypeBottom) {
        hud.offset = CGPointMake(0, MBProgressMaxOffset);
    }
    if (location == LocationTypeBelow) {
        hud.offset = CGPointMake(0, SCREEN_HEIGHT/4.0);
    }
    hud.userInteractionEnabled = NO;
    [hud hideAnimated:YES afterDelay:delayTime];
    [[HUD shared] hideHUDAfterDelay:delayTime];
}

/// 提示, 可点击穿透
/// @param msg 提示信息
/// @param offset 相对于中心点的偏移量
+ (void)toast:(NSString*)msg offset:(CGPoint)offset {
    [self toast:msg inView:nil offset:offset];
}

/// 提示, 可点击穿透
/// @param msg 提示信息
/// @param view 在哪个视图上
/// @param offset 相对于中心点的偏移量
+ (void)toast:(NSString*)msg inView:(UIView *)view offset:(CGPoint)offset {
    
    if (!ValidString(msg)) {
        return;
    }
    if ([HUD shared].isHUDing) {
        return;
    }
    UIView * board;
    if (view) {
        board = view;
    } else {
        board = [UIApplication sharedApplication].keyWindow;
    }
    [HUD shared].isHUDing = YES;
    MBProgressHUD *hud = [MBProgressHUD showHUDAddedTo:board animated:YES];;
    hud.mode = MBProgressHUDModeText;
    hud.label.text = msg;
    hud.bezelView.style = MBProgressHUDBackgroundStyleSolidColor;
    hud.bezelView.backgroundColor = [UIColor colorWithHex:0x000000 andAlpha:0.7];
    hud.bezelView.layer.cornerRadius = 20*MKRatio;
    hud.label.textColor = UIColor.whiteColor;
    hud.label.font = [UIFont systemFontOfSize:14*MKRatio];
    hud.offset = offset;
    hud.userInteractionEnabled = NO;
    [hud hideAnimated:YES afterDelay:delayTime];
    [[HUD shared] hideHUDAfterDelay:delayTime];
}

@end
