//
//  CommomMacros.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#ifndef CommomMacros_h
#define CommomMacros_h

#import "SystemInfoUtil.h"

#ifdef DEBUG
#define NSLog(...) printf("%s(%d): %s\n",__FUNCTION__,__LINE__, [[NSString stringWithFormat:__VA_ARGS__] UTF8String])
#else
#define NSLog(s, ...)
#endif

#define AppBundleIdentifier     [[NSBundle mainBundle] bundleIdentifier]
#define AppBundleVersion        [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"]
#define iOSVersion              [[[UIDevice currentDevice] systemVersion] floatValue]
#define AppDocumentDirectory    [NSString stringWithFormat:@"%@/Documents",NSHomeDirectory()]
#define AppCacheDirectory       [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) firstObject]
#define AppLibraryDirectory     [NSSearchPathForDirectoriesInDomains(NSLibraryDirectory, NSUserDomainMask, YES) firstObject]
#define AppStorageDirectory     [NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES) lastObject]


#define kDesignWidth 375.0
#define kDesignHeight 668.0

#define SCREEN_WIDTH                ([UIScreen mainScreen].bounds.size.width)
#define SCREEN_HEIGHT               ([UIScreen mainScreen].bounds.size.height)

#define StatusBarHeight             [[UIApplication sharedApplication] statusBarFrame].size.height
#define IphoneX                     [[[UIApplication sharedApplication] delegate] window].safeAreaInsets.bottom
#define NavigationBarHeight         44.0f
#define TopBarHeight                (StatusBarHeight+NavigationBarHeight)
#define TabBarHeight                49.0f
#define HomeIndicatorHeight         34.0f
#define BottomBarHeight             (TabBarHeight+IphoneX)
#define IsPortrait ([[UIApplication sharedApplication] statusBarOrientation] == UIInterfaceOrientationPortrait || [[UIApplication sharedApplication] statusBarOrientation] == UIInterfaceOrientationPortraitUpsideDown)
#define MKRatio [SystemInfoUtil mkRatio]
#define KeyWindow [UIApplication sharedApplication].keyWindow
//比例
#define kScaleWidth SCREEN_WIDTH / kDesignWidth
#define kScaleHeight SCREEN_HEIGHT / kDesignHeight

#define UIColorFromHex(hexValue)    [UIColor colorWithRed:((float)((hexValue & 0xFF0000) >> 16))/255.0 green:((float)((hexValue & 0xFF00) >> 8))/255.0 blue:((float)(hexValue & 0xFF))/255.0 alpha:((float)((hexValue & 0xFF000000) >> 24))/255.0]

#endif /* CommomMacros_h */
