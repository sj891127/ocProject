//
//  AppDelegate.h
//  iOSProject
//
//  Created by shenjie on 2021/5/11.
//

#import <UIKit/UIKit.h>
#import <flutter_boost/FlutterBoost.h>

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@property (strong, nonatomic) FlutterMethodChannel              * flutterMethodChannel;

@end

