//
//  HUD.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//


#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
/**
 * 显示位置
 */
typedef NS_ENUM(NSUInteger, LocationType){
    LocationTypeMiddle = 0,     ///<在中间显示
    LocationTypeBelow,          ///<中下部
    LocationTypeBottom          ///<在底部显示
};

@interface HUD : NSObject

// MARK: - Loading
/**
 * 显示加载视图，不自动消失
 */
+ (void)showLoading;
+ (void)showLoadingInView:(UIView *)view;
+ (void)showLoadingInView:(UIView *)view text:(NSString *)text;

/**
 * 隐藏加载视图
 */
+ (void)hiddenLoading;
+ (void)hiddenLoadingForView:(UIView *)view;



// MARK: - Text

/// 自动消失
/// @param text 提示文字
+ (void)showText:(NSString *)text;


/// 自动消失
/// @param text 提示文字
/// @param view 在哪个视图上显示，默认在window上
+ (void)showText:(NSString *)text inView:(UIView *)view;


/// 自动消失
/// @param text 提示文字
/// @param delay 多长时间后消失
+ (void)showText:(NSString *)text afterDelay:(NSTimeInterval)delay;


/// 自动消失
/// @param text 提示文字
/// @param location 位置
+ (void)showText:(NSString *)text location:(LocationType)location;


/// 显示文字提示，自动消失
/// @param text 提示文字
/// @param delay 多长时间后消失
/// @param location 显示位置，默认中间显示
/// @param view 在哪个视图上显示，默认在window上
+ (void)showText:(NSString *)text afterDelay:(NSTimeInterval)delay location:(LocationType)location inView:(UIView *)view;



// MARK: - Toast, 可点击穿透

/// toast 提示, 点击穿透
/// @param msg 提示信息
+ (void)toast:(NSString*)msg;

/// toast 提示, 点击穿透
/// @param msg 提示信息
/// @param view 在哪个视图上
+ (void)toast:(NSString*)msg inView:(UIView*)view;



/// toast 提示, 点击穿透
/// @param msg 提示信息
/// @param location 位置
+ (void)toast:(NSString*)msg location:(LocationType)location;

/// toast 提示, 点击穿透
/// @param msg 提示信息
/// @param location 位置
/// @param view 在哪个视图上
+ (void)toast:(NSString*)msg location:(LocationType)location inView:(UIView *)view;



/// toast 提示, 可点击穿透
/// @param msg 提示信息
/// @param offset 相对于中心点的偏移量
+ (void)toast:(NSString*)msg offset:(CGPoint)offset;

/// toast 提示, 可点击穿透
/// @param msg 提示信息
/// @param view 在哪个视图上
/// @param offset 相对于中心点的偏移量
+ (void)toast:(NSString*)msg inView:(UIView *)view offset:(CGPoint)offset;

@end


